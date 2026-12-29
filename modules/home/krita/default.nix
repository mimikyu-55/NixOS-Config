{ pkgs, ... }:
{
  home.packages = [
    (pkgs.symlinkJoin {
      name = "krita-wayland";
      paths = [ pkgs.krita ];
      nativeBuildInputs = [ pkgs.makeWrapper ];
      postBuild = ''
        wrapProgram $out/bin/krita --set-default QT_QPA_PLATFORM wayland
      '';
    })
  ];
}
