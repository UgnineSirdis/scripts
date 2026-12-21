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

  fonts.fontconfig = {
    enable = true;
    antialiasing = true;
    hinting = "none";
    subpixelRendering = "none";
  };

  dconf.settings."org/gnome/desktop/interface" = {
    font-name = "Inter 11";
    monospace-font-name = "JetBrainsMono Nerd Font 11";
    font-hinting = "none";
    font-antialiasing = "grayscale";
  };
}
