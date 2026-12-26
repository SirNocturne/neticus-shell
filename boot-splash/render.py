"""Builds the Neticus boot splash theme: draws every image and writes the Plymouth files.
Run by theme.nix. Sizes are for a screen 2160 px tall; the script scales them down.

The crest is the NixOS snowflake from the NixOS artwork (CC BY 4.0)."""

import json
import math
import os
import random
import subprocess
import tempfile

import numpy as np
from PIL import Image, ImageDraw, ImageFilter, ImageFont

OUT = os.path.join(os.environ["out"], "share/plymouth/themes/neticus")
SS = 3  # supersampling, for round dots
PALETTE = json.loads(os.environ["palette"])
rng = random.Random(2077)


def colour(name):
    value = PALETTE[name]
    return tuple(int(value[i : i + 2], 16) for i in (0, 2, 4))


INK, MUTED, VOID = colour("ink"), colour("muted"), colour("void")
SIGNAL, HOT, DIM, DEEP, WIRE = (colour(n) for n in ("signal", "signalHot", "signalDim", "signalDeep", "wire"))
PULSE = colour(os.environ["pulse"])


def mix(a, b, t):
    t = min(1.0, max(0.0, t))
    return tuple(round(x + (y - x) * t) for x, y in zip(a, b))


class Canvas:
    def __init__(self, width, height):
        self.size = (width, height)
        self.image = Image.new("RGBA", (width * SS, height * SS))
        self.draw = ImageDraw.Draw(self.image)

    def dot(self, x, y, r, rgb, alpha=1.0):
        if r < 0.4 or alpha <= 0.02:
            return
        box = [(x - r) * SS, (y - r) * SS, (x + r) * SS, (y + r) * SS]
        self.draw.ellipse(box, fill=rgb + (round(255 * min(1.0, alpha)),))

    def render(self, glow=0.0, radius=10):
        sharp = self.image.resize(self.size, Image.LANCZOS)
        if not glow:
            return sharp
        halo = Image.new("RGBA", self.size, SIGNAL + (0,))
        blurred = sharp.getchannel("A").filter(ImageFilter.GaussianBlur(radius))
        halo.putalpha(blurred.point(lambda a: round(a * glow)))
        return Image.alpha_composite(halo, sharp)


def save(image, name):
    image.save(os.path.join(OUT, name + ".png"))


# --- Crest -------------------------------------------------------------------------

SIDE, PITCH = 640, 13


