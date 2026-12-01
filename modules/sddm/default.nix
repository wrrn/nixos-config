{pkgs, ...}: {
  services.displayManager.ly = {
    package = pkgs.unstable.ly;
    enable = true;
  };
}
