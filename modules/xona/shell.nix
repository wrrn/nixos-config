{ pkgs, ... }: {
  systemd.tmpfiles.rules = [
    "L+ /bin/bash - - - - ${pkgs.bashInteractive}/bin/bash"
    "L+ /usr/bin/true - - - - ${pkgs.coreutils}/bin/true"
  ];
}
