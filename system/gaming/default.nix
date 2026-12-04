{ ... }:
{
  programs.steam.enable = true;

  # DualSense controller support
  boot.kernelModules = [ "hid-playstation" ];
}
