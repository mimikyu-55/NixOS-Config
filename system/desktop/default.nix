{ pkgs, ... }:
{
  services.displayManager.ly = {
    enable = true;
    x11Support = false;
    settings.clock = "%a %d %b  %H:%M";
  };

  # Same modes as user/hyprland/config/monitors.lua, so logging in doesn't make the monitors resync
  boot.kernelParams = [
    "video=DP-1:1920x1080@180"
    "video=DP-3:1920x1080@180"
  ];

  programs.hyprland = {
    enable = true;
    withUWSM = true;
    xwayland.enable = true;
  };

  security.polkit.enable = true;

  services.gnome.gnome-keyring.enable = true;
  security.pam.services.ly.enableGnomeKeyring = true;

  services.gvfs.enable = true; # for luciole fm

  # Launched from the Hyprland config (user/hyprland)
  environment.systemPackages = with pkgs; [
    hyprpaper
  ];
}
