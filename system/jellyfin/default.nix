{ ... }:
{
  virtualisation.docker.enable = true;
  users.users.ollie.extraGroups = [ "docker" ];

  systemd.tmpfiles.rules = [
    "d /srv/media 0755 ollie users -"
    "d /var/lib/jellyfin-container 0750 ollie users -"
    "d /var/lib/jellyfin-container/config 0750 ollie users -"
    "d /var/lib/jellyfin-container/cache 0750 ollie users -"
  ];

  virtualisation.oci-containers = {
    backend = "docker";
    containers.jellyfin = {
      image = "jellyfin/jellyfin:12.4.20261026-211555";
      user = "1000:100";
      volumes = [
        "/var/lib/jellyfin-container/config:/config"
        "/var/lib/jellyfin-container/cache:/cache"
        "/srv/media:/media:ro"
      ];
      environment.TZ = "Europe/London";
      extraOptions = [ "--network=host" ];
    };
  };

  networking.firewall.allowedTCPPorts = [ 8096 ];
}
