{ config, lib, pkgs, ... }:

let
  colors = builtins.mapAttrs (_: code: ''\[\e[${code}m\]'') {
    black = "0;30";
    darkGrey = "1;30";
    red = "0;31";
    lightRed = "1;31";
    green = "0;32";
    lightGreen = "1;32";
    orange = "0;33";
    yellow = "1;33";
    blue = "0;34";
    lightBlue = "1;34";
    purple = "0;35";
    lightPurple = "1;35";
    cyan = "0;36";
    lightCyan = "1;36";
    lightGrey = "0;37";
    white = "1;37";
    reset = "0";
  };

  formatPrompt = shellName:
    lib.escapeShellArg colors.white
    + shellName
    + lib.escapeShellArg ''${colors.reset}:${colors.lightBlue}\w${colors.reset}\$ '';
  promptForHost = host: name: ''
    ${lib.escapeShellArg host})
      PS1=${formatPrompt (lib.escapeShellArg name)}
      ;;
  '';

  sshAgentSocket = ''"$HOME/.ssh/ssh_auth_sock"'';
in
{
  options.programs.bash.serverNames = lib.mkOption {
    type = lib.types.attrsOf lib.types.str;
    default = { };
    description = "Bash prompt display names keyed by the short hostname.";
  };

  config.programs.bash = {
    enable = true;
    sessionVariables = {
      NIX_CONFIGURATION = builtins.getEnv "NIX_CONFIGURATION";
      SCRIPTS_DIR = builtins.getEnv "SCRIPTS_DIR";
    };

    bashrcExtra = ''
      if [[ $- == *i* && -r /etc/skel/.bashrc ]]; then
        . /etc/skel/.bashrc
      fi
    '';

    shellAliases = {
      ll = "ls -alF --color=auto";
      ".." = "cd ..";
      clear_vscode_proc = "pgrep -f -u $USER .vscode-server | xargs --no-run-if-empty kill && pgrep -f -u $USER .ya/tools | xargs --no-run-if-empty kill";

      # tmux
      ta = "tmux -CC attach -t";
      tn = "tmux -CC new";
      tls = "tmux ls";
    };

    profileExtra = ''
      if [[ $- == *i* && -z "''${TMUX:-}" ]]; then
        (
          if sessions=$(tmux ls 2>/dev/null); then
            printf 'tmux sessions:\n%s\n' "$sessions"
          fi
        )
      fi
    '';

    initExtra = ''
      ulimit -c unlimited

      case "''${HOSTNAME%%.*}" in
        ${lib.concatMapAttrsStringSep "\n" promptForHost config.programs.bash.serverNames}
        *) PS1=${formatPrompt ''"''${HOSTNAME%%.*}"''} ;;
      esac

      # Use a stable SSH agent socket path for tmux panes.
      if [[ -S "''${SSH_AUTH_SOCK:-}" && ! -S ${sshAgentSocket} && ( -L ${sshAgentSocket} || ! -e ${sshAgentSocket} ) ]] \
          && ${pkgs.coreutils}/bin/mkdir -p -m 700 -- "$HOME/.ssh" \
          && ${pkgs.coreutils}/bin/ln -sfnT -- "$SSH_AUTH_SOCK" ${sshAgentSocket}; then
        export PREV_SSH_AUTH_SOCK="$SSH_AUTH_SOCK"
      fi
      if [[ -S ${sshAgentSocket} || ! -S "''${SSH_AUTH_SOCK:-}" ]]; then
        export SSH_AUTH_SOCK=${sshAgentSocket}
      fi
    '';
  };
}
