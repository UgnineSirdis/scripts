{ lib, pkgs, ... }:

let
  bitwarden = pkgs.bitwarden-desktop;
  electronPath = pkgs.runCommand "bitwarden-electron-path" { } ''
    # Follow the Electron selected by the installed Bitwarden launcher.
    launcher="$(sed -nE 's@^exec (-a "\$0" )?"(/nix/store/[^/"]+/bin/electron)"([[:space:]].*)?$@\2@p' ${lib.getExe bitwarden})"
    if [[ "$launcher" != /nix/store/*/bin/electron || ! -x "$launcher" ]]; then
      echo "Cannot find the Electron launcher in ${lib.getExe bitwarden}" >&2
      exit 1
    fi

    if ! electron="$(readlink -e -- "''${launcher%/bin/electron}/libexec/electron/electron")" ||
       [[ "$electron" != /nix/store/*/libexec/electron/electron || ! -x "$electron" ]]; then
      echo "Cannot locate the Electron executable for $launcher" >&2
      exit 1
    fi
    printf '%s\n' "$electron" > "$out"
  '';
  appArmor = pkgs.callPackage ../apparmor/profile.nix { } {
    name = "nix-bitwarden-electron";
    application = "Bitwarden Electron";
    executable = electronPath;
  };
in
{
  home.packages = [ bitwarden pkgs.bitwarden-cli ];

  home.activation.checkBitwardenAppArmor = lib.mkIf pkgs.stdenv.hostPlatform.isLinux (
    lib.hm.dag.entryAfter [ "writeBoundary" ] appArmor.activationCheck
  );
}