def snowflake(mark=500):
    """The logo as dots: (x, y, coverage, colour), and the field cells it occupies."""
    with tempfile.NamedTemporaryFile(suffix=".png") as png:
        subprocess.run(["rsvg-convert", "-w", str(mark), "-a", os.environ["nixLogo"], "-o", png.name], check=True)
        logo = Image.open(png.name).convert("RGBA")
    pixels = np.asarray(logo).astype(float)
    alpha = pixels[..., 3] / 255
    light = pixels[..., :3] @ np.array([0.2126, 0.7152, 0.0722])

    left, top = (SIDE - logo.width) / 2, (SIDE - logo.height) / 2
    flake, taken = [], set()
    for row in range(logo.height // PITCH + 1):
        for col in range(logo.width // PITCH + 1):
            cell = (slice(row * PITCH, (row + 1) * PITCH), slice(col * PITCH, (col + 1) * PITCH))
            cover = alpha[cell].sum() / PITCH**2
            if cover < 0.12:
                continue
            # The logo alternates two blues: the lighter lambdas go red, the others white.
            tone = (light[cell] * alpha[cell]).sum() / alpha[cell].sum()
            x, y = left + (col + 0.5) * PITCH, top + (row + 0.5) * PITCH
            flake.append((x, y, cover, SIGNAL if tone > 132 else INK))
            taken.add((int(x // 20), int(y // 20)))
    return flake, taken


def crest_frame(flake, taken, front, flare):
    """One frame: a pulse at radius `front`. `flare` (0 to 1) is the rejection burst."""
    centre = SIDE / 2
    canvas = Canvas(SIDE, SIDE)
    for gy in range(SIDE // 20):
        for gx in range(SIDE // 20):
            if (gx, gy) in taken:
                continue
            x, y = gx * 20 + 10, gy * 20 + 10
            d = math.hypot(x - centre, y - centre)
            fade = max(0.0, 1 - d / (centre * 0.96)) ** 0.7
            push = (14 + 10 * flare) * math.exp(-(((d - 270) / 60) ** 2))
            pulse = math.exp(-(((d - front) / (26 + 30 * flare)) ** 2))
            x += (x - centre) / (d or 1) * push
            y += (y - centre) / (d or 1) * push
            r = 2.3 + 3.0 * pulse * fade + 3.5 * flare * fade
            rgb = mix(mix(WIRE, SIGNAL, 0.25 + pulse), HOT, flare)
            canvas.dot(x, y, r, rgb, fade * (1.3 + pulse + 2 * flare))
    for x, y, cover, rgb in flake:
        d = math.hypot(x - centre, y - centre)
        pulse = math.exp(-(((d - front) / 34) ** 2))
        r = PITCH * 0.46 * math.sqrt(cover) * (0.86 + 0.3 * pulse + 0.18 * flare)
        tint = mix(rgb, PULSE, pulse * 0.55)
        canvas.dot(x, y, r, mix(tint, HOT, flare * 0.9))
    return canvas.render(glow=0.45 + 0.5 * flare, radius=10 + round(8 * flare))


def crest(frames=24, burst=16):
    flake, taken = snowflake()
    for n in range(frames):
        save(crest_frame(flake, taken, (n / frames) * SIDE * 0.62, 0.0), f"crest-{n}")
    for n in range(burst):
        t = n / burst
        save(crest_frame(flake, taken, t * SIDE * 0.55, math.sin(math.pi * min(1.0, t * 1.25 + 0.12))), f"flare-{n}")


# --- Wordmark ------------------------------------------------------------------------


def wordmark(pitch=7):
    font = ImageFont.truetype(os.environ["wordFont"], 165)
    letters, gap = "NETICUS", 34
    boxes = [font.getbbox(c) for c in letters]
    top, bottom = font.getbbox(letters)[1], font.getbbox(letters)[3]
    width = sum(b[2] - b[0] for b in boxes) + gap * (len(letters) - 1)
    height = bottom - top
    mask = Image.new("L", (width, height))
    draw, x = ImageDraw.Draw(mask), 0
    for char, box in zip(letters, boxes):
        draw.text((x - box[0], -top), char, font=font, fill=255)
        x += box[2] - box[0] + gap

    pad = 30
    small = np.asarray(mask.resize((width // pitch, height // pitch), Image.BOX)) / 255
    canvas = Canvas(width + 2 * pad, height + 2 * pad)
    for row in range(small.shape[0]):
        for col in range(small.shape[1]):
            if small[row, col] > 0.38:
                depth = row / small.shape[0]
                canvas.dot(pad + col * pitch + pitch / 2, pad + row * pitch + pitch / 2,
                           pitch * 0.47 * math.sqrt(small[row, col]), mix(INK, SIGNAL, (depth - 0.45) * 1.7))
    title = canvas.render(glow=0.35, radius=6)
    save(title, "title")

    # Two torn copies, shown only while the crest flares.
    for n in range(2):
        torn, y = title.copy(), 0
        while y < torn.height:
            h = rng.randint(6, 24)
            if rng.random() < 0.45:
                box = (0, y, torn.width, min(y + h, torn.height))
                band = title.crop(box)
                torn.paste(Image.new("RGBA", band.size), box)
                torn.alpha_composite(band, (rng.randint(4, 26), y))
            y += h
        save(torn, f"title-torn-{n}")


# --- Terminal box --------------------------------------------------------------------

MONO = ImageFont.truetype(os.environ["monoFont"], 36)
LINE = sum(MONO.getmetrics())


def text(name, string, rgb):
    """A line of monospace text. Every image has the same height and baseline."""
    image = Image.new("RGBA", (math.ceil(MONO.getlength(string)), LINE))
    ImageDraw.Draw(image).text((0, 0), string, font=MONO, fill=rgb + (255,))
    save(image, name)


def box(name, border, title, width=1200, height=250):
    """A thin frame with its title set into the top edge, as the greeter draws it."""
    top = LINE // 2
    image = Image.new("RGBA", (width, height + top))
    draw = ImageDraw.Draw(image)
    draw.rectangle([0, top, width - 1, top + height - 1], outline=border + (255,), width=3)
    label = f" {title} "
    draw.rectangle([36, 0, 36 + MONO.getlength(label), LINE], fill=(0, 0, 0, 0))
    draw.text((36, 0), label, font=MONO, fill=SIGNAL + (255,))
    save(image, name)


def bar(frames=36, width=1088, pitch=16, rows=3):
    """An indeterminate progress bar: a wave of larger dots crossing a dot matrix."""
    cols = width // pitch
    for n in range(frames):
        head = -0.2 + 1.4 * n / frames
        canvas = Canvas(width, rows * pitch)
        for col in range(cols):
            for row in range(rows):
                wave = math.exp(-((((col + (rows - row) * 0.8) / cols - head) / 0.085) ** 2))
                rgb = mix(mix(DEEP, SIGNAL, wave * 1.6), PULSE, (wave - 0.75) * 2.6)
                canvas.dot(col * pitch + pitch / 2, row * pitch + pitch / 2, 2.2 + 4.4 * wave, rgb)
        save(canvas.render(), f"bar-{n}")


def padlock(pitch=10):
    """A dot-matrix padlock, shown beside the passphrase."""
    rows = (
        "..#####..", ".##...##.", ".#.....#.", ".#.....#.",
        "#########", "#########", "####.####", "####.####", "#########", "#########",
    )
    canvas = Canvas(len(rows[0]) * pitch, len(rows) * pitch)
    for y, row in enumerate(rows):
        for x, cell in enumerate(row):
            if cell == "#":
                canvas.dot(x * pitch + pitch / 2, y * pitch + pitch / 2, pitch * 0.42, SIGNAL)
    save(canvas.render(), "lock")


def assemble():
    with open(os.environ["script"]) as source:
        script = source.read()
    for channel, value in zip("RGB", colour("void")):
        script = script.replace(f"@bg{channel}@", f"{value / 255:.4f}")
    with open(os.path.join(OUT, "neticus.script"), "w") as target:
        target.write(script)
    with open(os.path.join(OUT, "neticus.plymouth"), "w") as target:
        target.write(
            "[Plymouth Theme]\nName=Neticus\nDescription=Neticus boot splash\nModuleName=script\n\n"
            f"[script]\nImageDir={OUT}\nScriptFile={OUT}/neticus.script\n"
        )


os.makedirs(OUT, exist_ok=True)
crest()
wordmark()
bar()
title = os.environ["title"]
# While the disk is locked the box says so, to tell it apart from a login screen.
disk = os.environ["disk"]
box("box", DIM, title)
box("box-unlock", DIM, f"disk unlock · {title}")
box("box-rejected", HOT, f"disk unlock · {title}")
padlock()
text("status-start", "starting", MUTED)
what = f'"{disk}"' if disk else "the encrypted disk"
text("status-ask", f"unlock {what} to continue booting", MUTED)
text("status-rejected", "wrong disk passphrase, try again", HOT)
text("status-unlock", "unlocking disk", MUTED)
text("status-system", "starting system", MUTED)
text("status-shutdown", "shutting down", MUTED)
text("status-reboot", "rebooting", MUTED)
text("label", "disk passphrase: ", MUTED)
text("star", "*", INK)
cursor = Image.new("RGBA", (math.ceil(MONO.getlength(" ")), LINE))
ImageDraw.Draw(cursor).rectangle([1, 5, cursor.width - 2, LINE - 6], fill=SIGNAL + (255,))
save(cursor, "cursor")
assemble()
