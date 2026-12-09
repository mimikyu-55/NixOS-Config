{ pkgs, pkgs-unstable, ... }:
let
  # Discord 1.0.226 no longer reads ~/.config/<channel>/<version>/modules (what
  # nixpkgs stages), only build_info.json's localModulesRoot
  discord-ptb = pkgs.discord-ptb.override {
    unwrappedDiscord = pkgs.discord-ptb.unwrappedDiscord.overrideAttrs (old: {
      nativeBuildInputs = old.nativeBuildInputs ++ [ pkgs.jq ];
      postInstall = (old.postInstall or "") + ''
        info=$out/opt/DiscordPTB/resources/build_info.json
        jq --arg modules "$out/opt/DiscordPTB/modules" \
          '. + { localModulesRoot: $modules, disableUpdater: true }' "$info" > "$info.tmp"
        mv "$info.tmp" "$info"
      '';
    });
  };
in
{
  imports = [
    ./apploggd
    ./bluetooth
    ./firefox
    ./ghostty
    ./git
    ./hyprland
    ./obs
    ./quickshell
    ./shell
    ./spotify-player
    ./vscodium
  ];

  home.username = "ollie";
  home.homeDirectory = "/home/ollie";

  home.stateVersion = "26.05"; # Don't change

  home.packages = with pkgs; [
    claude-code
    csharp-ls
    discord-ptb
    dotnet-sdk_10
    heroic
    playerctl
    prismlauncher
    tree
    unityhub
  ];

  # Let Home Manager install and manage itself.
  programs.home-manager.enable = true;
}
