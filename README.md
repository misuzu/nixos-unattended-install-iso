## Build the ISO image

```bash
nix build --no-link --print-out-paths -L .#nixosConfigurations.installer-nixos-simple.config.system.build.isoImage
nix build --no-link --print-out-paths -L .#nixosConfigurations.installer-nixos-zfs-encrypted.config.system.build.isoImage
````

## Run QEMU with the ISO image

```bash
nix run -L .#installer-nixos-simple
nix run -L .#installer-nixos-zfs-encrypted
````
