#! /usr/bin/env bash
set -euo pipefail

script_dir=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd -P)

case "${NIX_CONFIGURATION:-}" in
  ""|nebius-remote|nebius-workstation)
    python3 "$script_dir/packages/npc/update_npc.py"
    python3 "$script_dir/packages/nsh/update_nsh.py"
    ;;
esac

case "${NIX_CONFIGURATION:-}" in
  ""|workstation|nebius-workstation)
    python3 "$script_dir/packages/claude-desktop/update_claude_desktop.py"
    ;;
esac
