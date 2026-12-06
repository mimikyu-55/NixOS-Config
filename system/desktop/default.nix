{ pkgs, ... }:
{
  services.displayManager.ly = {
    enable = true;
    x11Support = false;
    settings = {
      animation = "matrix";
      bigclock = "en";
    };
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

  # Secret Service keyring so apps (Unity Hub, Discord, VSCodium) can keep
  # logins across reboots, unlocked with the login password through ly's PAM.
  services.gnome.gnome-keyring.enable = true;
  security.pam.services.ly.enableGnomeKeyring = true;

  # Launched from the Hyprland config (user/hyprland)
  environment.systemPackages = with pkgs; [
    rofi
    hyprpaper
    pcmanfm
  ];
}
