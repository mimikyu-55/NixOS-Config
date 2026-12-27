{ ... }:
{
  systemd.tmpfiles.rules = [
    "d /var/lib/jellyfin-container 0750 mimikyu users -"
    "d /var/lib/jellyfin-container/config 0750 mimikyu users -"
    "d /var/lib/jellyfin-container/cache 0750 mimikyu users -"
  ];

  virtualisation.oci-containers = {
    containers.jellyfin = {
      image = "jellyfin/jellyfin:12.4.20261026-211555";
      user = "1000:100";
      volumes = [
        "/var/lib/jellyfin-container/config:/config"
        "/var/lib/jellyfin-container/cache:/cache"
        # Keep the in-container path /media: it is stored in the database.
        "/mnt/media:/media:ro"
      ];
      environment.TZ = "Europe/London";
      extraOptions = [ 
        "--network=host"
        "--device=/dev/dri:/dev/dri"
        "--group-add=303"
        ];
    };
  };

  # Never start Jellyfin without the media mounted: a scan of an empty
  # folder would drop the library and watch history.
  systemd.services.docker-jellyfin.unitConfig.RequiresMountsFor = [ "/mnt/media" ];

  networking.firewall.allowedTCPPorts = [ 8096 ];
}
