# Shared environment for the Home Manager scripts. Source this file.

export HM_USERNAME="${HM_USERNAME:-$(id -un)}"
export HM_HOME="${HM_HOME:-$HOME}"
SCRIPTS_DIR=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd -P) || return
export SCRIPTS_DIR
export NIX_FILES="${NIX_FILES:-$SCRIPTS_DIR/nix}"

# Also works before Home Manager has installed the user's nix.conf.
export NIX_CONFIG="${NIX_CONFIG:-}"$'\nextra-experimental-features = nix-command flakes'

case "${NIX_CONFIGURATION:-}" in
  "")
    printf 'Set NIX_CONFIGURATION to remote, nebius-remote, workstation, or nebius-workstation.\n' >&2
    return 1
    ;;
  remote|nebius-remote|workstation|nebius-workstation) ;;
  *)
    printf 'Unknown NIX_CONFIGURATION: %s\n' "$NIX_CONFIGURATION" >&2
    printf 'Choose remote, nebius-remote, workstation, or nebius-workstation.\n' >&2
    return 1
    ;;
esac

export NIX_CONFIGURATION

# Keep result files in the Nix configuration directory.
cd "$NIX_FILES"

printf 'Applying Nix configuration: %s\n' "$NIX_CONFIGURATION"
