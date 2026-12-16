{ pkgs, pkgs-unstable, ... }:
{
  programs.steam.enable = true;
  programs.steam.package = pkgs-unstable.steamWithMillennium;
  programs.gamemode.enable = true;

  # DualSense controller support
  boot.kernelModules = [ "hid-playstation" ];
}
