{ pkgs, ... }:

let
  username = builtins.getEnv "HM_USERNAME";
  homeDirectory = builtins.getEnv "HM_HOME";
in
{
  imports = [ ./modules/git.nix ];

  assertions = [
    {
      assertion = username != "" && homeDirectory != "";
      message = "Pass HM_USERNAME and HM_HOME";
    }
  ];

  home.username = username;
  home.homeDirectory = homeDirectory;

  # Compatibility baseline; do not change automatically with package updates.
  home.stateVersion = "26.11";

  xdg.configFile."nix/nix.conf".source = ./configs/nix.conf;

  home.packages = with pkgs; [
    curl
    jq
    ripgrep
    fd
    tree
    htop
    gh
    glab

    # python
    python3
    ruff
  ];

  programs.emacs = {
    enable = true;
    package = pkgs.emacs-nox;
  };

  home.sessionVariables.EDITOR = "emacs";

  programs.home-manager.enable = true;
}
