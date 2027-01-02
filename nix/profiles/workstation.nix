{ config, lib, pkgs, ... }:

let
  inherit (lib.hm) gvariant;
  inherit (pkgs.stdenv) hostPlatform;

  appArmor = pkgs.callPackage ../packages/apparmor/profile.nix { };
  firefoxAppArmor = appArmor {
    name = "nix-firefox";
    application = "Firefox";
    executable = "${config.programs.firefox.finalPackage}/lib/firefox/{firefox,firefox-bin}";
  };
  slackAppArmor = appArmor {
    name = "nix-slack";
    application = "Slack";
    executable = "${pkgs.slack}/lib/slack/slack";
  };

  gnomeShellMajor = builtins.getEnv "HM_GNOME_SHELL_MAJOR";
  extensionUuid = "layout-hotkeys@max.post.space.gmail.com";
  extensionPath = "share/gnome-shell/extensions/${extensionUuid}";

  # These releases predate the GNOME versions in the pinned Nixpkgs extension sets.
  olderLayoutHotkeys = lib.mapAttrs (_: { version, hash }:
    pkgs.stdenvNoCC.mkDerivation {
      pname = "gnome-shell-extension-layout-hotkeys";
      inherit version;
      src = pkgs.fetchFromGitHub {
        owner = "MrDvorak";
        repo = "layout-hotkeys";
        rev = "v${version}";
        inherit hash;
      };
      nativeBuildInputs = [ pkgs.buildPackages.glib ];
      buildPhase = ''
        runHook preBuild
        glib-compile-schemas --strict src/schemas
        runHook postBuild
      '';
      installPhase = ''
        runHook preInstall
        mkdir -p "$out/${extensionPath}"
        cp -r src/. "$out/${extensionPath}/"
        runHook postInstall
      '';
    }) {
      "45" = { version = "1.0"; hash = "sha256-gd/Z/U9lme2DEhYtk7IV2ep//YsVN8l53fGUKyCTaMo="; };
      "46" = { version = "2.0"; hash = "sha256-0yriU8jCFKUCsOqqtPm5rpxPqguf7Opc8g1PbE9CVKg="; };
      "47" = { version = "3.0"; hash = "sha256-IYiVbTNEkmVdcZS6CLHN1Hdhs2ipu3FW+MX+5GG1oGQ="; };
      "48" = { version = "4.0"; hash = "sha256-NyCR/1RgkyZUHyXZz8u98U+FszTkdutYidLlp/cai/0="; };
    };
  layoutHotkeysRelease = (olderLayoutHotkeys // {
    "49" = pkgs.gnome49Extensions.${extensionUuid};
    "50" = pkgs.gnome50Extensions.${extensionUuid};
    "51" = pkgs.gnome51Extensions.${extensionUuid};
  }).${gnomeShellMajor} or null;

  layoutHotkeys = if layoutHotkeysRelease == null then null else
    layoutHotkeysRelease.overrideAttrs (old: {
      postInstall = (old.postInstall or "") + ''
        extensionDir="$out/${extensionPath}"

        # Keep the extension loaded while GNOME's screen shield is active.
        ${lib.getExe pkgs.buildPackages.jq} \
          '.["session-modes"] = (((.["session-modes"] // ["user"]) + ["unlock-dialog"]) | unique)' \
          "$extensionDir/metadata.json" > "$extensionDir/metadata.json.tmp"
        mv "$extensionDir/metadata.json.tmp" "$extensionDir/metadata.json"

        # Allow the existing shortcuts on the lock screen and in its password dialog.
        substituteInPlace "$extensionDir/extension.js" --replace-fail \
          'Shell.ActionMode.NORMAL | Shell.ActionMode.OVERVIEW,' \
          'Shell.ActionMode.NORMAL | Shell.ActionMode.OVERVIEW | Shell.ActionMode.LOCK_SCREEN | Shell.ActionMode.UNLOCK_SCREEN,'
      '';
    });
in
{
  imports = [
    ./remote.nix
    ../packages/bitwarden
    ../packages/chatgpt
    ../packages/chrome
    ../packages/claude-desktop
    ../packages/vscode
  ];

  targets.genericLinux.gpu.enable =
    hostPlatform.isLinux && !(builtins.pathExists "/etc/NIXOS");

  nixpkgs.config.allowUnfreePackages = [
    "slack"
    "spotify"
    "yEd"
    "zoom"
  ];

  programs.firefox.enable = true;

  home.packages = with pkgs; [
    gnome-tweaks
    gnome-extensions-app

    anki
    dia
    gedit
    gimp
    inkscape
    kdePackages.kate
    opencode-desktop
    telegram-desktop
    vlc
    whatsie
    yed

    # fonts
    inter
    jetbrains-mono
    nerd-fonts.jetbrains-mono
    noto-fonts
    roboto
  ] ++ lib.filter (lib.meta.availableOn hostPlatform) [
    slack
    spotify
    zoom-us
  ];

  home.activation.checkFirefoxAppArmor = lib.mkIf hostPlatform.isLinux (
    lib.hm.dag.entryAfter [ "writeBoundary" ] firefoxAppArmor.activationCheck
  );

  home.activation.checkSlackAppArmor = lib.mkIf
    (hostPlatform.isLinux && lib.meta.availableOn hostPlatform pkgs.slack)
    (lib.hm.dag.entryAfter [ "writeBoundary" ] slackAppArmor.activationCheck);

  xdg.desktopEntries.yed = {
    name = "yEd Graph Editor";
    exec = "${lib.getExe pkgs.yed} %f";
    categories = [ "Graphics" ];
  };

  fonts.fontconfig = {
    enable = true;
    antialiasing = true;
    hinting = "none";
    subpixelRendering = "none";
  };

  dconf.settings."org/gnome/desktop/interface" = {
    color-scheme = "prefer-dark";
    gtk-theme = "Yaru-dark";
    font-name = "Inter 11";
    monospace-font-name = "JetBrainsMono Nerd Font 11";
    font-hinting = "none";
    font-antialiasing = "grayscale";
  };

  dconf.settings."org/gnome/desktop/input-sources".sources = map gvariant.mkTuple [
    [ "xkb" "us" ]
    [ "xkb" "ru" ]
    [ "xkb" "il" ]
  ];

  dconf.settings."org/gnome/shell/extensions/layout-hotkeys" = {
    switch-to-layout-1 = [ "<Alt>1" ];
    switch-to-layout-2 = [ "<Alt>2" ];
    switch-to-layout-3 = [ "<Alt>3" ];
  } // lib.genAttrs (map (n: "switch-to-layout-${toString n}") (lib.range 4 10))
    (_: gvariant.mkEmptyArray gvariant.type.string);

  warnings = lib.optional (gnomeShellMajor != "" && layoutHotkeys == null)
    "Layout Hotkeys has no packaged release for GNOME ${gnomeShellMajor}.";

  xdg.dataFile = lib.mkIf (layoutHotkeys != null) {
    "gnome-shell/extensions/${extensionUuid}".source = "${layoutHotkeys}/${extensionPath}";
  };

  # Enable only this extension at login.
  xdg.configFile = lib.mkIf (layoutHotkeys != null) {
    "autostart/layout-hotkeys.desktop".text = ''
      [Desktop Entry]
      Type=Application
      Name=Enable Layout Hotkeys
      Exec=gnome-extensions enable ${extensionUuid}
      OnlyShowIn=GNOME;
      NoDisplay=true
    '';
  };
}
