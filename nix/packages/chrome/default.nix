{ lib, pkgs, ... }:

let
  chrome = pkgs.callPackage ./chrome.nix { };
  inherit (chrome) appArmor;
in
{
  nixpkgs.config.allowUnfreePackages = [ "google-chrome" ];
  home.packages = [ chrome ];

  home.activation.checkChromeAppArmor = lib.mkIf pkgs.stdenv.hostPlatform.isLinux (
    lib.hm.dag.entryAfter [ "writeBoundary" ] appArmor.activationCheck
  );
}
