{ pkgs, ... }:
{
  # Also enables the default display manager (LightDM), so this is the login screen
  services.xserver.enable = true;

  programs.hyprland = {
    enable = true;
    withUWSM = true;
    xwayland.enable = true;
  };

  security.polkit.enable = true;

  # Launched from the Hyprland config (user/hyprland)
  environment.systemPackages = with pkgs; [
    rofi
    hyprpaper
    pcmanfm
  ];
}
