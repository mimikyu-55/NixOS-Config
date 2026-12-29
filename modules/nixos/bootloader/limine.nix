{ pkgs, ... }:
{
  boot.loader.limine = {
    enable = true;
    maxGenerations = 20; # keep the ESP from filling up
    efiInstallAsRemovable = true;
  };

  environment.systemPackages = [ pkgs.sbctl ];
}
