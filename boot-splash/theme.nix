# The boot splash theme as a package. render.py draws it from the palette.
{
  self,
  pkgs,
  palette,
  pulse,
  title,
  disk,
}:
let
  fonts = import "${self}/theme/fonts.nix" { inherit pkgs; };
in
pkgs.runCommand "plymouth-theme-neticus"
  {
    nativeBuildInputs = [
      pkgs.librsvg
      (pkgs.python3.withPackages (ps: [
        ps.numpy
        ps.pillow
      ]))
    ];
    palette = builtins.toJSON palette;
    inherit pulse title disk;
    script = "${self}/boot-splash/neticus.script";
    wordFont = "${fonts}/share/fonts/truetype/ChakraPetch-Bold.ttf";
    # The terminal face, so the splash matches a text greeter.
    monoFont = "${pkgs.nerd-fonts.jetbrains-mono}/share/fonts/truetype/NerdFonts/JetBrainsMono/JetBrainsMonoNerdFont-Regular.ttf";
    # The NixOS snowflake, pinned to the artwork revision nixpkgs uses for its icons.
    nixLogo = pkgs.fetchurl {
      url = "https://raw.githubusercontent.com/NixOS/nixos-artwork/9d2cdedd73d64a068214482902adea3d02783ba8/logo/nix-snowflake-colours.svg";
      hash = "sha256-43taHBHoFJbp1GrwSQiVGtprq6pBbWcKquSTTM6RLrI=";
    };
  }
  ''
    python3 ${self}/boot-splash/render.py
  ''
