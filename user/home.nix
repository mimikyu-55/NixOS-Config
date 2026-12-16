{ pkgs, pkgs-unstable, ... }:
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
    claude-code
    csharp-ls
    dotnet-sdk_10
    heroic
    playerctl
    prismlauncher
    tree
    unityhub
  ];

  # Let Home Manager install and manage itself.
  programs.home-manager.enable = true;
}
