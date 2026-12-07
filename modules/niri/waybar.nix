{
  pkgs,
  device-conf,
  lib,
  ...
}:
let
  inherit (device-conf) username;
in
{

  home-manager.users.${username} = {
    programs.waybar = {
      enable = true;
      # 0.16.0+ for pulseaudio/slider `target: source`; earlier versions
      # display the mic level but set the speaker volume when dragged.
      package = pkgs.master.waybar;
      systemd.enable = true;
    };

    systemd.user.services.waybar.Unit = {
      Wants = [
        "wayland-ready.service"
      ];
      After = [
        "wayland-ready.service"
        "niri.service"
      ];
      ConditionEnvironment = lib.mkForce [ ];
    };

    wrrn.dotfiles.waybar.enable = true;
  };
}
