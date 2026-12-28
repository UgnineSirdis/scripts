{ lib, pkgs, ... }:

let
  repositoryRoot = "$(${pkgs.python3}/bin/python3 ${../../repository_root.py})";
  ya = ''"${repositoryRoot}/ya"'';
  bazel = ''"${repositoryRoot}/bazel"'';

  claudeGatewayEnv = {
    ANTHROPIC_BASE_URL = "https://ai-gateway.nebius.dev/anthropic";
    ANTHROPIC_API_KEY = "sk-ant-api03-gateway-placeholder";
    CLAUDE_CODE_GATEWAY_HINT_HEADERS = "1";
  };

  ydbClusterAliasesFor = name: cluster: namespace: jumpNamespace: profile:
    let
      region = builtins.head (lib.splitString "-" cluster);
      context = "bastion-${region}-${cluster}";
    in
    {
      "jump-${name}" = "tsh kube login --proxy=bastion.${region}.nebiusinfra.net:443 ${cluster} && kubectl exec -it ydb-jump-host-0 -n ${jumpNamespace} -- env YDB_TOKEN=$(npc --profile ${profile} iam get-access-token) bash";
      "k9s-${name}" = "kubectl config use-context ${context} && k9s -n ${namespace}";
    };

  ydbAliases = lib.mergeAttrsList [
    (ydbClusterAliasesFor "test" "man-common-testing" "ydb-global" "ydb-global" "testing")
    (ydbClusterAliasesFor "test-man-disks-ext" "man-compute-testing" "ydb-disks-ext" "ydb-disks-ext" "testing")
    (ydbClusterAliasesFor "test-man-disks-int" "man-common-testing" "ydb-disks-int" "ydb-global" "testing")
    (ydbClusterAliasesFor "test-man-s3" "man-common-testing" "ydb-s3-pre" "ydb-global" "testing")
    (ydbClusterAliasesFor "test-man-s3-beta" "man-common-testing" "ydb-s3" "ydb-global" "testing")
    (ydbClusterAliasesFor "test-kcs" "kcs-common-testing" "ydb-global" "ydb-global" "testing")
    (ydbClusterAliasesFor "test-kcs-disks-ext" "kcs-compute-testing" "ydb-disks-ext" "ydb-disks-ext" "testing")
    (ydbClusterAliasesFor "test-kcs-disks-int" "kcs-common-testing" "ydb-disks-int" "ydb-global" "testing")
    (ydbClusterAliasesFor "dev" "man-ydb-dev" "ydb-dev" "ydb-dev" "testing")
    (ydbClusterAliasesFor "slice" "man-ydb-dev" "ydb-slice-1" "ydb-dev" "testing")
    (ydbClusterAliasesFor "dev-disks" "man-ydb-dev" "ydb-disks-dev" "ydb-dev" "testing")
    (ydbClusterAliasesFor "dev-s3" "man-ydb-dev" "ydb-s3-dev" "ydb-dev" "testing")
    (ydbClusterAliasesFor "dev-fullflash" "man-ydb-dev" "ydb-fullflash-dev" "ydb-dev" "testing")
    (ydbClusterAliasesFor "dev-fullflash-perf" "man-ydb-dev" "ydb-fullflash-env-perf" "ydb-dev" "testing")
    (ydbClusterAliasesFor "dev-fullflash-s1" "man-ydb-dev" "ydb-fullflash-env-s1" "ydb-dev" "testing")
    (ydbClusterAliasesFor "dev-fullflash-storage" "man-ydb-dev" "ydb-fullflash-env-storage" "ydb-dev" "testing")
    (ydbClusterAliasesFor "preprod-man-disks-ext" "man-compute-preprod" "ydb-disks-ext" "ydb" "testing")

    (ydbClusterAliasesFor "prod-bic" "bic-common-prod" "ydb-common" "ydb-common" "prod")
    (ydbClusterAliasesFor "prod-bic-disks-ext" "bic-compute-prod" "ydb-disks-ext-a" "ydb-disks-ext-a" "prod")
    (ydbClusterAliasesFor "prod-bic-disks-int" "bic-common-prod" "ydb-disks-int-a" "ydb-common" "prod")
    (ydbClusterAliasesFor "prod-bst" "bst-common-prod" "ydb-common" "ydb-common" "prod")
    (ydbClusterAliasesFor "prod-bst-disks-ext" "bst-compute-prod" "ydb-disks-ext-a" "ydb-disks-ext-a" "prod")
    (ydbClusterAliasesFor "prod-bst-disks-int" "bst-common-prod" "ydb-disks-int-a" "ydb-common" "prod")
    (ydbClusterAliasesFor "prod-eee" "eee-common-prod" "ydb-common" "ydb-common" "prod")
    (ydbClusterAliasesFor "prod-eee-disks-ext" "eee-compute-prod" "ydb-disks-ext-a" "ydb-disks-ext-a" "prod")
    (ydbClusterAliasesFor "prod-eee-disks-int" "eee-common-prod" "ydb-disks-int-a" "ydb-common" "prod")
    (ydbClusterAliasesFor "prod-irg" "irg-common-prod" "ydb-common" "ydb-common" "prod")
    (ydbClusterAliasesFor "prod-irg-disks-ext" "irg-compute-prod" "ydb-disks-ext-a" "ydb-disks-ext-a" "prod")
    (ydbClusterAliasesFor "prod-irg-disks-int" "irg-common-prod" "ydb-disks-int-a" "ydb-common" "prod")
    (ydbClusterAliasesFor "prod-irg-s3" "irg-common-prod" "ydb-s3" "ydb-common" "prod")
    (ydbClusterAliasesFor "prod-kao" "kao-common-prod" "ydb-common" "ydb-common" "prod")
    (ydbClusterAliasesFor "prod-kao-disks-ext" "kao-compute-prod" "ydb-disks-ext-a" "ydb-disks-ext-a" "prod")
    (ydbClusterAliasesFor "prod-kao-disks-int" "kao-common-prod" "ydb-disks-int-a" "ydb-common" "prod")
    (ydbClusterAliasesFor "prod-kcs" "kcs-common-prod" "ydb-common" "ydb-common" "prod")
    (ydbClusterAliasesFor "prod-kcs-disks-ext" "kcs-compute-prod" "ydb-disks-ext-a" "ydb-disks-ext-a" "prod")
    (ydbClusterAliasesFor "prod-kcs-disks-int" "kcs-common-prod" "ydb-disks-int-a" "ydb-common" "prod")
    (ydbClusterAliasesFor "prod-kcs-s3" "kcs-common-prod" "ydb-s3" "ydb-common" "prod")
    (ydbClusterAliasesFor "prod-kef" "kef-common-prod" "ydb-common" "ydb-common" "prod")
    (ydbClusterAliasesFor "prod-kef-disks-ext" "kef-compute-prod" "ydb-disks-ext-a" "ydb-disks-ext-a" "prod")
    (ydbClusterAliasesFor "prod-kef-disks-int" "kef-common-prod" "ydb-disks-int-a" "ydb-common" "prod")
    (ydbClusterAliasesFor "prod-kef-s3" "kef-common-prod" "ydb-s3" "ydb-common" "prod")
    (ydbClusterAliasesFor "prod-lcp" "lcp-common-prod" "ydb-common" "ydb-common" "prod")
    (ydbClusterAliasesFor "prod-lcp-disks-ext" "lcp-compute-prod" "ydb-disks-ext-a" "ydb-disks-ext-a" "prod")
    (ydbClusterAliasesFor "prod-lcp-disks-int" "lcp-common-prod" "ydb-disks-int-a" "ydb-common" "prod")
    (ydbClusterAliasesFor "prod-lcp-s3" "lcp-common-prod" "ydb-s3-ff" "ydb-common" "prod")
    (ydbClusterAliasesFor "prod-lne" "lne-common-prod" "ydb-common" "ydb-common" "prod")
    (ydbClusterAliasesFor "prod-lne-disks-ext" "lne-compute-prod" "ydb-disks-ext-a" "ydb-disks-ext-a" "prod")
    (ydbClusterAliasesFor "prod-lne-disks-int" "lne-common-prod" "ydb-disks-int-a" "ydb-common" "prod")
    (ydbClusterAliasesFor "prod-mad" "mad-common-prod" "ydb-common" "ydb-common" "prod")
    (ydbClusterAliasesFor "prod-mad-disks-ext" "mad-compute-prod" "ydb-disks-ext-a" "ydb-disks-ext-a" "prod")
    (ydbClusterAliasesFor "prod-mad-disks-int" "mad-common-prod" "ydb-disks-int-a" "ydb-common" "prod")
    (ydbClusterAliasesFor "prod-man" "man-common-prod" "ydb-common" "ydb-common" "prod")
    (ydbClusterAliasesFor "prod-man-disks-ext" "man-compute-prod" "ydb-disks-ext-a" "ydb-disks-ext-a" "prod")
    (ydbClusterAliasesFor "prod-man-disks-int" "man-common-prod" "ydb-disks-int-a" "ydb-common" "prod")
    (ydbClusterAliasesFor "prod-man-s3" "man-common-prod" "ydb-s3" "ydb-common" "prod")
    (ydbClusterAliasesFor "prod-mas" "mas-common-prod" "ydb-common" "ydb-common" "prod")
    (ydbClusterAliasesFor "prod-mas-disks-ext" "mas-compute-prod" "ydb-disks-ext-a" "ydb-disks-ext-a" "prod")
    (ydbClusterAliasesFor "prod-mas-disks-int" "mas-common-prod" "ydb-disks-int-a" "ydb-common" "prod")
    (ydbClusterAliasesFor "prod-mas-s3" "mas-common-prod" "ydb-s3" "ydb-common" "prod")
    (ydbClusterAliasesFor "prod-mdc" "mdc-common-prod" "ydb-common" "ydb-common" "prod")
    (ydbClusterAliasesFor "prod-mdc-disks-ext" "mdc-compute-prod" "ydb-disks-ext-a" "ydb-disks-ext-a" "prod")
    (ydbClusterAliasesFor "prod-mdc-disks-int" "mdc-common-prod" "ydb-disks-int-a" "ydb-common" "prod")
    (ydbClusterAliasesFor "prod-mdc-s3" "mdc-common-prod" "ydb-s3" "ydb-common" "prod")
    (ydbClusterAliasesFor "prod-mdc-s3-test" "mdc-common-prod" "ydb-fullflash-dev" "ydb-common" "prod")
    (ydbClusterAliasesFor "prod-pa10" "pa10-common-prod" "ydb-common" "ydb-common" "prod")
    (ydbClusterAliasesFor "prod-pa10-disks-ext" "pa10-compute-prod" "ydb-disks-ext-a" "ydb-disks-ext-a" "prod")
    (ydbClusterAliasesFor "prod-pa10-disks-int" "pa10-common-prod" "ydb-disks-int-a" "ydb-common" "prod")
    (ydbClusterAliasesFor "prod-pa10-s3" "pa10-common-prod" "ydb-s3" "ydb-common" "prod")
  ];
