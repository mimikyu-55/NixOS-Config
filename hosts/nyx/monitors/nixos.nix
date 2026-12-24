{ ... }:
{
  # Same modes as monitors.lua, so logging in doesn't make the monitors resync
  boot.kernelParams = [
    "video=DP-1:1920x1080@180"
    "video=DP-2:1920x1080@180"
  ];
}
