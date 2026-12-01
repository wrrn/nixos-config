{
  device-conf,
  pkgs,
  ...
}:
let
  inherit (device-conf) username;
in
{
  programs._1password = {
    enable = true;
    package = pkgs.unstable._1password-cli;
  };

  programs._1password-gui = {
    enable = true;
    package = pkgs.unstable._1password-gui;

    polkitPolicyOwners = [ username ];
  };
}