in
{
  imports = [ ./nebius-ssh.nix ];

  home.packages = [
    (pkgs.callPackage ../packages/npc/npc.nix { })
    (pkgs.callPackage ../packages/nsh/nsh.nix { })
  ];

  home.sessionVariables = claudeGatewayEnv;

  programs.awscli.settings = {
    default = {
      region = "eu-north1";
      endpoint_url = "https://storage.beta.nebius.cloud";
    };
    "profile man-test" = {
      region = "eu-north1";
      endpoint_url = "https://storage.beta.nebius.cloud";
    };
    "profile man-prod" = {
      region = "eu-north1";
      endpoint_url = "https://storage.eu-north1.nebius.cloud";
    };
    "profile man-prod-int" = {
      region = "eu-north1";
      endpoint_url = "https://storage-int.prod.man.nbhost.net";
    };
  };

  programs.claude-code.settings.env = claudeGatewayEnv;

  codingAgents.localSkills = lib.genAttrs [
    "alerting"
    "bazel"
    "find-by-ip"
    "gitlab"
    "grafana"
    "hwaas"
    "infra-k8s"
    "jira"
    "logging"
    "monitoring"
    "nebius-internal-docs"
    "nsh"
    "onyx"
    "paste"
    "plashka"
    "serverinfra"
    "teamcity"
    "tracing"
    "tsunami"
  ] (name: "nebo/skills/${name}") // {
    ydb-stable-branch = "scripts/ydb/skills/ydb-stable-branch";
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

  programs.bash.shellAliases = ydbAliases // {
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
