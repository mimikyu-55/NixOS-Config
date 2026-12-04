{ pkgs, ... }:
{
  imports = [
    ./apps/spicetify.nix
    ./hyprland
    ./quickshell
    ./shell/bash.nix
    ./shell/zsh.nix
    ./terminal/kitty.nix
    ./waybar
    ./programs.nix
  ];

  home.username = "ollie";
  home.homeDirectory = "/home/ollie";

  home.stateVersion = "26.05"; # Don't change

  home.packages = with pkgs; [
    claude-code
    discord-ptb
    prismlauncher
    tree
  ];

  # Let Home Manager install and manage itself.
  programs.home-manager.enable = true;
}
