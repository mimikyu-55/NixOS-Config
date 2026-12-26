{ ... }:
{
  services.pipewire.wireplumber.extraConfig."10-gamedac" = {
    "monitor.alsa.rules" = [
      # separate game and chat channels
      {
        matches = [
          { "api.alsa.card.name" = "SteelSeries GameDAC"; }
        ];
        actions.update-props = {
          "api.alsa.use-acp" = false;
        };
      }
      {
        matches = [
          { "node.name" = "~alsa_output\\.usb-SteelSeries_SteelSeries_GameDAC_.*\\.playback\\.0\\.0"; }
        ];
        actions.update-props = {
          "priority.session" = 2000;  # make gamedac default output
          "priority.driver" = 2000;
        };
      }
      {
        matches = [
          { "node.name" = "~alsa_output\\.usb-SteelSeries_SteelSeries_GameDAC_.*\\.playback\\.1\\.0"; }
          { "node.name" = "alsa_output.hw_Controller_0"; }
          { "node.name" = "~alsa_output\\.usb-Sony_Interactive_Entertainment_DualSense_.*"; }
        ];
        actions.update-props = {
          "node.disabled" = true;
        };
      }
    ];
  };
}
