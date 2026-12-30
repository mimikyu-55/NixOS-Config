{ ... }:
{
  services.desktopManager.plasma6.enable = true;

  # Needs speechd, which the audio module turns off
  services.orca.enable = false;
}
