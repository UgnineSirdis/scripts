#! /usr/bin/env bash
set -euo pipefail

source "$(dirname -- "${BASH_SOURCE[0]}")/environment.sh"

# Switch package versions
home-manager switch --impure --flake "$NIX_FILES#$NIX_CONFIGURATION"
