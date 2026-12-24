{ inputs, ... }:
{
  imports = [ inputs.noctalia.homeModules.default ];
  programs.noctalia = {
    enable = true;
    settings = {
      wallpaper = {
        directory = "/home/ollie/.dotfiles/wallpapers";
        default.path = "/home/ollie/.dotfiles/wallpapers/forest-moon.png";
      };

      bar = {
        order = [ "default" ];
        default = {
          position = "top";
          thickness = 30;
          start = ["launcher" "wallpaper" "workspaces" "clock"];
          center = [ "media" ];
          end = ["tray" "notifications" "session"];
        };
      };
    };
  };
}