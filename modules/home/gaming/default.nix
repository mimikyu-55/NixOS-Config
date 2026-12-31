{ pkgs, ... }:
{
  home.packages = with pkgs; [
    (bottles.override { removeWarningPopup = true; })
    heroic
    losslesscut-bin
    prismlauncher
    wineWow64Packages.stable
    winetricks
  ];
}
