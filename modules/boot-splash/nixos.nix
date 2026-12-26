# The boot splash (Plymouth): inputs.neticus.nixosModules.bootSplash, also part of
# nixosModules.default. Off until neticus.bootSplash.enable is set.
{ self, ... }:
{
  flake.modules.nixos.neticusBootSplash =
    {
      config,
      lib,
      options,
      pkgs,
      ...
    }:
    let
      cfg = config.neticus.bootSplash;
      luksNames = lib.attrNames config.boot.initrd.luks.devices;
      theme = import "${self}/boot-splash/theme.nix" {
        inherit self pkgs;
        inherit (cfg) palette title;
        disk = if cfg.disk == null then "" else cfg.disk;
        pulse = cfg.pulseColour;
      };

      # Writes to the kernel's connector switch. Without early KMS the GPU driver is
      # still loading when the system comes up, so wait for each connector to appear.
      setOutputs =
        state:
        lib.concatMapStrings (output: ''
          connector=
          for _ in $(seq 150); do
            for path in /sys/class/drm/card*-${lib.escapeShellArg output}/status; do
              [ -e "$path" ] && connector=$path
            done
            [ -n "$connector" ] && break
            sleep 0.1
          done
          if [ -z "$connector" ]; then
            echo "no connector ${output}"
          else
            # A driver that has only just registered it may still apply the boot setting.
            for _ in $(seq 10); do
              echo ${state} > "$connector"
              [ ${state} = off ] || [ "$(cat "$connector")" = connected ] && break
              sleep 0.5
            done
            echo "${output}: $(cat "$connector")"
          fi
        '') cfg.ignoreOutputs;
    in
    {
      # So that importing it twice (alone and through the default module) is harmless.
      key = "neticus-boot-splash";

      options.neticus.bootSplash = {
        enable = lib.mkEnableOption "the Neticus boot splash";

        palette = lib.mkOption {
          type = lib.types.attrsOf lib.types.str;
          default = (import "${self}/theme/palette.nix" { }).palette;
          defaultText = lib.literalExpression "the Neticus palette";
          description = "Colours, as six hex digits.";
        };

        pulseColour = lib.mkOption {
          type = lib.types.str;
          default = "cyan";
          example = "signalHot";
          description = "Palette name of the colour that pulses through the crest and the progress bar.";
        };

        title = lib.mkOption {
          type = lib.types.str;
          default = "${config.networking.hostName} · ${config.system.nixos.distroName} ${config.system.nixos.release}";
          defaultText = lib.literalExpression ''"<hostName> · <distroName> <release>"'';
          description = "Text set into the top of the box. The default follows the system at every rebuild.";
        };

        disk = lib.mkOption {
          type = lib.types.nullOr lib.types.str;
          default = if lib.length luksNames == 1 then lib.head luksNames else null;
          defaultText = lib.literalExpression "the only entry of boot.initrd.luks.devices, if there is one";
          description = "Name of the disk the passphrase prompt says it unlocks.";
        };

        ignoreOutputs = lib.mkOption {
          type = lib.types.listOf lib.types.str;
          default = [ ];
          example = [ "DP-1" ];
          description = ''
            Connectors to keep dark while the splash is up. The kernel leaves them off at boot,
            and they are turned on before the login screen and off again at shutdown.
          '';
        };

        earlyKms = lib.mkOption {
          type = lib.types.bool;
          default = true;
          description = "Load the NVIDIA driver in the initrd. Native resolution, much bigger initrd.";
        };
      };

      config = lib.mkIf cfg.enable (
        lib.mkMerge [
          {
            boot.plymouth = {
              enable = true;
              theme = "neticus";
              themePackages = [ theme ];
            };

            boot.initrd.kernelModules = lib.mkIf (
              cfg.earlyKms && lib.elem "nvidia" config.services.xserver.videoDrivers
            ) [ "nvidia" "nvidia_modeset" "nvidia_uvm" "nvidia_drm" ];

            boot.consoleLogLevel = 3;
            boot.kernelParams = [
              "quiet"
              "udev.log_level=3"
              "systemd.show_status=auto"
              "vt.global_cursor_default=0"
              # Draw on the firmware's framebuffer until the GPU driver has loaded.
              "plymouth.use-simpledrm"
            ]
            ++ map (output: "video=${output}:d") cfg.ignoreOutputs;

            # Give the dark outputs back before the login screen looks for monitors.
            systemd.services.boot-splash-outputs = lib.mkIf (cfg.ignoreOutputs != [ ]) {
              description = "Turn on the monitors left off during the boot splash";
              wantedBy = [ "multi-user.target" ];
              after = [
                "plymouth-quit-wait.service"
                "systemd-modules-load.service"
              ];
              before = [
                "greetd.service"
                "display-manager.service"
              ];
              serviceConfig.Type = "oneshot";
              script = setOutputs "detect";
            };

            # And turn them off again before the shutdown splash.
            systemd.services.boot-splash-outputs-off = lib.mkIf (cfg.ignoreOutputs != [ ]) {
              description = "Turn off the secondary monitors for the shutdown splash";
              wantedBy = [
                "poweroff.target"
                "reboot.target"
                "halt.target"
                "kexec.target"
              ];
              # At shutdown this means: once the login screen has stopped.
              after = [
                "greetd.service"
                "display-manager.service"
              ];
              before = [
                "plymouth-poweroff.service"
                "plymouth-reboot.service"
                "plymouth-halt.service"
                "plymouth-kexec.service"
              ];
              unitConfig.DefaultDependencies = false;
              serviceConfig.Type = "oneshot";
              script = setOutputs "off";
            };

            # Leave the splash on screen until the greeter draws over it.
            systemd.services.plymouth-quit.serviceConfig.ExecStart = [
              ""
              "-${lib.getExe' config.boot.plymouth.package "plymouth"} quit --retain-splash"
            ];
          }
          # Stylix would otherwise install its own splash.
          (lib.optionalAttrs (options ? stylix) { stylix.targets.plymouth.enable = false; })
        ]
      );
    };
}
