{ pkgs, ... }:
{
  xdg.configFile."hypr/hyprland.lua".source = ./hyprland.lua;
  xdg.configFile."hypr/config".source = ./config;
  xdg.configFile."hypr/vibrance.frag".source = ./vibrance.frag;
  xdg.configFile."hypr/hyprpaper.conf".source = ./hyprpaper.conf;

  home.packages = [
    (pkgs.writeShellApplication {
      name = "screenshot";
      runtimeInputs = with pkgs; [ grim slurp jq hyprpicker wl-clipboard libnotify ];
      text = builtins.readFile ./screenshot.sh;
    })
  ];
}
