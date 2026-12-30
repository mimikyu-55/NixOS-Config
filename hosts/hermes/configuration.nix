{ ... }:
{
  imports = [
    ./hardware-configuration.nix
    ./bootloader
    ./power
    ./ssh
    ./surface

    ../../modules/nixos/common
    ../../modules/nixos/audio
    ../../modules/nixos/bluetooth
    ../../modules/nixos/bootloader
    ../../modules/nixos/desktop
    ../../modules/nixos/locale
    ../../modules/nixos/nix
    ../../modules/nixos/plasma
    ../../modules/nixos/users
  ];

  networking.hostName = "hermes";

  programs.git.enable = true;
  nix.settings.trusted-users = [ "root" "mimikyu" ];

  system.stateVersion = "26.11";
}
