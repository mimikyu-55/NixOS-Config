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

  # Entries from packages that stay installed, overridden so the launcher skips them
  xdg.dataFile = builtins.listToAttrs (
    map
      (id: {
        name = "applications/${id}.desktop";
        value.text = ''
          [Desktop Entry]
          Type=Application
          Name=${id}
          NoDisplay=true
        '';
      })
      [
        "blueman-adapters"
        "btop"
        "pcmanfm-desktop-pref"
        "uuctl"
      ]
  );
}
