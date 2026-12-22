{ lib, pkgs, ... }:

let
  claude = pkgs.callPackage ./claude-desktop.nix { };
  appArmor = pkgs.callPackage ../apparmor/profile.nix { } {
    name = "nix-claude-desktop";
    application = "Claude Desktop";
    executable = "${claude}/lib/claude-desktop/claude-desktop";
  };
in
{
  nixpkgs.config.allowUnfreePackages = [ "claude-desktop" ];
  home.packages = [ claude ];

  home.activation.checkClaudeAppArmor = lib.mkIf pkgs.stdenv.hostPlatform.isLinux (
    lib.hm.dag.entryAfter [ "writeBoundary" ] appArmor.activationCheck
  );
}
