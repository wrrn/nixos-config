{
  device-conf,
  lib,
  pkgs,
  ...
}:
{
  # Boot straight into niri as the main user, without a login screen.
  #
  # The LUKS passphrase (typed remotely via disk-unlock.nix) is the gate;
  # once root is unlocked there's no second login. This also means Sunshine
  # has a live session to stream after a reboot.
  #
  # Uses greetd instead of ly (modules/sddm) on this host: greetd's
  # `initial_session` runs once at boot, and logging out falls back to the
  # normal greeter, so you're never stuck in an autologin loop.

  services.displayManager.ly.enable = lib.mkForce false;

  services.greetd = {
    enable = true;
    settings = {
      initial_session = {
        command = "niri-session";
        user = device-conf.username;
      };
      default_session = {
        command = "${pkgs.tuigreet}/bin/tuigreet --time --remember --cmd niri-session";
        user = "greeter";
      };
    };
  };

  # Start locked: run swaylock as soon as the niri session is up. Uses the
  # same swaylock-effects build and config as modules/niri/idle.nix.
  # Unlock with your user password (at the console or over Sunshine).
  home-manager.users.${device-conf.username} =
    { config, ... }:
    {
      systemd.user.services.lock-on-start = {
        Unit = {
          Description = "Lock the screen when the session starts";
          After = [ "graphical-session.target" ];
          PartOf = [ "graphical-session.target" ];
        };
        Service = {
          Type = "simple";
          ExecStart = "${config.programs.swaylock.package}/bin/swaylock";
        };
        Install.WantedBy = [ "graphical-session.target" ];
      };
    };
}
