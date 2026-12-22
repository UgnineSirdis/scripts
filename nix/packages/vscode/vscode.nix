{
  fetchurl,
  nix-vscode-extensions,
  stdenv,
  vscode,
  vscode-extensions,
  vscode-utils,
  vscode-with-extensions,
}:

let
  extensions = nix-vscode-extensions.extensions.${stdenv.hostPlatform.system};
  marketplace = (extensions.forVSCodeVersion vscode.version).vscode-marketplace;
in
vscode-with-extensions.override {
  inherit vscode;
  vscodeExtensions = with vscode-extensions; [
    ms-python.python
    ms-vscode.hexeditor
    ms-vscode.cpptools
    ms-vscode-remote.remote-ssh
    ms-azuretools.vscode-containers
    docker.docker
    golang.go
    jnoortheen.nix-ide
    llvm-vs-code-extensions.vscode-clangd
    marketplace.ms-vscode.cpptools-themes
    marketplace.cnshenj.vscode-task-manager
    github.vscode-pull-request-github
    marketplace.drblury.protobuf-vsc
    marketplace.openai.chatgpt
    marketplace.eamodio.gitlens
    marketplace.davidanson.vscode-markdownlint
    (vscode-utils.buildVscodeExtension {
      pname = "ydbcode";
      vscodeExtUniqueId = "UgnineSirdis.ydbcode";
      vscodeExtPublisher = "UgnineSirdis";
      vscodeExtName = "ydbcode";
      version = "1.1.0";
      src = fetchurl {
        url = "https://github.com/UgnineSirdis/ydb-code-ext/releases/download/v1.1.0/ydbcode-1.1.0.vsix";
        hash = "sha256:97e98c0155a274dc442806469c14f565e0118dfc49d3896c487d19399db70498";
      };
    })
  ];
}
