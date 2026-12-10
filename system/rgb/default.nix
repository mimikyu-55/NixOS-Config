{ pkgs, ... }:
{
  services.hardware.openrgb = {
    enable = true;
    motherboard = "amd";
  };

  boot.kernelParams = [ "acpi_enforce_resources=lax" ];
}