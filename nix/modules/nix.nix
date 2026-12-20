{ pkgs, ... }:

{
  nix = {
    package = pkgs.nix;
    settings.extra-experimental-features = [
      "nix-command"
      "flakes"
    ];
  };

  services.home-manager.autoExpire = {
    enable = true;
    store.cleanup = true;
  };
}
