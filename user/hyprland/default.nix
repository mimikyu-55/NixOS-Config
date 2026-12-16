{ pkgs, ... }:
{
  xdg.configFile."hypr/hyprland.lua".source = ./hyprland.lua;
  xdg.configFile."hypr/config".source = ./config;
  xdg.configFile."hypr/hyprpaper.conf".source = ./hyprpaper.conf;

  home.packages = [
    (pkgs.writeShellApplication {
      name = "screenshot";
      runtimeInputs = with pkgs; [ grim slurp jq hyprpicker wl-clipboard libnotify ];
      text = builtins.readFile ./screenshot.sh;
    })
  ];

  home.pointerCursor = {
    enable = true;
    package = pkgs.simp1e-cursors;
    name = "Simp1e-Dark";
    size = 18;
    gtk.enable = true;
    x11.enable = true;
    hyprcursor.enable = true;
  };
}
