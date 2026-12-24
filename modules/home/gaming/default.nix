{ pkgs, ... }:
{
  home.packages = with pkgs; [
    (bottles.override { removeWarningPopup = true; })
    heroic
    prismlauncher
    wineWow64Packages.stable
    winetricks
  ];
}
