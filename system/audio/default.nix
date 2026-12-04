{ pkgs, ... }:

{
  security.rtkit.enable = true;

  services.pipewire = {
    enable = true;
    alsa.enable = true;
    alsa.support32Bit = true;
    pulse.enable = true;
    jack.enable = true;
  };

  # WirePlumber ACP override (safe + stable)
  services.pipewire.wireplumber.extraConfig."10-steelseries-disable-acp" = {
    "monitor.alsa.rules" = [
      {
        matches = [
          # This match is stable across PipeWire versions
          { "api.alsa.card.name" = "SteelSeries GameDAC"; }
        ];
        actions.update-props = {
          "api.alsa.use-acp" = false;
        };
      }
    ];
  };

  # Default output: GameDAC "Game" channel. WirePlumber 0.5 matches values
  # exactly unless they start with "~" (regex); plain "*" globs never match.
  # With ACP off the GameDAC exposes two PCMs (see /sys/bus/usb/devices/*/interface):
  #   playback.0.0 = "GameDAC Chat" (stereo), playback.1.0 = "GameDAC Game" (5.1)
  services.pipewire.wireplumber.extraConfig."20-default-device-priority" = {
    "monitor.alsa.rules" = [
      {
        matches = [
          { "node.name" = "~alsa_output\\.usb-SteelSeries_SteelSeries_GameDAC_.*\\.playback\\.1\\.0"; }
        ];
        actions.update-props = {
          "node.description" = "GameDAC Game";
          "priority.driver" = 2000;
          "priority.session" = 2000;
        };
      }
      {
        matches = [
          { "node.name" = "~alsa_output\\.usb-SteelSeries_SteelSeries_GameDAC_.*\\.playback\\.0\\.0"; }
        ];
        actions.update-props = {
          "node.description" = "GameDAC Chat";
          "priority.driver" = 1500;
          "priority.session" = 1500;
        };
      }
      # Hide the DualSense controller speaker entirely (its mic is left alone).
      # It is exposed as a raw hw node plus a split/loopback sink; match both.
      {
        matches = [
          { "node.name" = "alsa_output.hw_Controller_0"; }
          { "node.name" = "~alsa_output\\.usb-Sony_Interactive_Entertainment_DualSense_.*"; }
        ];
        actions.update-props = {
          "node.disabled" = true;
        };
      }
    ];
  };

  # Per-app routing: media and voice apps play through GameDAC Chat instead of the default.
  # If the Chat sink is gone, the stream falls back to the default output.
  # Each entry in `matches` is OR'd; keys within an entry are AND'd. Binaries are
  # regexes because Nix wraps them (e.g. .spotify-wrapped, .DiscordPTB-wrapped).
  services.pipewire.wireplumber.extraConfig."30-app-routing" = {
    "stream.rules" = [
      {
        matches = [
          {
            "application.process.binary" = "firefox";
            "media.class" = "Stream/Output/Audio";
          }
          {
            "application.process.binary" = "~\\.?spotify(-wrapped)?";
            "media.class" = "Stream/Output/Audio";
          }
          {
            # Discord, Discord PTB and Canary
            "application.process.binary" = "~\\.?Discord(PTB|Canary)?(-wrapped)?";
            "media.class" = "Stream/Output/Audio";
          }
        ];
        actions.update-props = {
          "target.object" = "alsa_output.usb-SteelSeries_SteelSeries_GameDAC_000000000000-00.playback.0.0";
        };
      }
    ];
  };
}
