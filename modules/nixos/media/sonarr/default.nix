{ ... }:
{
  systemd.tmpfiles.rules = [
    "d /var/lib/sonarr-container 0750 mimikyu users -"
    "d /var/lib/sonarr-container/config 0750 mimikyu users -"
  ];

  virtualisation.oci-containers = {
    containers.sonarr = {
      image = "lscr.io/linuxserver/sonarr:4.0.20";
      volumes = [
        "/var/lib/sonarr-container/config:/config"
        "/mnt/media:/media"
      ];
      environment = {
        TZ = "Europe/London";
        PUID = "1000";
        PGID = "100";
      };
      extraOptions = [
        "--network=host"
      ];
    };
  };

  systemd.services.docker-sonarr.unitConfig.RequiresMountsFor = [ "/mnt/media" ];

  networking.firewall.allowedTCPPorts = [ 8989 ];
}
