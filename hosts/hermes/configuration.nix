{ pkgs, ... }:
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

  boot.initrd.kernelModules = [
    "pinctrl_tigerlake"
    "intel_lpss"
    "intel_lpss_pci"
    "8250_dw"
    "surface_aggregator"
    "surface_aggregator_registry"
    "surface_aggregator_hub"
    "surface_hid_core"
    "surface_hid"
    "surface_aggregator_tabletsw"
    "surface_platform_profile"
    "surface_battery"
    "surface_charger"
    "surface_temp"
    "surface_fan"
];

  programs.git.enable = true;
  services.openssh.enable = true;
  nix.settings.trusted-users = [ "root" "mimikyu" ];

  users.users.mimikyu.openssh.authorizedKeys.keys = [ "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIHlNDcM6mj/JKD2m5hjhcMjzSB80rGNlF3X3kGg01TNp mimikyu@nyx" ];
  services.openssh.settings.PasswordAuthentication = false;
  services.openssh.settings.KbdInteractiveAuthentication = false;

  environment.systemPackages = [ pkgs.brightnessctl ];
  services.upower.enable = true;
  services.power-profiles-daemon.enable = true;

  networking.hostName = "hermes";
  system.stateVersion = "26.11";
}
