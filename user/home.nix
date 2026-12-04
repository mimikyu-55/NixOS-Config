{ config, pkgs, ... }:

{
  imports = [
    ./hyprland
    ./quickshell
    ./waybar
    ./shell/zsh.nix
    ./shell/bash.nix
    ./terminal/kitty.nix
    ./programs.nix
    ./apps/spicetify.nix
  ];

  home.username = "ollie";
  home.homeDirectory = "/home/ollie";

  home.stateVersion = "26.05"; # Don't change

  home.packages = with pkgs; [
    discord-ptb
    claude-code
    quickshell
    prismlauncher
  ];

  # Let Home Manager install and manage itself.
  programs.home-manager.enable = true;
}
