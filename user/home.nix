{ pkgs, ... }:
{
  imports = [
    ./apps/apploggd.nix
    ./apps/spicetify.nix
    ./hyprland
    ./quickshell
    ./shell/aliases.nix
    ./shell/bash.nix
    ./shell/zsh.nix
    ./terminal/kitty.nix
    ./programs.nix
  ];

  home.username = "ollie";
  home.homeDirectory = "/home/ollie";

  home.stateVersion = "26.05"; # Don't change

  home.packages = with pkgs; [
    claude-code
    csharp-ls
    discord-ptb
    dotnet-sdk
    playerctl
    prismlauncher
    tree
    unityhub
  ];

  # Let Home Manager install and manage itself.
  programs.home-manager.enable = true;
}
