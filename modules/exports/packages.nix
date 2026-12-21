# nix build .#shell        the shell's QML tree
# nix build .#generated    the generated QML module (Neticus.Generated)
# nix run .#dev            run the shell from a checkout, outside the user service:
#                            NETICUS_SRC=~/neticus-shell/shell nix run .#dev
# nix develop              a shell with quickshell, qmllint and the generated module
{ self, ... }: {
  perSystem =
    {
      lib,
      pkgs,
      ...
    }:
    let
      generated = import ../shell/_generated.nix { inherit lib pkgs; } {
        tokens = import "${self}/theme/palette.nix" { };
        outputs = { };
        primaryOutput = "";
        commands = { };
      };
      src = builtins.path {
        path = "${self}/shell";
        name = "neticus-shell-src";
      };
    in
    {
      packages = {
        inherit generated;
        fonts = import "${self}/theme/fonts.nix" { inherit pkgs; };
        shell = pkgs.callPackage ../shell/_package.nix { inherit src; };
      };

      # nix develop: quickshell to run it, qmllint and qmlformat to check it, and the generated
      # module on the import path, so `quickshell -p shell` works from the checkout.
      devShells.default = pkgs.mkShell {
        packages = [
          pkgs.quickshell
          pkgs.qt6.qtdeclarative
          pkgs.qt6.qtdeclarative.dev
        ];
        shellHook = ''
          export QML_IMPORT_PATH=${generated} QML2_IMPORT_PATH=${generated}
        '';
      };

      apps.dev.program = lib.getExe (
        pkgs.writeShellApplication {
          name = "neticus-dev";
          runtimeInputs = [ pkgs.quickshell ];
          text = ''
            export QML_IMPORT_PATH=${generated} QML2_IMPORT_PATH=${generated}
            exec quickshell -p "''${NETICUS_SRC:-shell}" "$@"
          '';
        }
      );
    };
}
