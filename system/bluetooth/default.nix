{ ... }:
{
  hardware.bluetooth = {
    enable = true;
    powerOnBoot = true;
    settings.General.Experimental = true;
    settings.Policy.AutoEnable = true;
  };

  services.blueman.enable = true;
}
