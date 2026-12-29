{ ... }:
{
  # Signs the limine binary with the sbctl keys
  # in /var/lib/sbctl (enrolled in firmware).
  boot.loader.limine.secureBoot.enable = true;

  # Limine does not detect other systems, so Windows is added by hand.
  # Windows has its own ESP on the 1TB disk, labelled SYSTEM.
  boot.loader.limine.extraEntries = ''
    /Windows
        protocol: efi_chainload
        path: fslabel(SYSTEM):/EFI/Microsoft/Boot/bootmgfw.efi
  '';

  # To read the Windows disk
  boot.supportedFilesystems = [ "ntfs" ];
}
