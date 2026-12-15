# Nix environment

The scripts expect this repository at `~/scripts` and can be called from any directory.

## Install Nix on Ubuntu

```bash
~/scripts/nix/install_nix.sh
```

Open a new terminal afterward so `nix` is available.

## Apply configuration changes

Requires Home Manager to be installed. After editing the configuration or pulling changes from Git:

```bash
~/scripts/nix/switch_packages.sh
```

This builds and applies the configuration using the current `flake.lock`.

## Update package versions

```bash
~/scripts/nix/update_packages.sh
```

This updates `flake.lock`, builds the new environment, and applies it. Commit the updated lock file.

## Debugging

The commented build commands in the scripts are kept for debugging. To check a build without applying it, run only the build command.
