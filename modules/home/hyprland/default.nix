{ pkgs, ... }:
{
  xdg.configFile."hypr/hyprland.lua".source = ./hyprland.lua;
  # Linked file by file so each host can add config/monitors.lua
  xdg.configFile."hypr/config" = {
    source = ./config;
    recursive = true;
  };

  home.packages = [
    pkgs.playerctl # for the media keys in config/media_keys.lua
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
