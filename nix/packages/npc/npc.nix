{
  fetchurl,
  runCommand,
  stdenvNoCC,
}:

let
  release = builtins.fromJSON (builtins.readFile ./npc-release.json);
  inherit (stdenvNoCC.hostPlatform) system;
  artifact = release.artifacts.${system} or (throw "Nebius npc has no release for ${system}");
  src = fetchurl { inherit (artifact) url hash; };
in
runCommand "nebius-npc-${release.version}" { inherit src; } ''
  install -Dm755 "$src" "$out/bin/npc"
''
