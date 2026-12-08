# Doto and Chakra Petch, from google/fonts at the revision nixpkgs' google-fonts uses. That
# package isn't in the binary cache, so building it fetches the whole repository for a few
# MB of fonts; these are the five files, and nothing else.
{ pkgs }:
let
  rev = "5174b3333331c966c38f4355d50b03ca1c1df2f9";
  font = name: path: hash: {
    inherit name;
    file = pkgs.fetchurl {
      name = builtins.replaceStrings [ "[" "]" "," ] [ "-" "" "-" ] name;
      url = "https://raw.githubusercontent.com/google/fonts/${rev}/${path}";
      inherit hash;
    };
  };
  files = [
    (font "Doto[ROND,wght].ttf" "ofl/doto/Doto%5BROND,wght%5D.ttf"
      "sha256-b0/n03hTuR3zaY2qhM3i2+HJaV2IyYbmUQE0kQM31CY="
    )
    (font "ChakraPetch-Regular.ttf" "ofl/chakrapetch/ChakraPetch-Regular.ttf"
      "sha256-mPzWOLqlyB/wMWt1OM4zDuOyOxMCcm3jUm1ZM6js+YY="
    )
    (font "ChakraPetch-Medium.ttf" "ofl/chakrapetch/ChakraPetch-Medium.ttf"
      "sha256-1ID0+XQF+sNgBlLi4U/QsUM5AxwK9NoRWCmUh48E2Rk="
    )
    (font "ChakraPetch-SemiBold.ttf" "ofl/chakrapetch/ChakraPetch-SemiBold.ttf"
      "sha256-RSZN4yBN29X7PhSiQCrNXGMNFmUK5fwiHSxS2kamc0s="
    )
    (font "ChakraPetch-Bold.ttf" "ofl/chakrapetch/ChakraPetch-Bold.ttf"
      "sha256-Zfv3bZVlFpcnXhnbTXF8DpWnid3TR2R4sFKSEE2yeKA="
    )
  ];
in
pkgs.runCommand "neticus-fonts" { } (
  pkgs.lib.concatMapStrings (font: ''
    install -Dm444 ${font.file} "$out/share/fonts/truetype/${font.name}"
  '') files
)
