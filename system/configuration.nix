{ pkgs, ... }:
{
  imports = [
    ./hardware-configuration.nix
    ./audio
    ./bluetooth
    ./bootloader
    ./desktop
    ./gaming
    ./locale
    ./nix
    ./nvidia
    ./vpn
  ];

  # "grub" or "limine" (see ./bootloader)
  bootloader.type = "limine";

  networking.hostName = "nixos";
  networking.networkmanager.enable = true;

  boot.kernelPackages = pkgs.linuxPackages_latest;
  # Disable NVMe APST; DRAM-less Crucial P3 drives can freeze with it
  boot.kernelParams = [ "nvme_core.default_ps_max_latency_us=0" ];
  boot.supportedFilesystems = [ "ntfs" ];

  zramSwap.enable = true;

  programs.zsh.enable = true;

  users.users.ollie = {
    isNormalUser = true;
    extraGroups = [
      "wheel"
      "networkmanager"
      "docker"
    ];
    shell = pkgs.zsh;
  };

  virtualisation.docker.enable = true;

  systemd.tmpfiles.rules = [
    "d /srv/media 0755 ollie users -"
    "d /var/lib/jellyfin-container 0750 ollie users -"
  ];

  virtualisation.oci-containers = {
    backend = "docker";
    containers.jellyfin = {
      image = "jellyfin/jellyfin:12.4.20261026-211555";
      user = "1000:100";
      volumes = [
        "/var/lib/jellyfin-container/config:/config"
        "/var/lib/jellyfin-container/cache:/cache"
        "/srv/media:/media:ro"
      ];
      environment.TZ = "Europe/London";
      extraOptions = [ "--network=host" ];
    };
  };

  environment.systemPackages = with pkgs; [
    btop
    fastfetch
    pulseaudio # for pactl
    unzip
  ];

  system.stateVersion = "26.05"; # Did you read the comment?
}
