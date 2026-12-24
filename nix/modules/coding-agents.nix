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

    # Keep the link paths in the generation for cleanup when switching profiles.
    home.extraBuilderCommands = lib.mkIf (skillLinks != { }) ''
      printf '%s\0' ${lib.escapeShellArgs (lib.concatLists (
        lib.mapAttrsToList (destination: source: [ destination source ]) skillLinks
      ))} > "$out/local-agent-skill-links"
    '';

    home.activation.checkLocalSkillLinks = lib.hm.dag.entryBefore [ "writeBoundary" ] ''
      loadLocalSkillLinks() {
        local manifest="$1" destination source
        local -n links="$2"
        if [[ -f "$manifest" ]]; then
          while IFS= read -r -d "" destination && IFS= read -r -d "" source; do
            links["$destination"]="$source"
          done < "$manifest"
        fi
      }

      declare -A desiredSkillLinks=() previousSkillLinks=()
      legacySkillHomeFiles=
      loadLocalSkillLinks "$newGenPath/local-agent-skill-links" desiredSkillLinks
      if [[ -v oldGenPath ]]; then
        loadLocalSkillLinks "$oldGenPath/local-agent-skill-links" previousSkillLinks
        if [[ -e "$oldGenPath/home-files" ]]; then
          legacySkillHomeFiles=$(readlink -e -- "$oldGenPath/home-files")
        fi
      fi

      checkLocalSkillLink() {
        local destination="$1" source="$2" existing resolvedDestination resolvedSource
        if [[ -L "$destination" ]]; then
          existing=$(readlink -- "$destination")
          if [[ "$existing" == "$source" || "$existing" == "''${previousSkillLinks[$destination]-}" ]]; then
            return 0
          fi
          if [[ -n "$legacySkillHomeFiles" && "$destination" == "$HOME/"* &&
                "$existing" == "$legacySkillHomeFiles/''${destination#"$HOME"/}" ]]; then
            return 0
          fi
          if resolvedDestination=$(readlink -m -- "$destination") &&
             resolvedSource=$(readlink -m -- "$source") &&
             [[ "$resolvedDestination" == "$resolvedSource" ]]; then
            return 0
          fi
        elif [[ ! -e "$destination" ]]; then
          return 0
        fi
        errorEcho "Existing skill path '$destination' conflicts with '$source'."
        exit 1
      }

      for skillDestination in "''${!desiredSkillLinks[@]}"; do
        checkLocalSkillLink "$skillDestination" "''${desiredSkillLinks[$skillDestination]}"
      done
    '';

    home.activation.linkLocalAgentSkills = lib.hm.dag.entryAfter [ "linkGeneration" ] ''
      linkLocalAgentSkills() {
        local destination source
        for destination in "''${!desiredSkillLinks[@]}"; do
          source="''${desiredSkillLinks[$destination]}"
          checkLocalSkillLink "$destination" "$source"
          if [[ -L "$destination" && "$(readlink -- "$destination")" == "$source" ]]; then
            continue
          fi
          run mkdir -p -- "$(dirname -- "$destination")"
          if [[ -L "$destination" ]]; then
            run ln -sfT -- "$source" "$destination"
          else
            run ln -sT -- "$source" "$destination"
          fi
        done

        for destination in "''${!previousSkillLinks[@]}"; do
          if [[ -z "''${desiredSkillLinks[$destination]+configured}" && -L "$destination" &&
                "$(readlink -- "$destination")" == "''${previousSkillLinks[$destination]}" ]]; then
            run rm -- "$destination"
          fi
        done
      }

      linkLocalAgentSkills
    '';
  };
}
