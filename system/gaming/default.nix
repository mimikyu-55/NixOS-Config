{ pkgs, pkgs-unstable, ... }:
{
  programs.steam = {
    enable = true;
    package = pkgs-unstable.steamWithMillennium.override {
      extraArgs = "-cef-force-glx";
    };
    protontricks.enable = true;
    protontricks.package = pkgs-unstable.protontricks;
    extraCompatPackages = [ pkgs.proton-ge-bin ];
  };

  programs.gamemode.enable = true;

  # DualSense controller support
  boot.kernelModules = [ "hid-playstation" ];
}
