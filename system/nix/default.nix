{ pkgs, ... }:
{
  nixpkgs.config.allowUnfree = true;

  nix.settings = {
    experimental-features = [
      "nix-command"
      "flakes"
    ];
    auto-optimise-store = true;
  };

  nix.gc = {
    automatic = true;
    dates = "weekly";
    options = "--delete-older-than 14d";
  };

  # Running binaries that were not built for NixOS
  programs.appimage = {
    enable = true;
    binfmt = true;
  };

  programs.nix-ld.enable = true;
  programs.nix-ld.libraries = with pkgs; [
    libx11
    libxcb
    wayland
    zlib
    util-linux.lib
    fontconfig
    fribidi
    freetype
    gtk3
    webkitgtk_4_1
    libsoup_3
    openssl
    glib
    cairo
    pango
    gdk-pixbuf
    expat
    harfbuzz
    libgbm
    libdrm
    libgpg-error
    libGL
    gmp
  ];
}
