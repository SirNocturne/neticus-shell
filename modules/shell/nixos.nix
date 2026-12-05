# What the shell reads from the system. Defaults only: a host can turn any off.
{
  flake.modules.nixos.neticus = {lib, ...}: {
    services.upower.enable = lib.mkDefault true;
  };
}
