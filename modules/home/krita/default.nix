{ pkgs, ... }:
{
  home.packages = [
    # Native Wayland crashes on pen input, so use XWayland and let Qt handle scaling
    (pkgs.symlinkJoin {
      name = "krita-xwayland";
      paths = [ pkgs.krita ];
      nativeBuildInputs = [ pkgs.makeWrapper ];
      postBuild = ''
        wrapProgram $out/bin/krita \
          --set-default QT_QPA_PLATFORM xcb \
          --set-default QT_SCALE_FACTOR 1.875
      '';
    })
  ];
}
