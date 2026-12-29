{ pkgs, ... }:
{
  # brightness keys, see modules/home/hyprland/config/media_keys.lua
  environment.systemPackages = [ pkgs.brightnessctl ];

  services.upower.enable = true;
  services.power-profiles-daemon.enable = true;
}
