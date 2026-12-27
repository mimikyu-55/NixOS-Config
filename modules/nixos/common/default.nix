{ pkgs, ... }:
{
  networking.networkmanager.enable = true;

  zramSwap.enable = true;

  programs.zsh.enable = true;

  users.users.mimikyu = {
    isNormalUser = true;
    extraGroups = [
      "wheel"
      "networkmanager"
    ];
    shell = pkgs.zsh;
  };

  documentation.nixos.enable = false;

  environment.systemPackages = with pkgs; [
    btop
    fastfetch
    unzip
  ];
}
