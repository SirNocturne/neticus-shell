# Palette -> base16 scheme, for Stylix and anything else that speaks base16.
#
# `accent` fills base0D, which is Stylix's accent colour (GTK, the browser) and also the
# terminal's blue. Red keeps the whole desktop on brand and turns directories red in a
# terminal; pass `accent = palette.blue` for a conventional terminal.
{
  palette,
  accent ? palette.signal,
}:
{
  scheme = "Neticus";
  author = "Neticus Shell";

  base00 = palette.void;
  base01 = palette.surface;
  base02 = palette.raised;
  base03 = palette.faint;
  base04 = palette.muted;
  base05 = palette.code;
  base06 = palette.ink;
  base07 = "ffffff";
  base08 = palette.signalHot;
  base09 = palette.orange;
  base0A = palette.amber;
  base0B = palette.green;
  base0C = palette.cyan;
  base0D = accent;
  base0E = palette.magenta;
  base0F = palette.signalDim;
}
