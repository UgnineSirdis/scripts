{
  google-chrome,
  lib,
  python3,
  writeScript,
  writeText,
}:

let
  extensions = {
    adblock-plus = "cfhdojbkjhnklbpkdaibdccddilifddb";
    adobe-acrobat = "efaidnbmnnnibpcajpcglclefindmkaj";
    bitwarden = "nngceckbapebfimnlniiiahkandclblb";
    requestly = "mdnleldcmiljblolnjhpnblkcekpdkpa";
    swagger-ui = "liacakmdhalagfjlfdofigfoiocghoej";
  };

  manifest = writeText "chrome-web-store-extension.json" (builtins.toJSON {
    external_update_url = "https://clients2.google.com/service/update2/crx";
  });
in
google-chrome.overrideAttrs (finalAttrs: old: {
  # Chrome on Linux reads external extension manifests beside its executable.
  postInstall = (old.postInstall or "") + ''
    extensionDir="$out/share/google/chrome/extensions"
    mkdir -p "$extensionDir"
    ${lib.concatMapStringsSep "\n" (id: ''
      install -m444 ${manifest} "$extensionDir/${id}.json"
    '') (builtins.attrValues extensions)}
  '';

  passthru = (old.passthru or { }) // {
    appArmor = rec {
      path = "/etc/apparmor.d/nix-google-chrome";
      profile = writeText "nix-google-chrome.apparmor" ''
        abi <abi/4.0>,
        include <tunables/global>

        profile nix-google-chrome ${finalAttrs.finalPackage}/share/google/chrome/chrome flags=(unconfined) {
          userns,
        }
      '';
      installer = writeScript "install-nix-google-chrome-apparmor" ''
        #!${lib.getExe python3} -I
        ${builtins.replaceStrings
          [ "@profile_source@" "@profile_target@" ]
          [ "${profile}" path ]
          (builtins.readFile ./install_chrome_apparmor.py)}
      '';
    };
  };
})
