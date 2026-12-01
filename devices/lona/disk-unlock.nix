{ ... }:
{
  # Remote LUKS unlock for lona over SSH, so a reboot doesn't require a trip
  # to the basement.
  #
  # Boot flow: the initrd brings up the USB ethernet adapter via DHCP and
  # starts sshd on port 2222. From bandit:
  #
  #   ssh lona-unlock
  #
  # The login shell is the password agent, so you get the passphrase prompt
  # immediately. Enter it, the session closes, and boot continues.
  #
  # Wi-Fi is deliberately NOT used here; the BE201 is unreliable at boot even
  # in stage 2 (see wifi.nix), and Tailscale isn't up until after unlock.

  boot.initrd = {
    # systemd stage 1: needed for the password-agent shell below, and is the
    # prerequisite for TPM2 / FIDO2 unlock if that's added later.
    systemd.enable = true;

    availableKernelModules = [ "r8152" ]; # TODO: confirm

    network = {
      enable = true;
      ssh = {
        enable = true;
        port = 2222;
        # Generate once on lona (separate from the main host key — this one
        # is stored unencrypted on the ESP):
        #   sudo mkdir -p /etc/secrets/initrd
        #   sudo ssh-keygen -t ed25519 -N "" -f /etc/secrets/initrd/ssh_host_ed25519_key
        hostKeys = [ "/etc/secrets/initrd/ssh_host_ed25519_key" ];
        authorizedKeys = [
          "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIIPaSF9MPq9AyQtgnB+ReBPIfik9sMlufdMrHlNvJ464 warrenharper@bandit"
        ];
      };
    };

    # DHCP on any wired interface in stage 1.
    systemd.network = {
      enable = true;
      networks."10-wired" = {
        matchConfig.Type = "ether";
        networkConfig.DHCP = "yes";
      };
    };

    # Drop straight into the passphrase prompt on login.
    systemd.users.root.shell = "/bin/systemd-tty-ask-password-agent";
  };

  # Both root and swap are LUKS. systemd-cryptsetup caches the passphrase in
  # the kernel keyring and retries it on the next volume, so if both share a
  # passphrase you only type it once.
}
