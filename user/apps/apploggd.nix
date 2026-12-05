{ pkgs, ... }:
let
  # Logs game sessions to Backloggd. Not in nixpkgs, so wrap the release
  # AppImage. Its self-updater can't write to the store: bump version and hash
  # here instead (nix store prefetch-file --unpack <url> gives the hash).
  pname = "apploggd";
  version = "1.3.0";

  src = "${
    pkgs.fetchzip {
      url = "https://github.com/nik250dev/apploggd/releases/download/v${version}/Apploggd-v${version}-linux-x64.zip";
      hash = "sha256-H1h2nKbBbVEGDQA24jzUH+PRNHq2csPb/rVcuOdIzdE=";
    }
  }/Apploggd.AppImage";

  extracted = pkgs.appimageTools.extract { inherit pname version src; };

  apploggd = pkgs.appimageTools.wrapType2 {
    inherit pname version src;

    extraPkgs =
      p: with p; [
        icu
        nss
        alsa-lib
      ];

    # Add the bundled desktop entry and icon so it shows up in launchers
    extraInstallCommands = ''
      install -Dm444 ${extracted}/Apploggd.desktop $out/share/applications/apploggd.desktop
      install -Dm444 ${extracted}/Apploggd.png $out/share/pixmaps/Apploggd.png
      substituteInPlace $out/share/applications/apploggd.desktop \
        --replace-fail 'Exec=Apploggd' 'Exec=apploggd'
    '';
  };
in
{
  # Apploggd logs in to Backloggd through a Chromium-based browser
  home.packages = [
    apploggd
    pkgs.chromium
  ];
}
