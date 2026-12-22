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

  # DualSense controller support
  boot.kernelModules = [ "hid-playstation" ];

  # Stop libinput treating the DualSense touchpad as a mouse (Steam reads it via hidraw)
  services.udev.extraRules = ''
    ACTION=="add|change", KERNEL=="event[0-9]*", ATTRS{name}=="*Wireless Controller Touchpad", ENV{LIBINPUT_IGNORE_DEVICE}="1"
  '';
}
