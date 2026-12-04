{ ... }:
{
  programs.steam.enable = true;
  programs.gamemode.enable = true;

  # DualSense controller support
  boot.kernelModules = [ "hid-playstation" ];
}
