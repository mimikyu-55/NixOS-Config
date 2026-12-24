{ pkgs, ... }:
{
  home.username = "ollie";
  home.homeDirectory = "/home/ollie";

  home.packages = with pkgs; [
    claude-code
    proton-vpn
    tree
  ];

  # Let Home Manager install and manage itself.
  programs.home-manager.enable = true;
}
