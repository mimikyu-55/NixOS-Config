{ pkgs, ... }:
{
  home.packages = [ pkgs.nerd-fonts.jetbrains-mono ];
  fonts.fontconfig.enable = true;

  programs.ghostty = {
    enable = true;
    enableZshIntegration = true;

    themes.cyberdream = {
      background = "#16181a";
      foreground = "#ffffff";
      cursor-color = "#ffffff";
      cursor-text = "#16181a";
      selection-background = "#3c4048";
      selection-foreground = "#ffffff";
      palette = [
        "0=#16181a"
        "1=#ff6e5e"
        "2=#5eff6c"
        "3=#f1ff5e"
        "4=#5ea1ff"
        "5=#bd5eff"
        "6=#5ef1ff"
        "7=#ffffff"
        "8=#3c4048"
        "9=#ff6e5e"
        "10=#5eff6c"
        "11=#f1ff5e"
        "12=#5ea1ff"
        "13=#bd5eff"
        "14=#5ef1ff"
        "15=#ffffff"
      ];
    };

    settings = {
      theme = "cyberdream";
      font-family = "JetBrainsMono Nerd Font";
      font-size = 12;
      background-opacity = 0.9;
      unfocused-split-opacity = 0.4;
      minimum-contrast = 1;
      window-decoration = false;
      window-padding-x = 0;
      window-padding-y = 0;
      resize-overlay-duration = "1s";
      mouse-hide-while-typing = true;
      confirm-close-surface = false;
    };
  };
}
