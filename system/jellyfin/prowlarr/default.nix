{ ... }:
{
  systemd.tmpfiles.rules = [
    "d /var/lib/prowlarr-container 0750 ollie users -"
    "d /var/lib/prowlarr-container/config 0750 ollie users -"
  ];

  virtualisation.oci-containers = {
    containers.prowlarr = {
      image = "lscr.io/linuxserver/prowlarr:3.1.0";
      volumes = [
        "/var/lib/prowlarr-container/config:/config"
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

  networking.firewall.allowedTCPPorts = [ 9696 ];
}
