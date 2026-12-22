{ pkgs, ... }:

{
  imports = [
    ./remote.nix
    ../packages/bitwarden
    ../packages/chatgpt
    ../packages/chrome
    ../packages/claude-desktop
    ../packages/vscode
  ];

  targets.genericLinux.gpu.enable =
    pkgs.stdenv.hostPlatform.isLinux && !(builtins.pathExists "/etc/NIXOS");

  home.packages = with pkgs; [
    gnome-tweaks
    gnome-extensions-app

    anki
    gedit
    opencode-desktop
    telegram-desktop
    whatsie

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
