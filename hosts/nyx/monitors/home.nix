{ ... }:
{
  # Read by the shared Hyprland config as require("config.monitors")
  xdg.configFile."hypr/config/monitors.lua".source = ./monitors.lua;
  xdg.configFile."hypr/hyprpaper.conf".source = ./hyprpaper.conf;
}
