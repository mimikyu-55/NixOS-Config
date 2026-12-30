{ pkgs, ... }:
{
  networking.networkmanager.enable = true;

  zramSwap.enable = true;

  programs.zsh.enable = true;

  documentation.nixos.enable = false;

  environment.systemPackages = with pkgs; [
    btop
    fastfetch
    unzip
  ];
}
