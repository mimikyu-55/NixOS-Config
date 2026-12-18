{ pkgs, ... }:
{
  environment.systemPackages = [ pkgs.liquidctl ];
  services.udev.packages = [ pkgs.liquidctl ];
}