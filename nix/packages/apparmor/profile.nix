{
  diffutils,
  lib,
  python3,
  runCommand,
  writeScript,
  writeText,
}:

{ name, application, executable }:

let
  profileText = executablePath: ''
    abi <abi/4.0>,
    include <tunables/global>

    profile ${name} ${executablePath} flags=(unconfined) {
      userns,
    }
  '';
in
rec {
  path = "/etc/apparmor.d/${name}";
  # A derivation can supply the path when it is only known after packaging.
  profile =
    if lib.isDerivation executable then
      runCommand "${name}.apparmor" { } ''
        read -r executablePath < ${executable}
        substitute ${writeText "${name}.apparmor.in" (profileText "@executable@")} "$out" \
          --replace-fail '@executable@' "$executablePath"
      ''
    else
      writeText "${name}.apparmor" (profileText executable);
  installer = writeScript "install-${name}-apparmor" ''
    #!${lib.getExe python3} -I
    ${builtins.replaceStrings
      [ "@profile_source@" "@profile_target@" ]
      [ "${profile}" path ]
      (builtins.readFile ./install_profile.py)}
  '';
  activationCheck = ''
    usernsRestriction=/proc/sys/kernel/apparmor_restrict_unprivileged_userns
    if [[ -r "$usernsRestriction" && $(<"$usernsRestriction") == 1 ]] &&
       ! ${diffutils}/bin/cmp -s ${profile} ${path}; then
      warnEcho ${lib.escapeShellArg "The AppArmor profile for this ${application} build needs to be installed. Run:"}
      warnEcho "  sudo ${installer}"
    fi
  '';
}
