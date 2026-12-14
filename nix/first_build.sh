#! /usr/bin/env sh
set -e

cd ~/scripts/nix

export HM_USERNAME="$(id -un)"
export HM_HOME="$HOME"
export NIX_CONFIGURATION="portable"

nix run github:nix-community/home-manager/release-26.11 -- build --impure --flake .#$NIX_CONFIGURATION
nix run github:nix-community/home-manager/release-26.11 -- switch --impure --flake .#$NIX_CONFIGURATION