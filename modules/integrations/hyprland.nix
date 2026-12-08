# Hyprland reads its colours and geometry from the same tokens as the shell. Hyprland's
# own configuration stays yours (and Stylix's hyprland target stays off).
{ self, ... }: {
  flake.modules.homeManager.neticus =
    {
      config,
      lib,
      ...
    }:
    let
      cfg = config.neticus;
      tokens = import "${self}/theme/palette.nix" { overrides = cfg.theme.palette; };
      lua =
        value:
        if builtins.isAttrs value then
          "{\n" + lib.concatStringsSep "" (lib.mapAttrsToList (k: v: "  ${k} = ${lua v},\n") value) + "}"
        else if builtins.isString value then
          builtins.toJSON value
        else
          toString value;
    in
    {
      options.neticus.hyprland.enable = lib.mkOption {
        type = lib.types.bool;
        default = true;
        description = "Write ~/.config/hypr/neticus/{colors,geometry}.lua from the tokens.";
      };

      config = lib.mkIf (cfg.enable && cfg.hyprland.enable) {
        xdg.configFile."hypr/neticus/colors.lua".text = ''
          -- Generated from the Neticus design tokens (hex, no #).
          return ${lua (tokens.palette // { inherit (tokens) roles; })}
        '';
        xdg.configFile."hypr/neticus/geometry.lua".text = ''
          -- Generated from the Neticus design tokens.
          return ${lua { inherit (tokens) windows glow motion; }}
        '';
      };
    };
}
