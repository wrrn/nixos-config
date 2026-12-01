{
  home-manager,
  wrrnhosts,
  flake-utils,
  flaky-falcon,
  nixpkgs,
  ...
}@inputs:
let
  device-conf = (import ./device.nix inputs);
  deviceLib = import ../../lib;
  lib = deviceLib.extendLib nixpkgs.lib device-conf.platform;
in
{

  modules = [
    # Default modules
    ../../modules/nixos
    ../../modules/nix
    ../../modules/home-manager
    ../../modules/dotfiles
    ../../modules/fixed-packages

    # Include the results of the hardware scan.
    ./hardware-configuration.nix
    ./bootloader.nix
    ./external-keyboard.nix
    ./wifi.nix
    ./http.nix
    ./disk-unlock.nix
    ./autologin.nix

    home-manager.nixosModules.home-manager
    wrrnhosts.nixosModules.hosts
    flaky-falcon.nixosModules.default

    ../../modules/1password
    ../../modules/audio
    ../../modules/bluetooth
    ../../modules/build-tools
    ../../modules/clipboard
    ../../modules/containers
    ../../modules/ddc
    ../../modules/emacs
    ../../modules/email
    ../../modules/fonts
    ../../modules/ghostty
    ../../modules/git
    ../../modules/go
    ../../modules/gpg
    ../../modules/llms
    ../../modules/jujutsu
    ../../modules/keyboard
    ../../modules/mouse
    ../../modules/kvm
    ../../modules/locale
    ../../modules/networking
    ../../modules/niri
    ../../modules/nix-ld
    ../../modules/obs
    ../../modules/pi
    ../../modules/power
    ../../modules/printing
    ../../modules/browsers/firefox
    ../../modules/sddm
    ../../modules/shell
    ../../modules/ssh
    ../../modules/sunshine
    ../../modules/sudo
    ../../modules/tailscale
    ../../modules/tui-apps
    ../../modules/usb
    ../../modules/user
    ../../modules/voxtype

    ../../modules/xona
  ];

  specialArgs = {
    inherit inputs device-conf lib;
  };
}
