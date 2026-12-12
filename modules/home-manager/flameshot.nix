{
  inputs,
  pkgs,
  ...
}:

let
  pkgs-stable = inputs.nixpkgs-stable.legacyPackages.${pkgs.stdenv.hostPlatform.system};
in
{
  home.packages = [
    pkgs-stable.flameshot
  ];
}
