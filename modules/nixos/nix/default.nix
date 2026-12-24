{ pkgs, ... }:
{
  nixpkgs.config.allowUnfree = true;

  nix.settings = {
    experimental-features = [
      "nix-command"
      "flakes"
    ];
    auto-optimise-store = true;

    # Noctalia binary cache (Luciole)
    extra-substituters = [ "https://noctalia.cachix.org" ];
    extra-trusted-public-keys = [
      "noctalia.cachix.org-1:pCOR47nnMEo5thcxNDtzWpOxNFQsBRglJzxWPp3dkU4="
    ];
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
