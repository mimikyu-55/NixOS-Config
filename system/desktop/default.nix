{ pkgs, ... }:
{
  services.displayManager.ly = {
    enable = true;
    x11Support = false;
    settings = {
      animation = "matrix";
      bigclock = "en";
    };
  };

  programs.hyprland = {
    enable = true;
    withUWSM = true;
    xwayland.enable = true;
  };

  security.polkit.enable = true;

  # Secret Service keyring so apps (Unity Hub, Discord, VSCodium) can keep
  # logins across reboots, unlocked with the login password through ly's PAM.
  services.gnome.gnome-keyring.enable = true;
  security.pam.services.ly.enableGnomeKeyring = true;

  # Launched from the Hyprland config (user/hyprland)
  environment.systemPackages = with pkgs; [
    rofi
    hyprpaper
    pcmanfm
  ];
}
