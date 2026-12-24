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
    };
  };
}