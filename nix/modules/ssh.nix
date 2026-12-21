{
  programs.ssh = {
    enable = true;
    enableDefaultConfig = false;
    settings."*".ConnectTimeout = 10;
  };
}
