#! /usr/bin/env sh
set -e

sudo apt update
sudo apt install curl git ca-certificates

curl --proto '=https' --tlsv1.2 -L https://nixos.org/nix/install | sh -s -- --daemon

#mkdir -p ~/.config/nix
#echo 'experimental-features = nix-command flakes' > ~/.config/nix/nix.conf
export NIX_CONFIG='extra-experimental-features = nix-command flakes'
