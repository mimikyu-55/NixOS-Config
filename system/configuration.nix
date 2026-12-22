{ pkgs, ... }:
{
  imports = [
    ./hardware-configuration.nix
    ./amd
    ./audio
    ./bluetooth
    ./bootloader
    ./cooling
    ./desktop
    ./docker
    ./gaming
    ./gluetun
    ./jellyfin
    ./jellyfin/seerr
    ./jellyfin/radarr
    ./jellyfin/sonarr
    ./jellyfin/prowlarr
    ./jellyfin/flaresolverr
    ./jellyfin/bazarr
    ./library
    ./locale
    ./nix
    ./qbittorrent
    ./rgb
  ];

  networking.hostName = "nyx";
  networking.networkmanager.enable = true;

  # Pinned rather than _latest so kernel bumps are deliberate. LTS (linuxPackages)
  # froze on reboot in Oct 2026, though that may have been the NVMe APST issue below.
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

  documentation.nixos.enable = false;

  environment.systemPackages = with pkgs; [
    btop
    fastfetch
    pulseaudio # for pactl
    unzip
  ];

  system.stateVersion = "26.05"; # Did you read the comment?
}
