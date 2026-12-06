{ inputs, pkgs, ... }:
{
  imports = [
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
    # 2.22.4+ is needed for Fortnite (EAC Linux v2); 26.05 has 2.22.1
    inputs.nixpkgs-unstable.legacyPackages.${pkgs.stdenv.hostPlatform.system}.heroic
    playerctl
    prismlauncher
    tree
    unityhub
  ];

  # Let Home Manager install and manage itself.
  programs.home-manager.enable = true;
}
