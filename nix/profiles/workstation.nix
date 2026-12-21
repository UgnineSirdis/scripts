{ pkgs, ... }:

{
  imports = [ ./remote.nix ];

  home.packages = with pkgs; [
    gnome-tweaks
    gnome-extensions-app

    # fonts
    inter
    jetbrains-mono
    nerd-fonts.jetbrains-mono
    noto-fonts
    roboto
  ];

  fonts.fontconfig.enable = true;
}
