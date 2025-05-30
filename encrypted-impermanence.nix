{ config, lib, ... }:
let
  zpoolName = "rpool";
in
{
  disko.devices = {
    disk = {
      main = {
        device = "/dev/$DISKO_DEVICE_MAIN";
        type = "disk";
        content = {
          type = "gpt";
          partitions = {
            esp = {
              type = "EF00";
              size = "1G";
              content = {
                type = "filesystem";
                format = "vfat";
                mountpoint = "/boot";
                mountOptions = [ "defaults" ];
              };
            };
            root = {
              size = "100%";
              content = {
                type = "zfs";
                pool = zpoolName;
              };
            };
          };
        };
      };
    };
    zpool = {
      "${zpoolName}" = {
        type = "zpool";
        options = {
          ashift = "12";
        };
        rootFsOptions = {
          mountpoint = "none";
          acltype = "posixacl";
          xattr = "sa";
          atime = "off";
          compression = "off";
          encryption = "on";
          keyformat = "passphrase";
        };
        datasets = {
          "safe" = {
            type = "zfs_fs";
            options.mountpoint = "none";
          };
          "safe/root" = {
            type = "zfs_fs";
            options.mountpoint = "legacy";
            mountpoint = "/";
          };
          "local" = {
            type = "zfs_fs";
            options.mountpoint = "none";
            options.compression = "lz4";
          };
          "local/reserved" = {
            type = "zfs_fs";
            options.mountpoint = "none";
            options.refreservation = "2G";
          };
          "local/nix" = {
            type = "zfs_fs";
            options.mountpoint = "legacy";
            mountpoint = "/nix";
          };
          "local/tmp" = {
            type = "zfs_fs";
            options.mountpoint = "legacy";
            options.sync = "disabled";
            mountpoint = "/tmp";
          };
        };
      };
    };
  };

  boot.initrd.clevis.enable = true;
  boot.initrd.clevis.devices."${zpoolName}".secretFile = "/etc/initrd/clevis/${zpoolName}.jwe";

  boot.tmp.cleanOnBoot = true;

  boot.initrd.systemd.enable = true;
  boot.initrd.eyd.enable = true;
  boot.initrd.eyd.keep = [
    "/etc/initrd/clevis"
    "/etc/ssh/ssh_host_ed25519_key"
    "/etc/ssh/ssh_host_ed25519_key.pub"
    "/etc/ssh/ssh_host_rsa_key"
    "/etc/ssh/ssh_host_rsa_key.pub"
    "/home"
    "/root"
    "/var/log"
  ];
  boot.initrd.eyd.retain = 3;
}
