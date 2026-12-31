{ pkgs, pkgs-unstable, ... }:
{
  programs.steam = {
    enable = true;
    package = pkgs-unstable.steamWithMillennium.override {
      extraArgs = "-cef-disable-gpu-compositing";
    };
    protontricks.enable = true;
    protontricks.package = pkgs-unstable.protontricks;
    extraCompatPackages = [ pkgs.proton-ge-bin ];
  };

  programs.gamemode.enable = true;

  programs.gpu-screen-recorder.ui.enable = true;

  services.udev.extraRules = ''
    ACTION!="remove", KERNEL=="event*", ATTRS{name}=="*DualSense*Touchpad", ENV{LIBINPUT_IGNORE_DEVICE}="1"
  ''; 
}
