{ pkgs, ... }:
{
  services.hardware.openrgb = {
    enable = true;
    motherboard = "amd";
    # Loaded from /var/lib/OpenRGB/profiles/default.json
    startupProfile = "default";
  };

  boot.kernelParams = [ "acpi_enforce_resources=lax" ];
}