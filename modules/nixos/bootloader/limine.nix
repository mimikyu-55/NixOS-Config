{ pkgs, ... }:
{
  boot.loader.limine = {
    enable = true;
    maxGenerations = 20; # keep the ESP from filling up
    # Signs the limine binary with the sbctl keys
    # in /var/lib/sbctl (enrolled in firmware).
    secureBoot.enable = true;
    efiInstallAsRemovable = true;
  };

  environment.systemPackages = [ pkgs.sbctl ];
}
