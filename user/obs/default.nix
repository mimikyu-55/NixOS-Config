{ pkgs, ... }:
{
  programs.obs-studio = {
    enable = true;

    plugins = with pkgs.obs-studio-plugins; [
      obs-pipewire-audio-capture # Record audio from individual apps
    ];
  };
}
