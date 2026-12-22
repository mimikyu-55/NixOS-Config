{ pkgs, pkgs-unstable, ... }:
{
  programs.steam = {
    enable = true;
    package = pkgs-unstable.steamWithMillennium;
    protontricks.enable = true;
    extraCompatPackages = [ pkgs.proton-ge-bin ];
  };

  programs.gamemode.enable = true;

  # DualSense controller support
  boot.kernelModules = [ "hid-playstation" ];
}
