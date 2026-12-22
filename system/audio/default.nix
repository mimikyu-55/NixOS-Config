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

  # Disable ACP so the GameDAC exposes its raw Game and Chat PCMs (see below)
  services.pipewire.wireplumber.extraConfig."10-steelseries-disable-acp" = {
    "monitor.alsa.rules" = [
      {
        matches = [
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
          "node.name" = "gamedac_game";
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
          "node.name" = "gamedac_chat";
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

  # Stereo sink in front of GameDAC Game. Games see a 5.1 sink and put dialogue on
  # FC, which the DAC drops unless its DTS mode is on, so give them a 2-channel sink
  # and let PipeWire downmix. Priority above Game's 2000 so it becomes the default.
  services.pipewire.extraConfig.pipewire."91-gamedac-stereo-sink" = {
    "context.modules" = [
      {
        name = "libpipewire-module-loopback";
        args = {
          "node.description" = "GameDAC Game (Stereo)";
          "capture.props" = {
            "node.name" = "gamedac_game_stereo";
            "media.class" = "Audio/Sink";
            "audio.position" = [ "FL" "FR" ];
            "priority.session" = 2100;
          };
          "playback.props" = {
            "node.name" = "playback.gamedac_game_stereo";
            "target.object" = "gamedac_game";
            "audio.position" = [ "FL" "FR" ];
            "node.passive" = true;
          };
        };
      }
    ];
  };

  # Per-app routing: media and voice apps play through GameDAC Chat instead of the default.
  # If the Chat sink is gone, the stream falls back to the default output.
  # WirePlumber 0.5 ignores target.object in stream.rules, so the rules set
  # custom.target and route-to-chat.lua picks it when choosing the stream's output.
  # restore-target is off so a manual move isn't saved under a shared key like
  # media.role:music and then applied to every new stream.
  # Each entry in `matches` is OR'd; keys within an entry are AND'd. Binaries are
  # regexes because Nix wraps them (e.g. .soloist-wrapped).
  services.pipewire.wireplumber.extraConfig."30-app-routing" = {
    "stream.rules" = [
      {
        matches = [
          {
            "application.process.binary" = "firefox";
            "media.class" = "Stream/Output/Audio";
          }
          {
            "application.process.binary" = "~\\.?soloist(-wrapped)?";
            "media.class" = "Stream/Output/Audio";
          }
          {
            # Discord, Discord PTB and Canary
            "application.process.binary" = "~\\.?Discord(PTB|Canary)?(-wrapped)?";
            "media.class" = "Stream/Output/Audio";
          }
        ];
        actions.update-props = {
          "custom.target" = "gamedac_chat";
          "state.restore-target" = false;
        };
      }
    ];

    "wireplumber.components" = [
      {
        name = "route-to-chat.lua";
        type = "script/lua";
        provides = "custom.route-to-chat";
      }
    ];
    "wireplumber.profiles".main."custom.route-to-chat" = "required";
  };

  # Runs after WirePlumber's own check for a target the user picked (e.g. in pavucontrol),
  # so moving a stream by hand still works.
  services.pipewire.wireplumber.extraScripts."route-to-chat.lua" = ''
    lutils = require ("linking-utils")
    local rules = Conf.get_section_as_json ("stream.rules", Json.Array {})

    SimpleEventHook {
      name = "linking/find-custom-target",
      after = "linking/find-defined-target",
      before = {
        "linking/find-filter-target",
        "linking/find-media-role-target",
        "linking/find-default-target",
        "linking/find-best-target",
      },
      interests = {
        EventInterest {
          Constraint { "event.type", "=", "select-target" },
        },
      },
      execute = function (event)
        local source, om, si, si_props, si_flags, target =
            lutils:unwrap_select_target_event (event)
        if target then return end

        local props = JsonUtils.match_rules_update_properties (rules, si_props)
        local target_name = props ["custom.target"]
        if not target_name then return end

        for lnkbl in om:iterate { type = "SiLinkable" } do
          if lnkbl.properties ["node.name"] == target_name and lutils.canLink (si_props, lnkbl) then
            event:set_data ("target", lnkbl)
            return
          end
        end
      end
    }:register ()
  '';
}
