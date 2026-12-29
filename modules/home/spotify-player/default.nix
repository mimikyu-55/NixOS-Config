{ config, pkgs, ... }:
let
  apiKeyFile = "${config.xdg.configHome}/soloist/api-key";
  clientIdFile = "${config.xdg.configHome}/spotify-player/client-id";

  # Playlists not listed here go after these, in no particular order
  playlistOrder = [
    "10ILQFmfzlyB5bSYq7Hejl" # tunes
    "37i9dQZEVXcQmBloeRnLak" # Discover Weekly
    "5z5awxg9ACVqYhGui8NHrc" # affection seeking
    "3zTvwe1UjPB4tarjqZAAIq" # gothic
    "0vvXsWCC9xrXsKd4FyS8kM" # Lofi Girl - beats to relax/study to
    "37i9dQZF1EJBGl81uqCtZY" # max + ollie
    "2Mmg47vajJq1tg7Rj6Y91E" # i love my wife
    "4GwCvhEVhvlzKfYKNdNJDo" # meow
    "2ZXhN6l5sRcMu6XuQmdQbM" # vibing
    "37i9dQZF1CKMFBxUbxRIAg" # Your All-Time Top Songs
    "37i9dQZEVXgvuLLK4005a0" # Your Top Songs 2026
    "37i9dQZEVXcXHWVVT0lfDq" # Your Top Songs 2025
    "37i9dQZF1FoyQGyinuuvRu" # Your Top Songs 2024
    "37i9dQZF1Fa1IIVtEpGUcU" # Your Top Songs 2023
    "37i9dQZF1F0sijgNaJdgit" # Your Top Songs 2022
    "37i9dQZF1EUMDoJuT8yJsl" # Your Top Songs 2021
    "37i9dQZF1EM7YTOdeTon0d" # Your Top Songs 2020
    "0iEJUr92TGm9stwiLiMXZi" # My 2024 Playlist in a Bottle
    "37i9dQZF1EYkqdzj48dyYq" # DJ
  ];
in
{
  # librespot can't play on this account (Spotify refuses its audio keys), so
  # Spotify's own Soloist does the playback and spotify-player is a remote for it
  programs.spotify-player = {
    enable = true;
    settings = {
      enable_streaming = "Never";
      enable_notify = false;
      # soloist-mpris handles media keys, even with spotify-player closed
      enable_media_control = false;
      # Own client ID, as the default shared ncspot one is constantly rate limited
      client_id_command = {
        command = "cat";
        args = [ clientIdFile ];
      };
      # Our ID can't list Spotify-made playlists (IDs starting 37i9dQZ), and gets
      # them back without tracks, which crashes the request instead of falling
      # back. Other playlists it can't read return 403 and fall back on their own.
      ncspot_only_get_endpoints = [
        "me/playlists"
        "playlists/37i9dQZ"
      ];
    };
  };

  # spotify-player only reads this file (meant for a folder export tool), and
  # lays the library out in its order
  home.file.".cache/spotify-player/PlaylistFolders_cache.json".text = builtins.toJSON {
    type = "folder";
    children = map (id: {
      type = "playlist";
      uri = "spotify:playlist:${id}";
    }) playlistOrder;
  };

  systemd.user.services.soloist = {
    Unit = {
      Description = "Spotify Soloist";
      After = [ "pipewire.service" ];
      ConditionPathExists = apiKeyFile;
    };
    Service = {
      # Soloist only tries to log in once, at start, so wait up to 2 minutes for the network
      ExecStartPre = toString (
        pkgs.writeShellScript "soloist-wait-online" ''
          for _ in $(${pkgs.coreutils}/bin/seq 60); do
            ${pkgs.coreutils}/bin/timeout 3 ${pkgs.getent}/bin/getent ahosts apresolve.spotify.com >/dev/null && exit 0
            ${pkgs.coreutils}/bin/sleep 2
          done
        ''
      );
      TimeoutStartSec = "3min";
      # --ws is the local control API soloist-mpris connects to
      ExecStart = toString (
        pkgs.writeShellScript "soloist" ''
          exec ${pkgs.soloist}/bin/soloist --device-name "$HOSTNAME" --api-key "$(cat ${apiKeyFile})" --ws 127.0.0.1:0
        ''
      );
      Restart = "on-failure";
      RestartSec = 5;
      # Exit code 10 means the build has expired, so restarting won't help
      RestartPreventExitStatus = 10;
    };
    Install.WantedBy = [ "graphical-session.target" ];
  };

  systemd.user.services.soloist-mpris = {
    Unit = {
      Description = "Spotify Soloist as an MPRIS player";
      PartOf = [ "soloist.service" ];
      After = [ "soloist.service" ];
    };
    Service = {
      ExecStart = "${pkgs.callPackage ../../../pkgs/soloist-mpris/package.nix { }}/bin/soloist-mpris";
      Restart = "on-failure";
      RestartSec = 5;
    };
    Install.WantedBy = [ "soloist.service" ];
  };

  xdg.desktopEntries.spotify-player = {
    name = "Spotify";
    genericName = "Music Player";
    exec = "ghostty --class=local.spotify-player -e spotify_player";
    # Own window class, so it isn't grouped with Ghostty
    settings.StartupWMClass = "local.spotify-player";
    icon = "spotify";
    categories = [
      "Audio"
      "Music"
      "Player"
    ];
  };

  # The icon came with the official client; copy just this one from Papirus
  xdg.dataFile."icons/hicolor/scalable/apps/spotify.svg".source =
    pkgs.runCommand "spotify-icon.svg" { }
      ''
        cp ${pkgs.papirus-icon-theme}/share/icons/Papirus/64x64/apps/spotify-client.svg $out
      '';
}
