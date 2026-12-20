{
  fetchurl,
  runCommand,
  stdenvNoCC,
}:

let
  release = builtins.fromJSON (builtins.readFile ./nsh-release.json);
  inherit (stdenvNoCC.hostPlatform) system;
  artifact = release.artifacts.${system} or (throw "Nebius NSH has no release for ${system}");
  src = fetchurl { inherit (artifact) url hash; };
in
runCommand "nebius-nsh-${release.version}" { inherit src; } ''
  install -Dm755 "$src" "$out/bin/nsh"
''
