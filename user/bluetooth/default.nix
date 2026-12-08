{ ... }:
{
  # Its tray icon is hidden in the bar anyway; open blueman-manager to pair devices
  xdg.configFile."autostart/blueman.desktop".text = ''
    [Desktop Entry]
    Type=Application
    Name=Blueman Applet
    Hidden=true
  '';
}
