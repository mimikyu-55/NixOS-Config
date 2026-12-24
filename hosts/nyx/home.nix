{ ... }:
{
  imports = [
    ./monitors/home.nix

    ../../modules/home/common
    ../../modules/home/apploggd
    ../../modules/home/bluetooth
    ../../modules/home/discord
    ../../modules/home/firefox
    ../../modules/home/gaming
    ../../modules/home/ghostty
    ../../modules/home/git
    ../../modules/home/hyprland
    ../../modules/home/luciole
    ../../modules/home/mangohud
    ../../modules/home/noctalia
    ../../modules/home/obs
    # ../../modules/home/quickshell
    ../../modules/home/shell
    ../../modules/home/spotify-player
    ../../modules/home/unity
    ../../modules/home/vscodium
    ../../modules/home/yazi
  ];

  home.stateVersion = "26.05"; # Don't change
}
