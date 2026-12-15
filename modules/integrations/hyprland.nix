# Hyprland reads its colours and geometry from the same tokens as the shell. Hyprland's
# own configuration stays yours (and Stylix's hyprland target stays off).
#
# The generated Lua goes OUTSIDE ~/.config/hypr: if that directory is a live symlink to a
# checkout, home-manager cannot install files inside it ("outside $HOME").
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
      dir = "${config.xdg.configHome}/${cfg.hyprland.directory}";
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
      options.neticus.hyprland = {
        enable = lib.mkOption {
          type = lib.types.bool;
          default = true;
          description = "Write colors.lua and geometry.lua from the tokens.";
        };
        directory = lib.mkOption {
          type = lib.types.str;
          default = "theme/neticus";
          description = ''
            Where the Lua goes, relative to the XDG config directory. Exported to the
            session as $NETICUS_THEME_DIR. Must not be inside hypr/.
          '';
        };
      };

      config = lib.mkIf (cfg.enable && cfg.hyprland.enable) {
        assertions = [
          {
            assertion = !(lib.hasPrefix "hypr/" cfg.hyprland.directory) && cfg.hyprland.directory != "hypr";
            message = "neticus.hyprland.directory must be outside hypr/, which may be a live symlink.";
          }
        ];

        xdg.configFile."${cfg.hyprland.directory}/colors.lua".text = ''
          -- Generated from the Neticus design tokens (hex, no #).
          return ${lua (tokens.palette // { inherit (tokens) roles; })}
        '';
        xdg.configFile."${cfg.hyprland.directory}/geometry.lua".text = ''
          -- Generated from the Neticus design tokens.
          return ${lua { inherit (tokens) windows glow motion; }}
        '';

        home.sessionVariables.NETICUS_THEME_DIR = dir;
        systemd.user.sessionVariables.NETICUS_THEME_DIR = dir;
      };
    };
}
