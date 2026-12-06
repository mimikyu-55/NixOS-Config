{ pkgs, ... }:
{
  imports = [
    ./hardware-configuration.nix
    ./audio
    ./bluetooth
    ./bootloader
    ./desktop
    ./gaming
    ./jellyfin
    ./locale
    ./nix
    ./nvidia
    ./vpn
  ];

  # "grub" or "limine" (see ./bootloader)
  bootloader.type = "limine";

  # Second boot entry with openSUSE's signed kernel for Easy Anti-Cheat (see ./gaming/fortnite)
  fortnite.enable = true;

  networking.hostName = "nixos";
  networking.networkmanager.enable = true;

  # Pinned rather than _latest so a flake update can't jump to a kernel the NVIDIA
  # driver doesn't build for yet; bump deliberately. LTS (linuxPackages) froze on
  # reboot in Oct 2026, though that may have been the NVMe APST issue below.
  boot.kernelPackages = pkgs.linuxPackages_7_3;
  # Disable NVMe APST; DRAM-less Crucial P3 drives can freeze with it
  boot.kernelParams = [ "nvme_core.default_ps_max_latency_us=0" ];
  boot.supportedFilesystems = [ "ntfs" ];

  zramSwap.enable = true;

  # cats.
  services.logind.settings.Login = {
    HandlePowerKey = "ignore";
    HandlePowerKeyLongPress = "ignore";
  };

  programs.zsh.enable = true;

  users.users.ollie = {
    isNormalUser = true;
    extraGroups = [
      "wheel"
      "networkmanager"
    ];
    shell = pkgs.zsh;
  };

  environment.systemPackages = with pkgs; [
    btop
    fastfetch
    pulseaudio # for pactl
    unzip
  ];

  system.stateVersion = "26.05"; # Did you read the comment?
}
