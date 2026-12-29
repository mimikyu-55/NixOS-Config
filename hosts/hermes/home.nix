{ ... }:
{
  imports = [
    ./hyprland
    ./monitors/home.nix
    ./noctalia

    ../../modules/home/common
    ../../modules/home/bluetooth
    ../../modules/home/discord
    ../../modules/home/firefox
    ../../modules/home/ghostty
    ../../modules/home/git
    ../../modules/home/hyprland
    ../../modules/home/krita
    ../../modules/home/luciole
    ../../modules/home/noctalia
    ../../modules/home/obs
    ../../modules/home/shell
    ../../modules/home/spotify-player
    ../../modules/home/unity
    ../../modules/home/vscodium
    ../../modules/home/yazi
  ];

  home.stateVersion = "26.11"; # Don't change
}