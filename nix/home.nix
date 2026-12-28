{ lib, pkgs, ... }:

let
  username = builtins.getEnv "HM_USERNAME";
  homeDirectory = builtins.getEnv "HM_HOME";
  tempDirectory = "${homeDirectory}/tmp";
  helm = pkgs.wrapHelm pkgs.kubernetes-helm {
    plugins = [ pkgs.kubernetes-helmPlugins.helm-diff ];
  };
in
{
  imports = [
    ./modules/bash.nix
    ./modules/coding-agents.nix
    ./modules/git.nix
    ./modules/nix.nix
    ./modules/ssh.nix
    ./modules/tmux.nix
  ];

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

  nixpkgs.config.allowUnfreePackages = [ "claude-code" ];

  home.packages = with pkgs; [
    coreutils
    findutils
    gnugrep
    gnused
    file
    less
    patch
    vim
    curl
    grpcurl
    wget
    jq
    ripgrep
    fd
    fzf
    tree
    htop
    atop
    procps
    gdb
    strace
    lazygit
    gh
    glab
    diffutils
    colordiff
    openssl
    opensshWithKerberos
    rsync
    dig
    iputils
    netcat
    shellcheck
    gperf
    docker

    # archives
    gnutar
    gzip
    unzip
    xz
    zip
    zstd

    # kubernetes
    yq-go
    kubectl
    teleport.client
    k9s
    helm
    (helmfile.override { inherit (helm) pluginsDir; })

    # python
    python3
    ruff

    # go
    go
    gopls
    gotools
    delve
  ];

  programs.awscli.enable = true;

  programs.emacs = {
    enable = true;
    package = pkgs.emacs-nox;
  };

  home.sessionVariables = {
    EDITOR = "emacs";
    TMPDIR = tempDirectory;
  };

  home.activation.createTempDirectory = lib.hm.dag.entryBetween [ "linkGeneration" ] [ "writeBoundary" ] ''
    run mkdir -p -m 700 -- ${lib.escapeShellArg tempDirectory}
  '';

  programs.home-manager.enable = true;
}
