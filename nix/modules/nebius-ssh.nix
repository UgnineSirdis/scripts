let
  ivmSettings = {
    User = "galaxycrab";
    IdentityFile = "~/.ssh/id_ed25519";
    IdentitiesOnly = true;
    ForwardAgent = true;
    AddKeysToAgent = true;
    ServerAliveInterval = 60;
    ServerAliveCountMax = 10;
  };

  ivmProxySettings = ivmSettings // {
    ProxyJump = "ivm";
  };
in
{
  programs.ssh.settings = {
    ivm = ivmSettings // {
      HostName = "galaxycrab-ivm";
    };

    ydb-common-1 = ivmProxySettings // {
      # ydb-common1-ivm.nebius.ts.net
      HostName = "192.168.0.15";
    };

    ydb-common-2 = ivmProxySettings // {
      # ydb-common2-ivm.nebius.ts.net
      HostName = "192.168.0.18";
    };

    gitlab-nebius = {
      header = ''Match host gitlab.nebius.dev exec "nsh repository-login --add-keys-to-agent=true"'';
      PreferredAuthentications = "publickey";
      User = "git";
      IdentityFile = "~/.nsh/repository-ssh/id";
      CertificateFile = "~/.nsh/repository-ssh/id-cert.pub";
      IdentitiesOnly = true;
    };
  };
}
