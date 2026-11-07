{ hostName }:
let
  hostThemes = {
    twink = import ./solarized-light.nix;
  };
in
hostThemes.${hostName} or (import ./solarized-dark.nix)
