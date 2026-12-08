# The tokens as data, for anything that wants the Neticus look without the shell:
#   inputs.neticus.lib.tokens                   the default tokens
#   inputs.neticus.lib.mkTokens {signal = ...;}  the tokens with some colours changed
#   inputs.neticus.lib.mkBase16 {palette = ...;} a base16 scheme (for Stylix)
#   inputs.neticus.lib.fonts pkgs                a package with Doto and Chakra Petch
{ self, ... }: {
  flake.lib = {
    tokens = import "${self}/theme/palette.nix" { };
    mkTokens = overrides: import "${self}/theme/palette.nix" { inherit overrides; };
    mkBase16 = import "${self}/theme/base16.nix";
    fonts = pkgs: import "${self}/theme/fonts.nix" { inherit pkgs; };
  };
}
