{ ... }:
{
  # Surface keyboard, battery, fan and tablet mode drivers, loaded in the initrd
  boot.initrd.kernelModules = [
    "pinctrl_tigerlake"
    "intel_lpss"
    "intel_lpss_pci"
    "8250_dw"
    "surface_aggregator"
    "surface_aggregator_registry"
    "surface_aggregator_hub"
    "surface_hid_core"
    "surface_hid"
    "surface_aggregator_tabletsw"
    "surface_platform_profile"
    "surface_battery"
    "surface_charger"
    "surface_temp"
    "surface_fan"
  ];
}
