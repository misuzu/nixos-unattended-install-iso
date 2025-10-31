{
  inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";

  inputs.disko.url = "github:nix-community/disko/master";
  inputs.disko.inputs.nixpkgs.follows = "nixpkgs";

  inputs.eyd.url = "github:misuzu/eyd";

  outputs = inputs: {
    nixosConfigurations = {
      nixos = inputs.nixpkgs.lib.nixosSystem {
        system = "x86_64-linux";
        modules = [
          inputs.disko.nixosModules.disko
          inputs.eyd.nixosModules.default
          ./configuration.nix
          ./eyd.nix

          # ./disko-config-simple.nix
          ./disko-config-zfs-encrypted.nix
        ];
      };
      installer = inputs.nixpkgs.lib.nixosSystem {
        system = "x86_64-linux";
        specialArgs = {
          targetSystem = inputs.self.nixosConfigurations.nixos;
        };
        modules = [
          ./installer.nix
        ];
      };
    };
    packages.x86_64-linux.default =
      let
        pkgs = inputs.nixpkgs.legacyPackages.x86_64-linux;
        OVMF = (pkgs.OVMF.override { secureBoot = true; }).fd;
      in
      pkgs.writeShellApplication {
        name = "installer-test";
        runtimeInputs = with pkgs; [
          qemu-utils
          qemu_kvm
          swtpm
        ];
        text = ''
          tempdir=$(mktemp -d)
          mkdir "$tempdir/swtpm"
          swtpm socket --tpmstate dir="$tempdir/swtpm" --ctrl type=unixio,path="$tempdir/swtpm-sock" --tpm2 &
          trap 'rm -rf "$tempdir"' EXIT

          disk1="$tempdir/disk1.qcow2"
          if [ ! -f "$disk1" ]; then
            qemu-img create -f qcow2 "$disk1" 8G
          fi
          variables="$tempdir/efi-vars.fd"
          if [ ! -f "$variables" ]; then
            cat ${OVMF.variables} > "$variables"
            chmod 0644 "$variables"
          fi
          qemu-kvm \
            -boot c \
            -cpu host \
            -smp cores=2 \
            -M pc \
            -m 2G \
            -device virtio-balloon \
            -device virtio-rng-pci \
            -device nvme,serial=deadbeef,drive=nvm \
            -device usb-ehci \
            -device usb-storage,drive=usbdisk \
            -drive file="$disk1",format=qcow2,if=none,id=nvm,cache=unsafe,werror=report \
            -drive if=pflash,format=raw,unit=0,readonly=on,file=${OVMF.firmware} \
            -drive if=pflash,format=raw,unit=1,readonly=off,file="$variables" \
            -machine q35,smm=on -global driver=cfi.pflash01,property=secure,value=on \
            -drive id=usbdisk,if=none,readonly=on,file="$(echo ${inputs.self.nixosConfigurations.installer.config.system.build.isoImage}/iso/*.iso)" \
            -chardev socket,id=chrtpm,path="$tempdir/swtpm-sock" -tpmdev emulator,id=tpm0,chardev=chrtpm -device tpm-tis,tpmdev=tpm0
        '';
      };
  };
}
