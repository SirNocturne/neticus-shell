# Hyprland reads its colours from the same palette as the shell.
{
  flake.modules.homeManager.neticus = {
    config,
    lib,
    ...
  }: let
    cfg = config.neticus;
  in {
    options.neticus.hyprland.enable = lib.mkOption {
      type = lib.types.bool;
      default = true;
      description = "Write ~/.config/hypr/neticus/colors.lua from the palette.";
    };

    config = lib.mkIf (cfg.enable && cfg.hyprland.enable) {
      xdg.configFile."hypr/neticus/colors.lua".text = ''
        -- Generated from the Neticus palette.
        return {
        ${lib.concatStringsSep "\n" (lib.mapAttrsToList (name: value: "  ${name} = \"${value}\",") cfg.theme.palette)}
        }
      '';
    };
  };
}
