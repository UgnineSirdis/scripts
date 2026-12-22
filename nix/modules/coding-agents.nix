let
  instructions = ../coding-agent-instructions.md;
in
{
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
}
