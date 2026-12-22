# Nix environment

## Profiles

| Profile | Purpose |
| --- | --- |
| `remote` | Environment for remote machines accessed over SSH |
| `nebius-remote` | Environment for remote machines with Nebius-specific settings |
| `workstation` | Environment for a local workstation |
| `nebius-workstation` | Environment for a local workstation with Nebius-specific settings |

## Install Nix on Ubuntu

```bash
~/scripts/nix/install_nix.sh
```

Open a new terminal afterward so `nix` is available.

## First activation

```bash
NIX_CONFIGURATION=nebius-remote ~/scripts/nix/first_switch.sh
```

## Apply configuration changes

After editing the configuration or pulling changes from Git:

```bash
NIX_CONFIGURATION=nebius-remote ~/scripts/nix/switch_packages.sh
```

## GPU support on Ubuntu workstations

On Ubuntu, `workstation` and `nebius-workstation` use Home Manager's GPU
integration to make the Nix graphics libraries available at `/run/opengl-driver`.

Apply your workstation profile, then run the `sudo /nix/store/…/bin/non-nixos-gpu-setup`
command printed by Home Manager. This sets up `/run/opengl-driver` immediately
and restores the link at boot. Run the new command whenever Home Manager reports
that the GPU drivers need an update.

Check that Mesa's GBM backend is available:

```bash
readlink -e /run/opengl-driver/lib/gbm/dri_gbm.so
```

## Update package versions

```bash
NIX_CONFIGURATION=nebius-remote ~/scripts/nix/update_packages.sh
```

This updates package versions and applies the selected profile. Commit the updated `flake.lock`.

`update_external_packages.sh` runs the update scripts for packages maintained
outside nixpkgs. Add calls for new package updaters there. Run it without
`NIX_CONFIGURATION` to refresh all external packages independently of Home Manager.
