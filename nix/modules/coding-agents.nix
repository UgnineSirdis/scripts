let
  instructions = ../coding-agent-instructions.md;
in
{
  programs = {
    claude-code = {
      enable = true;
      context = instructions;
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
