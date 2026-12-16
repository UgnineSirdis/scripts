{
  programs.bash = {
    enable = true;
    shellAliases = {
      ll = "ls -alF --color=auto";
      ".." = "cd ..";

      # tmux
      ta = "tmux -CC attach -t";
      tn = "tmux -CC new";
      tls = "tmux ls";
    };
  };
}
