{ ... }:
{

  systemd.tmpfiles.rules = [
    "d /var/lib/qbittorrent-container 0750 ollie users -"
    "d /var/lib/qbittorrent-container/config 0750 ollie users -"
    "d /mnt/media/downloads 0755 ollie users -"
  ];

  virtualisation.oci-containers.containers = {
    gluetun = {
      image = "qmcgaw/gluetun:v3.41.3";
      extraOptions = [ "--cap-add=NET_ADMIN" "--device=/dev/net/tun" ];
      ports = [ "127.0.0.1:8080:8080" ];
      environment = {
        TZ = "Europe/London";
        VPN_SERVICE_PROVIDER = "protonvpn";
        VPN_TYPE = "wireguard";
        VPN_PORT_FORWARDING = "on";
        PORT_FORWARD_ONLY = "on"; # only P2P servers that support forwarding
        SERVER_COUNTRIES = "Netherlands";
        # Push the forwarded port into qBittorrent whenever it changes.
        VPN_PORT_FORWARDING_UP_COMMAND = ''/bin/sh -c 'wget -O- --retry-connrefused --post-data "json={\"listen_port\":{{PORTS}}}" http://127.0.0.1:8080/api/v2/app/setPreferences 2>&1' '';
      };
      environmentFiles = [ "/etc/secrets/proton-wireguard.env" ];
    };

    qbittorrent = {
      image = "linuxserver/qbittorrent:5.3.1_v2.1.3-ls493";
      dependsOn = [ "gluetun" ];
      extraOptions = [ "--network=container:gluetun" ];
      environment = {
        PUID = "1000";
        PGID = "100";
        TZ = "Europe/London";
        WEBUI_PORT = "8080";
      };
      volumes = [
        "/var/lib/qbittorrent-container/config:/config"
        "/mnt/media/downloads:/downloads"
      ];
    };
  };

  systemd.services.docker-qbittorrent.partOf = [ "docker-gluetun.service" ];
  systemd.services.docker-qbittorrent.unitConfig.RequiresMountsFor = [ "/mnt/media" ];
}
