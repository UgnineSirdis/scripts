{ pkgs, ... }:

{
  imports = [ ./remote.nix ];

  home.packages = with pkgs; [
    gnome-tweaks

    # fonts
    jetbrains-mono
    noto-fonts
  ];

  fonts.fontconfig.enable = true;
}
