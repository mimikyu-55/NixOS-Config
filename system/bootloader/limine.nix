{ pkgs, ... }:
{
  boot.loader.limine = {
    enable = true;
    maxGenerations = 20; # keep the ESP from filling up
    # Signs the limine binary with the sbctl keys
    # in /var/lib/sbctl (enrolled in firmware).
    secureBoot.enable = true;

    # Limine does not detect other systems, so Windows is added by hand.
    # Windows has its own ESP on the 1TB disk, labelled SYSTEM.
    extraEntries = ''
      /Windows
          protocol: efi_chainload
          path: fslabel(SYSTEM):/EFI/Microsoft/Boot/bootmgfw.efi
    '';
  };

  environment.systemPackages = [ pkgs.sbctl ];
}
