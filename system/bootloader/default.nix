{
  imports = [ ./limine.nix ];

  boot.loader.efi.canTouchEfiVariables = true;
}
