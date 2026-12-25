# Neticus design tokens: the one place the look is decided. Every surface that wears it
# (the shell, Hyprland, GTK, the terminal, ...) is made from this file.
#
# Arasaka's design language, with Nothing's restraint: OLED black with a crimson cast, warm
# white type, and red as the brand and the interrupt. Cyberpunk's amber and cyan are
# accents that may flash, never surfaces. Dot-matrix type for what is displayed, an
# angular sans for what is read. Corners are cut, not rounded.
#
# Colours are six hex digits, no "#". Ratios are WCAG contrast against `void`.
#
# A function, so a machine can change a colour and have everything derived from it (the
# roles, the base16 scheme) follow: `import ./palette.nix { overrides.signal = "ff0044"; }`.
{
  overrides ? { },
}:
let
  defaults = {
    # surfaces
    void = "050001"; # frame, bar, drawers (black with a crimson cast)
    surface = "0f0507"; # cards inside drawers             1.04:1
    raised = "1a0a0e"; # hover, slider tracks             1.09:1
    line = "2e1218"; # 1 px lines                       1.21:1
    off = "3a1a21"; # LEDs that are switched off       1.34:1

    # chrome: the heads-up display's red structure
    wash = "18040a"; # glow at the top of a full screen
    plate = "3d0a12"; # fill of the tile that is selected
    wire = "880425"; # hairlines and frame strokes

    # type
    faint = "7a6368"; # text of what can't be used       3.79:1
    muted = "9a8589"; # metadata, inactive icons         6.05:1
    dim = "bcaaad"; # secondary text                   9.43:1
    code = "e9dddd"; # code, long text                 15.74:1
    ink = "f7efef"; # primary text, lit LEDs          18.42:1

    # red: the brand
    signal = "ff1f3a"; # accent, interrupts, focus     5.47:1
    signalHot = "ff4d61"; # hover; errors in text         6.44:1
    signalDim = "c4142b"; # pressed, borders, big shapes  3.46:1
    signalDeep = "5e0c18"; # glow and selection fills      1.53:1

    # accents
    amber = "fcee0a"; # warnings, the odd highlight     17.25:1
    cyan = "00f0ff"; # information, glitches           14.81:1
    cyanDim = "0aa3b0"; # cyan on larger areas             6.83:1
    magenta = "ff3fd2"; # rare                             6.85:1
    blue = "6f8cff"; # terminal blue                    6.82:1
    green = "2fe38a"; # what went right                 12.39:1
    orange = "ff8a1f"; # between red and amber            8.85:1
  };

  palette = defaults // overrides;
in
{
  name = "NETICUS";
  motto = "NETICUS // ONLINE"; # fastfetch and the lock screen; change freely

  inherit palette;
  scrim = 0.65; # black over what is behind something modal

  # What a colour means, so the shell never picks a hue by name.
  roles = {
    ok = palette.green;
    info = palette.cyan;
    warn = palette.amber;
    error = palette.signalHot;
  };

  base16 = import ./base16.nix { inherit palette; };

  fonts = {
    dot = "Doto"; # dot matrix: clocks, big numbers, one-word titles
    sans = "Chakra Petch"; # interface text
    mono = "JetBrainsMono Nerd Font"; # labels, metadata, terminal
    code = "JetBrainsMono Nerd Font";
    icons = "JetBrainsMono Nerd Font"; # Material Design glyphs (nf-md)
  };

  # Text sizes, in pixels.
  type = {
    label = 11;
    caption = 12;
    small = 13;
    body = 14;
    large = 16;
    heading = 22;
    display = 28;
  };

  # Doto's sizes that repeat.
  dots = {
    small = 20;
    title = 34;
    large = 56;
  };

  # Corners are cut. `radius` is for what must stay round (focus rings, tiny controls);
  # `chamfer` is how far an angled corner cuts in.
  radius = {
    small = 2;
    control = 3;
    row = 4;
    card = 6;
  };

  chamfer = {
    small = 6;
    card = 12;
    drawer = 18;
  };

  space = {
    rowPadding = 16;
    fieldPadding = 12;
    gridGap = 6;
  };

  frame = {
    thickness = 10; # border all round
    bar = 50; # the left border where the bar is: wider
    chamfer = 15; # the 45-degree cuts of the opening
    radius = 8; # inner corners of the frame
    fillet = 12; # joint between the frame and a drawer
    drawerRadius = 4;
    drawerPadding = 24;
    drawerPaddingTop = 22;
  };

  # Hyprland's `rounding` with a `roundingPower` of 1.0 cuts a window's corners diagonally
  # (a chamfer, `rounding` pixels each way) instead of rounding them.
  windows = {
    rounding = 24;
    roundingPower = 1.0;
    gapsIn = 4;
    gapsOut = 4;
    border = 2;
  };

  # The red that bleeds past an edge.
  glow = {
    radius = 14;
    strength = 0.55;
  };

  # Milliseconds. Mechanical, not springy.
  motion = {
    fast = 90;
    normal = 160;
    drawer = 220;
    slow = 360;
    pulse = 800; # each way, a light that says something is under way
  };
}
