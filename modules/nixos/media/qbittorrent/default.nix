{ ... }:
{
  systemd.tmpfiles.rules = [
    "d /var/lib/qbittorrent-container 0750 mimikyu users -"
    "d /var/lib/qbittorrent-container/config 0750 mimikyu users -"
  ];

  virtualisation.oci-containers = {
    containers.qbittorrent = {
      image = "lscr.io/linuxserver/qbittorrent:5.3.1";
      dependsOn = [ "gluetun" ];
      volumes = [
        "/var/lib/qbittorrent-container/config:/config"
        "/mnt/media:/media"
      ];
      environment = {
        TZ = "Europe/London";
        PUID = "1000";
        PGID = "100";
        WEBUI_PORT = "8080";
      };
      extraOptions = [
        "--network=container:gluetun"
      ];
    };
  };

  systemd.services.docker-qbittorrent.unitConfig.RequiresMountsFor = [ "/mnt/media" ];

  systemd.services.docker-qbittorrent = {
    bindsTo = [ "docker-gluetun.service" ];
    partOf = [ "docker-gluetun.service" ];
  };

}
