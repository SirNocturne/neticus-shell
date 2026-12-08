{
  flake.modules.homeManager.neticus =
    {
      lib,
      pkgs,
      ...
    }:
    {
      options.neticus = {
        enable = lib.mkEnableOption "Neticus Shell";

        quickshell = lib.mkOption {
          type = lib.types.package;
          default = pkgs.quickshell;
          defaultText = lib.literalExpression "pkgs.quickshell";
          description = "The Quickshell that runs the shell.";
        };

        liveSource = lib.mkOption {
          type = lib.types.nullOr lib.types.str;
          default = null;
          example = "/home/me/src/neticus-shell/shell";
          description = ''
            Absolute path of a checkout's shell/ directory. When set, the shell runs
            from it (edits take effect at once, Quickshell reloads them) and only the
            generated singletons come from the Nix build. When null, the shell is a
            store path and a change needs a rebuild.
          '';
        };

        primaryOutput = lib.mkOption {
          type = lib.types.str;
          default = "";
          description = "Connector name of the screen the desktop widgets live on.";
        };

        outputs = lib.mkOption {
          default = { };
          description = "Screens, by connector name.";
          type = lib.types.attrsOf (
            lib.types.submodule {
              options.bar = lib.mkOption {
                type = lib.types.bool;
                default = true;
                description = "Whether the frame widens into the bar on this screen.";
              };
            }
          );
        };

        commands = lib.mkOption {
          type = lib.types.attrsOf lib.types.str;
          default = { };
          description = "Programs the shell runs, by name; absolute paths. Merged over the built-in ones.";
        };
      };
    };
}
