{
  lib,
  stdenv,
  fetchurl,
  autoPatchelfHook,
  dpkg,
  makeWrapper,
  wrapGAppsHook3,
  alsa-lib,
  at-spi2-core,
  cairo,
  cups,
  dbus,
  expat,
  glib,
  gtk3,
  libcap_ng,
  libgbm,
  libseccomp,
  libx11,
  libxcb,
  libxcomposite,
  libxdamage,
  libxext,
  libxfixes,
  libxkbcommon,
  libxrandr,
  nspr,
  nss,
  pango,
  systemdLibs,
  libGL,
  libayatana-appindicator,
  libnotify,
  libpulseaudio,
  libsecret,
  pipewire,
  bubblewrap,
  gitMinimal,
  openssh,
  socat,
  trash-cli,
  xdg-utils,
}:

let
  release = builtins.fromJSON (builtins.readFile ./claude-desktop-release.json);
  inherit (stdenv.hostPlatform) system;
  artifact = release.artifacts.${system} or (throw "Claude Desktop has no release for ${system}");
in
stdenv.mkDerivation {
  pname = "claude-desktop";
  inherit (release) version;
  src = fetchurl { inherit (artifact) url hash; };

  nativeBuildInputs = [ autoPatchelfHook dpkg makeWrapper wrapGAppsHook3 ];
  buildInputs = [
    alsa-lib at-spi2-core cairo cups dbus expat glib gtk3 libcap_ng libgbm
    libseccomp libx11 libxcb libxcomposite libxdamage libxext libxfixes
    libxkbcommon libxrandr nspr nss pango pipewire stdenv.cc.cc.lib systemdLibs
  ];
  runtimeDependencies = [
    libGL libayatana-appindicator libnotify libpulseaudio libsecret
  ];

  dontWrapGApps = true;
  dontBuild = true;
  unpackPhase = ''
    runHook preUnpack
    (
      set -o pipefail
      dpkg-deb --fsys-tarfile "$src" | tar -xf - --no-same-owner --no-same-permissions \
        --exclude='./usr/lib/claude-desktop/chrome-sandbox'
    )
    runHook postUnpack
  '';

  installPhase = ''
    runHook preInstall
    mkdir -p "$out/bin" "$out/lib" "$out/share"
    cp -a usr/lib/claude-desktop "$out/lib/"
    cp -a usr/share/applications usr/share/icons "$out/share/"
    substituteInPlace "$out/share/applications/com.anthropic.Claude.desktop" \
      --replace-fail 'Exec=claude-desktop' "Exec=$out/bin/claude-desktop"
    runHook postInstall
  '';

  # The setuid helper is omitted from the Nix package. Electron uses user namespaces.
  preFixup = ''
    addAutoPatchelfSearchPath "$out/lib/claude-desktop"
    makeWrapper "$out/lib/claude-desktop/claude-desktop" "$out/bin/claude-desktop" \
      "''${gappsWrapperArgs[@]}" \
      --prefix PATH : ${lib.makeBinPath [ bubblewrap gitMinimal openssh socat trash-cli xdg-utils ]} \
      --add-flags "--disable-setuid-sandbox"
  '';

  meta = {
    description = "Official Claude Desktop app for Linux";
    homepage = "https://code.claude.com/docs/en/desktop-linux";
    license = lib.licenses.unfree;
    mainProgram = "claude-desktop";
    platforms = builtins.attrNames release.artifacts;
  };
}
