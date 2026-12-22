{ pkgs, pkgs-unstable, inputs, ... }:
let
  mddog = inputs.mddog.packages.${pkgs.stdenv.hostPlatform.system}.default;
in
{
  imports = [
    ./apploggd
    ./bluetooth
    ./discord
    ./firefox
    ./ghostty
    ./git
    ./hyprland
    ./mangohud
    ./obs
    ./quickshell
    ./shell
    ./spotify-player
    ./vscodium
    ./yazi
  ];

  home.username = "ollie";
  home.homeDirectory = "/home/ollie";

  home.stateVersion = "26.05"; # Don't change

  home.packages = with pkgs; [
    (bottles.override { removeWarningPopup = true; })
    claude-code
    csharp-ls
    dotnet-sdk_10
    heroic
    mddog
    playerctl
    prismlauncher
    proton-vpn
    qbittorrent
    tree
    unityhub
    wineWow64Packages.stable
    winetricks
  ];

  # Let Home Manager install and manage itself.
  programs.home-manager.enable = true;
}
