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
    # 2.22.4+ is needed for Fortnite (EAC Linux v2); 26.05 has 2.22.1
    pkgs-unstable.heroic
    playerctl
    prismlauncher
    tree
    unityhub
  ];

  # Let Home Manager install and manage itself.
  programs.home-manager.enable = true;
}
