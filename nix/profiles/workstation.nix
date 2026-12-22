{ pkgs, nix-vscode-extensions, ... }:

{
  imports = [ ./remote.nix ];

  targets.genericLinux.gpu.enable =
    pkgs.stdenv.hostPlatform.isLinux && !(builtins.pathExists "/etc/NIXOS");

  nixpkgs.config.allowUnfreePackages = [
    "chatgpt"
    "chatgpt-primary-runtime"
    "claude-desktop"
    "google-chrome"
    "vscode"
    "vscode-extension-ms-vscode-cpptools"
    "vscode-extension-ms-vscode-remote-remote-ssh"
  ];

  home.packages = with pkgs; [
    gnome-tweaks
    gnome-extensions-app

    anki
    bitwarden-desktop
    bitwarden-cli
    chatgpt
    opencode-desktop
    telegram-desktop
    whatsie
    (callPackage ../packages/chrome.nix { })
    (callPackage ../packages/claude-desktop/claude-desktop.nix { })
    (callPackage ../packages/vscode.nix { inherit nix-vscode-extensions; })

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
