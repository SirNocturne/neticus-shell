# neticus.theme.palette.<name>: every colour of the design tokens (../../theme/palette.nix).
#
# This is the options module. The tokens themselves are the plain Nix function in the
# top-level theme/ directory, outside modules/ on purpose: import-tree loads every file
# under modules/ as a flake-parts module, so a file that is not one must not live there.
{ self, ... }:
{
  flake.modules.homeManager.neticus =
    { lib, ... }:
    let
      defaults = (import "${self}/theme/palette.nix" { }).palette;
      colour =
        default:
        lib.mkOption {
          type = lib.types.strMatching "[0-9a-fA-F]{6}";
          inherit default;
          description = "Six hex digits, no #.";
        };
    in
    {
      options.neticus.theme.palette = lib.mapAttrs (_: colour) defaults;
    };
}
