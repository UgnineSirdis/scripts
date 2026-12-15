#! /usr/bin/env bash
set -euo pipefail

export NIX_CONFIG='extra-experimental-features = nix-command flakes'

export HM_USERNAME="$(id -un)"
export HM_HOME="$HOME"
export NIX_CONFIGURATION="portable"
export NIX_FILES="$HOME/scripts/nix"

# Keep result files in nix directory
cd "$NIX_FILES"

# Switch package versions
home-manager switch --impure --flake "$NIX_FILES#$NIX_CONFIGURATION"
