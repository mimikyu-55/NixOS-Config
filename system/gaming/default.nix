{ inputs, pkgs, ... }:
{
  imports = [ ./fortnite ];

  # Millennium: Steam client themes and plugins (see the millennium flake input)
  nixpkgs.overlays = [ inputs.millennium.overlays.default ];

  programs.steam.enable = true;
  programs.steam.package = pkgs.millennium-steam;
  programs.gamemode.enable = true;

  # DualSense controller support
  boot.kernelModules = [ "hid-playstation" ];
}
