{
  boot.initrd.eyd = {
    enable = true;
    keep = [
      "/etc/initrd/clevis"
      "/etc/ssh/ssh_host_ed25519_key"
      "/etc/ssh/ssh_host_ed25519_key.pub"
      "/etc/ssh/ssh_host_rsa_key"
      "/etc/ssh/ssh_host_rsa_key.pub"
      "/home"
      "/root"
      "/var/log"
    ];
    retain = 3;
  };
}
