#! /usr/bin/env bash
set -e

cd ~/nix-darwin
sudo darwin-rebuild switch --flake .#NB-C02GX4JPQ6LT
