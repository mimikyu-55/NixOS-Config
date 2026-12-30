{ lib, pkgs, ... }:
{
  imports = [
    ./hardware-configuration.nix
    ./amd
    ./audio
    ./bootloader
    ./cooling
    ./monitors/nixos.nix
    ./rgb
    ./ssh

    ../../modules/nixos/common
    ../../modules/nixos/audio
    ../../modules/nixos/bluetooth
    ../../modules/nixos/bootloader
    ../../modules/nixos/desktop
    ../../modules/nixos/gaming
    ../../modules/nixos/locale
    ../../modules/nixos/media
    ../../modules/nixos/nix
    ../../modules/nixos/plasma
    ../../modules/nixos/users
  ];

  networking.hostName = "nyx";

  # noctalia greeter config
  services.displayManager.noctalia-greeter.settings = lib.importTOML ./noctalia/greeter.toml;

  # Pinned rather than _latest so kernel bumps are deliberate. LTS (linuxPackages)
  # froze on reboot in Oct 2026, though that may have been the NVMe APST issue below.
  boot.kernelPackages = pkgs.linuxPackages_7_3;
  # Disable NVMe APST; DRAM-less Crucial P3 drives can freeze with it
  boot.kernelParams = [ "nvme_core.default_ps_max_latency_us=0" ];

  # cats.
  services.logind.settings.Login = {
    HandlePowerKey = "ignore";
    HandlePowerKeyLongPress = "ignore";
  };

  services.accounts-daemon.enable = true;

  system.stateVersion = "26.05"; # Did you read the comment?
}
