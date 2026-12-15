#! /usr/bin/env bash
set -euo pipefail

# Set config through env, because there is no config yet
export NIX_CONFIG='extra-experimental-features = nix-command flakes'

export HM_USERNAME="$(id -un)"
export HM_HOME="$HOME"
export NIX_CONFIGURATION="portable"
export NIX_FILES="$HOME/scripts/nix"

# Keep result files in nix directory
cd "$NIX_FILES"

# Test that all builds
#nix run github:nix-community/home-manager/release-26.11 -- build --impure --flake "$NIX_FILES#$NIX_CONFIGURATION"

# Switch package versions, including home-manager
nix run github:nix-community/home-manager/release-26.11 -- switch --impure --flake "$NIX_FILES#$NIX_CONFIGURATION"