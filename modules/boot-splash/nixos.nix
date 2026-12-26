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
      theme = import "${self}/boot-splash/theme.nix" {
        inherit self pkgs;
        inherit (cfg) palette title;
        pulse = cfg.pulseColour;
      };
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

        ignoreOutputs = lib.mkOption {
          type = lib.types.listOf lib.types.str;
          default = [ ];
          example = [ "DP-1" ];
          description = ''
            Connectors the splash never draws on, at boot or at shutdown. Setting this patches
            Plymouth, which is then compiled locally.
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
              package = lib.mkIf (cfg.ignoreOutputs != [ ]) (
                pkgs.plymouth.overrideAttrs (old: {
                  patches = (old.patches or [ ]) ++ [ "${self}/boot-splash/ignore-connectors.patch" ];
                })
              );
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
            ++ lib.optional (cfg.ignoreOutputs != [ ]) (
              "plymouth.ignore-connectors=" + lib.concatStringsSep "," cfg.ignoreOutputs
            );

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
