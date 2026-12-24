{ pkgs, ... }:
{
  services.displayManager.ly = {
    enable = true;
    x11Support = false;
    settings.clock = "%a %d %b  %H:%M";
  };

  programs.hyprland = {
    enable = true;
    withUWSM = true;
    xwayland.enable = true;
  };

  security.polkit.enable = true;

  services.gnome.gnome-keyring.enable = true;
  security.pam.services.ly.enableGnomeKeyring = true;

  services.gvfs.enable = true; # for luciole fm

  # Launched from the Hyprland config (modules/home/hyprland)
  environment.systemPackages = with pkgs; [
    hyprpaper
  ];
}
