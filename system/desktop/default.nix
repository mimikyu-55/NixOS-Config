{ pkgs, ... }:
{
  # Also enables the default display manager (LightDM), so this is the login screen
  services.xserver.enable = true;

  # Match the login screen's monitor layout to Hyprland's (user/hyprland/config/monitors.lua).
  # X's NVIDIA output names differ from Hyprland's, so find each monitor by its EDID serial.
  services.xserver.displayManager.setupCommands =
    let
      xrandr = "${pkgs.xrandr}/bin/xrandr";
      awk = "${pkgs.gawk}/bin/awk";
      od = "${pkgs.coreutils}/bin/od";
      tr = "${pkgs.coreutils}/bin/tr";
    in
    ''
      output_for_serial() {
        hex=$(printf %s "$1" | ${od} -An -tx1 | ${tr} -d ' \n')
        ${xrandr} --prop | ${awk} -v serial="$hex" '
          /^[^ \t]/ { output = $1 }
          /EDID:/ { in_edid = 1; edid = ""; next }
          in_edid && /^\t\t[0-9a-f]+$/ { edid = edid $1; next }
          in_edid { in_edid = 0; if (index(edid, serial)) print output }
        '
      }

      left=$(output_for_serial BC0M044702352)  # Hyprland DP-1
      right=$(output_for_serial BC0M044703072) # Hyprland DP-3

      if [ -n "$left" ] && [ -n "$right" ]; then
        ${xrandr} --output "$left" --auto --pos 0x0 --primary \
                  --output "$right" --auto --pos 1920x0
      fi
    '';

  programs.hyprland = {
    enable = true;
    withUWSM = true;
    xwayland.enable = true;
  };

  security.polkit.enable = true;

  # Secret Service keyring so apps (Unity Hub, Discord, VSCodium) can keep
  # logins across reboots. Also adds pam_gnome_keyring to the "login" PAM
  # service, which LightDM includes, so it unlocks with the login password.
  services.gnome.gnome-keyring.enable = true;

  # Launched from the Hyprland config (user/hyprland)
  environment.systemPackages = with pkgs; [
    rofi
    hyprpaper
    pcmanfm
  ];
}
