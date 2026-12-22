{ lib, pkgs, nix-vscode-extensions, ... }:

let
  inherit (pkgs) vscode;
  editor = pkgs.callPackage ./vscode.nix { inherit vscode nix-vscode-extensions; };
  appArmor = pkgs.callPackage ../apparmor/profile.nix { } {
    name = "nix-vscode";
    application = "Visual Studio Code";
    executable = "${vscode}/lib/vscode/${vscode.executableName}";
  };
in
{
  nixpkgs.config.allowUnfreePackages = [
    "vscode"
    "vscode-extension-ms-vscode-cpptools"
    "vscode-extension-ms-vscode-remote-remote-ssh"
  ];
  home.packages = [ editor ];

  home.activation.checkVSCodeAppArmor = lib.mkIf pkgs.stdenv.hostPlatform.isLinux (
    lib.hm.dag.entryAfter [ "writeBoundary" ] appArmor.activationCheck
  );
}
