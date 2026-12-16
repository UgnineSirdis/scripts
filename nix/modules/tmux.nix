{
  programs.tmux = {
    enable = true;
    mouse = true;
    terminal = "screen-256color";
    historyLimit = 30000;
    baseIndex = 1;

    # Keep the default socket path so existing sessions remain reachable.
    secureSocket = false;

    extraConfig = ''
      set -g status-style "fg=black,bg=green"
    '';
  };
}
