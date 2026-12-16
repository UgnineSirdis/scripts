{ pkgs, ... }:

{
  nix = {
    package = pkgs.nix;
    settings.extra-experimental-features = [
      "nix-command"
      "flakes"
    ];
  };
}
