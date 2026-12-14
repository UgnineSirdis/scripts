#! /usr/bin/env sh
set -euo pipefail

export NIX_CONFIG='extra-experimental-features = nix-command flakes'

export HM_USERNAME="$(id -un)"
export HM_HOME="$HOME"
export NIX_CONFIGURATION="portable"

home-manager build --impure --flake "~/scripts/nix#$NIX_CONFIGURATION"
home-manager switch --impure --flake "~/scripts/nix#$NIX_CONFIGURATION"
