{config, ...}: {
  flake.homeManagerModules.default = config.flake.modules.homeManager.neticus;
  flake.nixosModules.default = config.flake.modules.nixos.neticus;
  flake.nixosModules.bootSplash = config.flake.modules.nixos.neticusBootSplash;
}
