#! /usr/bin/env bash
set -euo pipefail

source "$(dirname -- "${BASH_SOURCE[0]}")/environment.sh"

# Test that all builds
#nix run github:nix-community/home-manager/release-26.11 -- build --impure --flake "$NIX_FILES#$NIX_CONFIGURATION"

# Switch package versions, including home-manager
nix run github:nix-community/home-manager/release-26.11 -- switch --impure --flake "$NIX_FILES#$NIX_CONFIGURATION"