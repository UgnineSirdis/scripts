{ config, pkgs, ... }:

let
  username = builtins.getEnv "HM_USERNAME";
  homeDirectory = builtins.getEnv "HM_HOME";
in
{
  assertions = [
    {
      assertion = username != "" && homeDirectory != "";
      message = "Pass HM_USERNAME and HM_HOME";
    }
  ];

  home.username = username;
  home.homeDirectory = homeDirectory;

  xdg.configFile."nix/nix.conf".source = ./configs/nix.conf;

  # This value determines the Home Manager release that your configuration is
  # compatible with. This helps avoid breakage when a new Home Manager release
  # introduces backwards incompatible changes.
  #
  # You should not change this value, even if you update Home Manager. If you do
  # want to update the value, then make sure to first check the Home Manager
  # release notes.
  home.stateVersion = "26.11"; # Please read the comment before changing.

  # The home.packages option allows you to install Nix packages into your
  # environment.
  home.packages = with pkgs; [
    curl
    jq
    ripgrep
    fd
    tree
    htop
    gh
    glab

    emacs

    # # Adds the 'hello' command to your environment. It prints a friendly
    # # "Hello, world!" when run.
    # pkgs.hello

    # # It is sometimes useful to fine-tune packages, for example, by applying
    # # overrides. You can do that directly here, just don't forget the
    # # parentheses. Maybe you want to install Nerd Fonts with a limited number of
    # # fonts?
    # (pkgs.nerdfonts.override { fonts = [ "FantasqueSansMono" ]; })

    # # You can also create simple shell scripts directly inside your
    # # configuration. For example, this adds a command 'my-hello' to your
    # # environment:
    # (pkgs.writeShellScriptBin "my-hello" ''
    #   echo "Hello, ${config.home.username}!"
    # '')
  ];

  # Home Manager is pretty good at managing dotfiles. The primary way to manage
  # plain files is through 'home.file'.
  home.file = {
    # # Building this configuration will create a copy of 'dotfiles/screenrc' in
    # # the Nix store. Activating the configuration will then make '~/.screenrc' a
    # # symlink to the Nix store copy.
    # ".screenrc".source = dotfiles/screenrc;

    # # You can also set the file content immediately.
    # ".gradle/gradle.properties".text = ''
    #   org.gradle.console=verbose
    #   org.gradle.daemon.idletimeout=3600000
    # '';
  };

  # Home Manager can also manage your environment variables through
  # 'home.sessionVariables'. These will be explicitly sourced when using a
  # shell provided by Home Manager. If you don't want to manage your shell
  # through Home Manager then you have to manually source 'hm-session-vars.sh'
  # located at either
  #
  #  ~/.nix-profile/etc/profile.d/hm-session-vars.sh
  #
  # or
  #
  #  ~/.local/state/nix/profiles/profile/etc/profile.d/hm-session-vars.sh
  #
  # or
  #
  #  /etc/profiles/per-user/ugninesirdis/etc/profile.d/hm-session-vars.sh
  #
  home.sessionVariables = {
    EDITOR = "emacs";
  };

  programs.git = {
    enable = true;
    lfs.enable = true;

    settings = {
      alias = {
        st = "status";
        ci = "commit";
        br = "branch";
        co = "checkout";
        backport = "!f() { set -x; git cherry-pick -X ignore-space-at-eol -x \"$@\"; }; f";
        lg = "log --graph";
      };

      user = {
        name = "Vasily Gerasimov";
        email = "UgnineSirdis@ydb.tech";
      };

      core.editor = "emacs";
      fetch.prune = true;
      merge.conflictStyle = "zdiff3";
      rerere.enabled = true;
      protocol.version = 2;

      credential = {
        "https://github.com".helper = [
          ""
          "!${pkgs.gh}/bin/gh auth git-credential"
        ];
        "https://gitlab.nebius.dev".helper = [
          ""
          "!${pkgs.glab}/bin/glab auth git-credential"
        ];
      };
    };

    includes = map (directory: {
      condition = "gitdir:~/${directory}/";
      contents = {
        user = {
          name = "Vasilii Gerasimov";
          email = "galaxycrab@nebius.com";
        };
        url."git@gitlab.nebius.dev:".insteadOf = "https://gitlab.nebius.dev/";
        protocol.version = 2;
      };
    }) [ "nebo" "manifests" ];
  };

  # Let Home Manager install and manage itself.
  programs.home-manager.enable = true;
}
