{ self, ... }: {
  flake.modules.homeManager.neticus =
    {
      config,
      lib,
      pkgs,
      ...
    }:
    let
      cfg = config.neticus;
      live = cfg.liveSource != null;

      tokens = import "${self}/theme/palette.nix" { overrides = cfg.theme.palette; };

      generated = import ./_generated.nix { inherit lib pkgs; } {
        inherit tokens;
        inherit (cfg) outputs primaryOutput;
        commands = {
          systemctl = "${pkgs.systemd}/bin/systemctl";
          nmcli = "${pkgs.networkmanager}/bin/nmcli";
          brightnessctl = "${pkgs.brightnessctl}/bin/brightnessctl";
          wlCopy = "${pkgs.wl-clipboard}/bin/wl-copy";
          notifySend = "${pkgs.libnotify}/bin/notify-send";
        }
        // cfg.commands;
      };

      # Only shell/, so a change elsewhere in the repository doesn't restart the shell.
      shell = pkgs.callPackage ./_package.nix {
        src = builtins.path {
          path = "${self}/shell";
          name = "neticus-shell-src";
        };
      };
    in
    {
      config = lib.mkIf cfg.enable {
        home.packages = [ cfg.quickshell ];

        # The shell itself: a store path, or the checkout when developing.
        xdg.configFile."quickshell/neticus".source =
          if live then config.lib.file.mkOutOfStoreSymlink cfg.liveSource else shell;

        systemd.user.services.neticus-shell = {
          Unit = {
            Description = "Neticus Shell (Quickshell)";
            After = [ "graphical-session.target" ];
            PartOf = [ "graphical-session.target" ];
            # New tokens always restart the shell. A store build restarts with its own
            # changes too; a live checkout reloads those by itself.
            X-Restart-Triggers = [ "${generated}" ] ++ lib.optional (!live) "${shell}";
          };
          Service = {
            ExecStart = "${lib.getExe cfg.quickshell} -c neticus";
            # Where `import Neticus.Generated` is found (Qt reads either name).
            Environment = [
              "QML_IMPORT_PATH=${generated}"
              "QML2_IMPORT_PATH=${generated}"
            ];
            Restart = "on-failure";
            RestartSec = 2;
            # Helpers the shell leaves behind (wl-copy) survive a restart of the shell.
            KillMode = "process";
          };
          Install.WantedBy = [ "graphical-session.target" ];
        };
      };
    };
}
