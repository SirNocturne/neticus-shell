# What the shell reads from the system. Defaults only: a host can turn any off.
{config, ...}: {
  flake.modules.nixos.neticus = {lib, ...}: {
    imports = [config.flake.modules.nixos.neticusBootSplash];

    services.upower.enable = lib.mkDefault true;
  };
}
