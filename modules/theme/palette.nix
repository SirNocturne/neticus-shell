# neticus.theme.palette.<name>: every colour the shell and its integrations use.
{ self, ... }: {
  flake.modules.homeManager.neticus =
    { lib, ... }:
    let
      defaults = (import "${self}/theme/palette.nix" { }).palette;
      colour =
        default:
        lib.mkOption {
          type = lib.types.strMatching "[0-9a-fA-F]{6}";
          inherit default;
          description = "Six hex digits, no #.";
        };
    in
    {
      options.neticus.theme.palette = lib.mapAttrs (_: colour) defaults;
    };
}
