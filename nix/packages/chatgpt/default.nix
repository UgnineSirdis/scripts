{ lib, pkgs, ... }:

let
  inherit (pkgs) chatgpt;
  appArmor = pkgs.callPackage ../apparmor/profile.nix { } {
    name = "nix-chatgpt";
    application = "ChatGPT";
    executable = "${chatgpt}/lib/chatgpt/ChatGPT";
  };
in
{
  nixpkgs.config.allowUnfreePackages = [
    "chatgpt"
    "chatgpt-primary-runtime"
  ];
  home.packages = [ chatgpt ];

  home.activation.checkChatGPTAppArmor = lib.mkIf pkgs.stdenv.hostPlatform.isLinux (
    lib.hm.dag.entryAfter [ "writeBoundary" ] appArmor.activationCheck
  );
}
