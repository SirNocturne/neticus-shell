# `nix build .#shell`: the shell with the default tokens.
# `nix run .#generate`: write shell/generated/ for hacking on the QML directly.
{
  perSystem = {
    lib,
    pkgs,
    ...
  }: let
    defaults = import ../theme/_defaults.nix;
    generated = import ../shell/_generated.nix {inherit lib pkgs;} {
      inherit (defaults) palette;
      outputs = {};
      primaryOutput = "";
      commands = {};
    };
  in {
    packages = {
      inherit generated;
      shell = pkgs.callPackage ../shell/_package.nix {
        inherit generated;
        src = ../../shell;
      };
    };

    apps.generate.program = lib.getExe (pkgs.writeShellApplication {
      name = "neticus-generate";
      text = ''
        install -Dm644 -t shell/generated ${generated}/*
      '';
    });
  };
}
