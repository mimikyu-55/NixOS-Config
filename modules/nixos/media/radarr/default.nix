{ ... }:
{
  systemd.tmpfiles.rules = [
    "d /var/lib/radarr-container 0750 mimikyu users -"
    "d /var/lib/radarr-container/config 0750 mimikyu users -"
  ];

  virtualisation.oci-containers = {
    containers.radarr = {
      image = "lscr.io/linuxserver/radarr:7.0.3";
      volumes = [
        "/var/lib/radarr-container/config:/config"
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

  systemd.services.docker-radarr.unitConfig.RequiresMountsFor = [ "/mnt/media" ];

  networking.firewall.allowedTCPPorts = [ 7878 ];
}
