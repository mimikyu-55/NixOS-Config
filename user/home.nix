{ pkgs, pkgs-unstable, ... }:
{
  imports = [
    ./firefox
    ./git
    ./hyprland
    ./kitty
    ./obs
    ./quickshell
    ./shell
    ./spicetify
    ./vscodium
  ];

  home.username = "ollie";
  home.homeDirectory = "/home/ollie";

  home.stateVersion = "26.05"; # Don't change

  home.packages = with pkgs; [
    claude-code
    csharp-ls
    discord-ptb
    dotnet-sdk_10
    heroic
    hyprshot
    playerctl
    prismlauncher
    tree
    unityhub
  ];

  # Let Home Manager install and manage itself.
  programs.home-manager.enable = true;
}
