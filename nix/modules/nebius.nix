{ pkgs, ... }:

{
  programs.git = {
    settings.credential."https://gitlab.nebius.dev".helper = [
      ""
      "!${pkgs.glab}/bin/glab auth git-credential"
    ];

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
}
