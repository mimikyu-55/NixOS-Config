{ ... }:
{
  imports = [
    ./hardware-configuration.nix

    ../../modules/nixos/audio
    ../../modules/nixos/bluetooth
    ../../modules/nixos/bootloader
    ../../modules/nixos/common
    ../../modules/nixos/desktop
    ../../modules/nixos/locale
    ../../modules/nixos/nix
  ];

  networking.hostName = "hermes";
  system.stateVersion = "26.11";
}