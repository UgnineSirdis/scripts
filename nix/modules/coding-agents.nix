{ config, lib, ... }:

let
  instructions = ../coding-agent-instructions.md;
  inherit (config.home) homeDirectory;
  skills = config.codingAgents.localSkills;

  skillDirectories = {
    claude-code = "${config.programs.claude-code.configDir}/skills";
    codex = "${homeDirectory}/.agents/skills";
    opencode = "${config.xdg.configHome}/opencode/skills";
  };

  skillLinks = lib.listToAttrs (lib.concatLists (lib.mapAttrsToList (agent: directory:
    lib.optionals config.programs.${agent}.enable (lib.mapAttrsToList (name: path:
      lib.nameValuePair "${directory}/${name}" (
        if lib.hasPrefix "/" path then path else "${homeDirectory}/${lib.removePrefix "~/" path}"
      )
    ) skills)
  ) skillDirectories));
in
{
  options.codingAgents.localSkills = lib.mkOption {
    type = lib.types.attrsOf lib.types.nonEmptyStr;
    default = { };
    description = "Local skill directories shared by all enabled coding agents, keyed by skill name. Use quoted absolute or home-relative paths.";
  };

  config = {
    programs = {
      claude-code = {
        enable = true;
        context = instructions;
        mutableSettings = true;
        settings.theme = "dark";
      };

      codex = {
        enable = true;
        context = instructions;
      };

      opencode = {
        enable = true;
        context = instructions;
      };
    };

    assertions = lib.mapAttrsToList (name: path: {
      assertion = builtins.match "[a-zA-Z0-9][a-zA-Z0-9_-]*" name != null
        && !builtins.hasContext path && !lib.hasPrefix "${builtins.storeDir}/" path;
      message = "codingAgents.localSkills.${name} needs a skill directory name and a quoted path outside the Nix store.";
    }) skills;

    home.file = lib.mapAttrs (_: source: {
      source = config.lib.file.mkOutOfStoreSymlink source;
      # The activation check below allows adoption of matching links.
      force = true;
    }) skillLinks;

    home.activation.checkLocalSkillLinks = lib.mkIf (skillLinks != { }) (
      lib.hm.dag.entryBefore [ "writeBoundary" ] (
        ''
          checkLocalSkillLink() {
            local target="$1" source="$2" existing
            local destination="$HOME/$target"
            if [[ -L "$destination" ]]; then
              existing=$(readlink -- "$destination")
              if [[ "$existing" == ${lib.escapeShellArg builtins.storeDir}/*-home-manager-files/"$target" ||
                    "''${existing%/}" == "''${source%/}" || "$destination" -ef "$source" ]]; then
                return 0
              fi
            elif [[ ! -e "$destination" ]]; then
              return 0
            fi
            errorEcho "Existing skill path '$destination' conflicts with '$source'."
            exit 1
          }
        '' + lib.concatStringsSep "\n" (lib.mapAttrsToList (destination: source:
          "checkLocalSkillLink ${lib.escapeShellArgs [ config.home.file.${destination}.target source ]}"
        ) skillLinks)
      )
    );
  };
}
