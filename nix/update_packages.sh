#! /usr/bin/env sh
set -euo pipefail

export NIX_CONFIG='extra-experimental-features = nix-command flakes'

export HM_USERNAME="$(id -un)"
export HM_HOME="$HOME"
export NIX_CONFIGURATION="portable"
export NIX_FILES="$HOME/scripts/nix"

cd $NIX_FILES
home-manager build --impure --flake "$NIX_FILES#$NIX_CONFIGURATION"
home-manager switch --impure --flake "$NIX_FILES#$NIX_CONFIGURATION"
