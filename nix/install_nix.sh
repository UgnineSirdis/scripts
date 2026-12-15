#! /usr/bin/env bash
set -euo pipefail

sudo apt update
sudo apt install curl git ca-certificates

curl --proto '=https' --tlsv1.2 -L https://nixos.org/nix/install | sh -s -- --daemon
