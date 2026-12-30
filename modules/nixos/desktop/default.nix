{ ... }:
{
  services.displayManager.noctalia-greeter = {
    enable = true;
    passwordlessSyncUsers = [ "mimikyu" ];
  };

  programs.hyprland = {
    enable = true;
    withUWSM = true;
    xwayland.enable = true;
  };

  security.polkit.enable = true;

  services.gnome.gnome-keyring.enable = true;

  services.gvfs.enable = true; # for luciole fm
}
