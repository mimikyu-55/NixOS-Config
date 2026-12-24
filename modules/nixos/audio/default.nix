{ pkgs, ... }:
{
  security.rtkit.enable = true;

  services.pipewire = {
    enable = true;
    alsa.enable = true;
    alsa.support32Bit = true;
    pulse.enable = true;
  };

  # On by default; Chromium-based apps start it at launch even though nothing uses text-to-speech
  services.speechd.enable = false;

  environment.systemPackages = with pkgs; [
    pavucontrol # volume mixer
    pulseaudio # for pactl
    qpwgraph # PipeWire patchbay
  ];
}
