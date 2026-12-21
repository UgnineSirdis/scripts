{ pkgs, ... }:

{
  imports = [ ./remote.nix ];

  home.packages = with pkgs; [
    gnome-tweaks
  ];
}
