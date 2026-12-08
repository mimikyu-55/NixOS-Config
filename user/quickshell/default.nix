{ pkgs, ... }:
{
  home.packages = [
    pkgs.quickshell
    # The bar's font and icons (see fontFamily in Bar.qml)
    pkgs.nerd-fonts.jetbrains-mono
  ];
  fonts.fontconfig.enable = true;

  xdg.configFile = {
    "quickshell/shell.qml".source = ./shell.qml;
    "quickshell/Bar.qml".source = ./Bar.qml;
    "quickshell/Launcher.qml".source = ./Launcher.qml;
    "quickshell/Notifications.qml".source = ./Notifications.qml;
  };
}
