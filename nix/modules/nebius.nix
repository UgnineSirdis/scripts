{ pkgs, ... }:

let
  repositoryRoot = "$(${pkgs.python3}/bin/python3 ${../../repository_root.py})";
  ya = ''"${repositoryRoot}/ya"'';
  bazel = ''"${repositoryRoot}/bazel"'';
in
{
  home.sessionVariables = {
    ANTHROPIC_BASE_URL = "https://ai-gateway.nebius.dev/anthropic";
    ANTHROPIC_API_KEY = "sk-ant-api03-gateway-placeholder";
    CLAUDE_CODE_GATEWAY_HINT_HEADERS = "1";
  };

  programs.bash.profileExtra = ''
    if [[ $- == *i* && -d "$HOME/ydb" ]]; then
      cd -- "$HOME/ydb"
    fi
  '';

  programs.bash.serverNames = {
    ydb-common1-ivm = "ydb1";
    ydb-common2-ivm = "ydb2";
    galaxycrab-ivm = "ivm";
  };

  programs.bash.shellAliases = {
    cdr = ''cd -- "${repositoryRoot}"'';

    inherit ya bazel;
    yab = "${ya} make --build relwithdebinfo";
    yabd = "${ya} make -d -DBUILD_LANGUAGES=CPP -DCONSISTENT_DEBUG=yes -DOPENSOURCE=yes -DUSE_PREBUILT_TOOLS=no -DAPPLE_SDK_LOCAL=yes -DUSE_CLANG_CL=yes -DUSE_AIO=static -DUSE_ICONV=static -DUSE_IDN=static -DCFLAGS=-fno-omit-frame-pointer";
    yat = "${ya} make -t -A --build relwithdebinfo";
    yatd = "${ya} make -d -DBUILD_LANGUAGES=CPP -DCONSISTENT_DEBUG=yes -DOPENSOURCE=yes -DUSE_PREBUILT_TOOLS=no -DAPPLE_SDK_LOCAL=yes -DUSE_CLANG_CL=yes -DUSE_AIO=static -DUSE_ICONV=static -DUSE_IDN=static -DCFLAGS=-fno-omit-frame-pointer -t -A";
    bt = "${bazel} test --test_summary=detailed  --test_output=all --cache_test_results=no";

    build_restart_local_ydb = "~/ydb/ya make --build relwithdebinfo ~/ydb/ydb/apps/ydbd ~/ydb/ydb/public/tools/local_ydb ~/ydb/ydb/apps/ydb && pgrep -u $USER ydbd | xargs --no-run-if-empty kill && MON_PORT=28040 GRPC_PORT=17690 GRPC_TLS_PORT=17691 IC_PORT=17692 GRPC_EXT_PORT=17693 PUBLIC_HTTP_PORT=28041 ~/ydb/ydb/public/tools/local_ydb/local_ydb start --ydb-binary-path ~/ydb/ydb/apps/ydbd/ydbd --fixed-ports --ydb-working-dir";
    restart_local_ydb = "pgrep -u $USER ydbd | xargs --no-run-if-empty kill && MON_PORT=28040 GRPC_PORT=17690 GRPC_TLS_PORT=17691 IC_PORT=17692 GRPC_EXT_PORT=17693 PUBLIC_HTTP_PORT=28041 ~/ydb/ydb/public/tools/local_ydb/local_ydb start --ydb-binary-path ~/ydb/ydb/apps/ydbd/ydbd --fixed-ports --ydb-working-dir";
    deploy_local_ydb = "~/ydb/ya make --build relwithdebinfo ~/ydb/ydb/apps/ydbd ~/ydb/ydb/public/tools/local_ydb ~/ydb/ydb/apps/ydb && pgrep -u $USER ydbd | xargs --no-run-if-empty kill && MON_PORT=28040 GRPC_PORT=17690 GRPC_TLS_PORT=17691 IC_PORT=17692 GRPC_EXT_PORT=17693 PUBLIC_HTTP_PORT=28041 ~/ydb/ydb/public/tools/local_ydb/local_ydb deploy --ydb-binary-path ~/ydb/ydb/apps/ydbd/ydbd --fixed-ports --ydb-working-dir";
  };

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
