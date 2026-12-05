{
  flake.modules.homeManager.neticus = {
    config,
    lib,
    pkgs,
    ...
  }: let
    cfg = config.neticus;
    live = cfg.liveSource != null;

    generated = import ./_generated.nix {inherit lib pkgs;} {
      inherit (cfg) outputs primaryOutput;
      palette = cfg.theme.palette;
      commands =
        {
          systemctl = "${pkgs.systemd}/bin/systemctl";
          nmcli = "${pkgs.networkmanager}/bin/nmcli";
          brightnessctl = "${pkgs.brightnessctl}/bin/brightnessctl";
          wlCopy = "${pkgs.wl-clipboard}/bin/wl-copy";
          notifySend = "${pkgs.libnotify}/bin/notify-send";
        }
        // cfg.commands;
    };

    shell = pkgs.callPackage ./_package.nix {
      inherit generated;
      src = ../../shell;
    };
  in {
    config = lib.mkIf cfg.enable {
      home.packages = [cfg.quickshell];

      # The shell itself: a store path, or the checkout when developing.
      xdg.configFile."quickshell/neticus".source =
        if live
        then config.lib.file.mkOutOfStoreSymlink cfg.liveSource
        else shell;

      # With a live checkout the generated singletons still come from Nix:
      # copy them into the (gitignored) generated/ directory of the checkout.
      home.activation.neticusGenerated = lib.mkIf live (
        lib.hm.dag.entryAfter ["writeBoundary"] ''
          run ${pkgs.coreutils}/bin/install -Dm644 -t ${lib.escapeShellArg "${cfg.liveSource}/generated"} ${generated}/*
        ''
      );

      systemd.user.services.neticus-shell = {
        Unit = {
          Description = "Neticus Shell (Quickshell)";
          After = ["graphical-session.target"];
          PartOf = ["graphical-session.target"];
          # A store build restarts with every change; a live checkout reloads itself.
          X-Restart-Triggers = lib.optional (!live) "${shell}";
        };
        Service = {
          ExecStart = "${lib.getExe cfg.quickshell} -c neticus";
          Restart = "on-failure";
          RestartSec = 2;
          # Helpers the shell leaves behind (wl-copy) survive a restart of the shell.
          KillMode = "process";
        };
        Install.WantedBy = ["graphical-session.target"];
      };
    };
  };
}
