{
  description = "nix-darwin configuration";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.11";
    nix-darwin.url = "github:nix-darwin/nix-darwin/nix-darwin-26.11";
    nix-darwin.inputs.nixpkgs.follows = "nixpkgs";
    mac-app-util.url = "github:hraban/mac-app-util";
    nix-vscode-extensions = {
      url = "github:nix-community/nix-vscode-extensions";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs = inputs@{ self, nix-darwin, nixpkgs, mac-app-util, nix-vscode-extensions }: {
    darwinConfigurations."NB-C02GX4JPQ6LT" = nix-darwin.lib.darwinSystem {
      specialArgs = { inherit inputs; };
      modules = [
        ({ pkgs, inputs, ... }:
        let
          extensions = inputs.nix-vscode-extensions.extensions.${pkgs.stdenv.hostPlatform.system};
          marketplace = (extensions.forVSCodeVersion pkgs.vscode.version).vscode-marketplace;
        in
        {
          nixpkgs.overlays = [
            inputs.nix-vscode-extensions.overlays.default
          ];

          environment.systemPackages = [
            pkgs.vim
            pkgs.telegram-desktop
            (pkgs.vscode-with-extensions.override {
              vscode = pkgs.vscode;
              vscodeExtensions = with pkgs.vscode-extensions; [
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
                (pkgs.vscode-utils.buildVscodeExtension {
                  pname = "ydbcode";
                  vscodeExtUniqueId = "UgnineSirdis.ydbcode";
                  vscodeExtPublisher = "UgnineSirdis";
                  vscodeExtName = "ydbcode";
                  version = "1.1.0";
                  src = pkgs.fetchurl {
                    url = "https://github.com/UgnineSirdis/ydb-code-ext/releases/download/v1.1.0/ydbcode-1.1.0.vsix";
                    hash = "sha256:97e98c0155a274dc442806469c14f565e0118dfc49d3896c487d19399db70498";
                  };
                })
              ];
            })
          ];

          nixpkgs.config.allowUnfree = true;

          security.pki.certificateFiles = [
            ./certs/ca-certificates.crt
          ];

          nix.settings.experimental-features = "nix-command flakes";
          system.stateVersion = 6;
          nixpkgs.hostPlatform = "aarch64-darwin";
        })
      ];
    };
  };
}
