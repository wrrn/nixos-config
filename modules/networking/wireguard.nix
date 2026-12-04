{ pkgs, ... }: {
  environment.systemPackages = [ pkgs.unstable.wireguard-tools ];
}
