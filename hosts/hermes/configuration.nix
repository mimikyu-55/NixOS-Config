{ ... }:
{
  imports = [
    ./hardware-configuration.nix
    ./users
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
  ];

  networking.hostName = "hermes";

  programs.git.enable = true;
  nix.settings.trusted-users = [ "root" "mimikyu" ];

  system.stateVersion = "26.11";
}
