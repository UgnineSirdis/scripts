#! /usr/bin/env bash
set -euo pipefail

source "$(dirname -- "${BASH_SOURCE[0]}")/environment.sh"

# Update package versions
"$NIX_FILES/update_external_packages.sh"
nix flake update

# Test that all builds
#home-manager build --impure --flake "$NIX_FILES#$NIX_CONFIGURATION"

# Switch package versions
home-manager switch --impure --flake "$NIX_FILES#$NIX_CONFIGURATION"
