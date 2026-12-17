{ lib, ... }:

let
  serverNames = {
    ydb-common1-ivm = "ydb1";
    ydb-common2-ivm = "ydb2";
    galaxycrab-ivm = "ivm";
  };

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
in
{
  programs.bash = {
    enable = true;
    sessionVariables.NIX_CONFIGURATION = builtins.getEnv "NIX_CONFIGURATION";

    bashrcExtra = ''
      if [[ $- == *i* && -r /etc/skel/.bashrc ]]; then
        . /etc/skel/.bashrc
      fi
    '';

    shellAliases = {
      ll = "ls -alF --color=auto";
      ".." = "cd ..";

      # tmux
      ta = "tmux -CC attach -t";
      tn = "tmux -CC new";
      tls = "tmux ls";
    };

    initExtra = ''
      case "''${HOSTNAME%%.*}" in
        ${lib.concatMapAttrsStringSep "\n" promptForHost serverNames}
        *) PS1=${formatPrompt ''"''${HOSTNAME%%.*}"''} ;;
      esac
    '';
  };
}
