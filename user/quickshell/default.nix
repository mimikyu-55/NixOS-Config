{ pkgs, ... }:
{
  home.packages = [
    pkgs.quickshell
    # The bar's font and icons (see fontFamily in shell.qml)
    pkgs.nerd-fonts.jetbrains-mono
  ];
  fonts.fontconfig.enable = true;

  xdg.configFile."quickshell/shell.qml".source = ./shell.qml;
}
