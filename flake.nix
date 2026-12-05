{
  inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";

  inputs.disko.url = "github:nix-community/disko/master";
  inputs.disko.inputs.nixpkgs.follows = "nixpkgs";

  outputs = inputs: {
    nixosConfigurations = {
      nixos-simple = inputs.nixpkgs.lib.nixosSystem {
        system = "x86_64-linux";
        modules = [
          inputs.disko.nixosModules.disko
          ./configuration.nix
          ./disko-config-simple.nix
        ];
      };
      nixos-zfs-encrypted = inputs.nixpkgs.lib.nixosSystem {
        system = "x86_64-linux";
        modules = [
          inputs.disko.nixosModules.disko
          ./configuration.nix
          ./disko-config-zfs-encrypted.nix
        ];
      };
      installer-nixos-simple = inputs.nixpkgs.lib.nixosSystem {
        system = "x86_64-linux";
        specialArgs = {
          targetSystem = inputs.self.nixosConfigurations.nixos-simple;
        };
        modules = [
          ./installer.nix
        ];
      };
      installer-nixos-zfs-encrypted = inputs.nixpkgs.lib.nixosSystem {
        system = "x86_64-linux";
        specialArgs = {
          targetSystem = inputs.self.nixosConfigurations.nixos-zfs-encrypted;
        };
        modules = [
          ./installer.nix
        ];
      };
    };
    packages.x86_64-linux = {
      installer-nixos-simple = inputs.nixpkgs.legacyPackages.x86_64-linux.callPackage ./qemu-iso-test.nix {
        isoImage = inputs.self.nixosConfigurations.installer-nixos-simple.config.system.build.isoImage;
      };
      installer-nixos-zfs-encrypted = inputs.nixpkgs.legacyPackages.x86_64-linux.callPackage ./qemu-iso-test.nix {
        isoImage = inputs.self.nixosConfigurations.installer-nixos-zfs-encrypted.config.system.build.isoImage;
      };
    };
  };
}
