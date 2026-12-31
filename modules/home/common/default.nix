{ pkgs, ... }:
{
  home.username = "mimikyu";
  home.homeDirectory = "/home/mimikyu";

  home.packages = with pkgs; [
    claude-code
    proton-vpn
    python3
    tree
    uv
    (callPackage ../../../pkgs/blip/package.nix { })
  ];

  # Keeps these out of the app launcher
  xdg.dataFile = builtins.listToAttrs (
    map
      (id: {
        name = "applications/${id}.desktop";
        value.text = ''
          [Desktop Entry]
          Type=Application
          Name=${id}
          NoDisplay=true
        '';
      })
      [
        "blueman-adapters"
        "btop"
        "uuctl"
      ]
  );

  # Let Home Manager install and manage itself.
  programs.home-manager.enable = true;
}
