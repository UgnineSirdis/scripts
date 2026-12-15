#! /usr/bin/env bash
set -euo pipefail

export NIX_CONFIG='extra-experimental-features = nix-command flakes'

export HM_USERNAME="$(id -un)"
export HM_HOME="$HOME"
export NIX_CONFIGURATION="portable"
export NIX_FILES="$HOME/scripts/nix"

# Keep result files in nix directory
cd "$NIX_FILES"

# Update package versions
nix flake update

# Test that all builds
#home-manager build --impure --flake "$NIX_FILES#$NIX_CONFIGURATION"

# Switch package versions
home-manager switch --impure --flake "$NIX_FILES#$NIX_CONFIGURATION"
