{ config, lib, ... }:
{
  imports = [
    ./grub.nix
    ./limine.nix
  ];

  options.bootloader.type = lib.mkOption {
    type = lib.types.enum [
      "grub"
      "limine"
    ];
    default = "grub";
    description = "Which bootloader configuration to use.";
  };

  config.boot.loader.efi.canTouchEfiVariables = true;
}
