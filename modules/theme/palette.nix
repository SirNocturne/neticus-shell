# neticus.theme.palette.<name>: every colour the shell and its integrations use.
{
  flake.modules.homeManager.neticus = {lib, ...}: let
    defaults = import ./_defaults.nix;
    colour = default:
      lib.mkOption {
        type = lib.types.strMatching "#[0-9a-fA-F]{6}";
        inherit default;
      };
  in {
    options.neticus.theme.palette = lib.mapAttrs (_: colour) defaults.palette;
  };
}
