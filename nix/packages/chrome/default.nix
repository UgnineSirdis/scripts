{ lib, pkgs, ... }:

let
  chrome = pkgs.callPackage ./chrome.nix { };
  inherit (chrome) appArmor;
in
{
  nixpkgs.config.allowUnfreePackages = [ "google-chrome" ];
  home.packages = [ chrome ];

  home.activation.checkChromeAppArmor = lib.mkIf pkgs.stdenv.hostPlatform.isLinux (
    lib.hm.dag.entryAfter [ "writeBoundary" ] ''
      usernsRestriction=/proc/sys/kernel/apparmor_restrict_unprivileged_userns
      if [[ -r "$usernsRestriction" && $(<"$usernsRestriction") == 1 ]] &&
         ! ${pkgs.diffutils}/bin/cmp -s ${appArmor.profile} ${appArmor.path}; then
        warnEcho "The AppArmor profile for this Google Chrome build needs to be installed. Run:"
        warnEcho "  sudo ${appArmor.installer}"
      fi
    ''
  );
}
