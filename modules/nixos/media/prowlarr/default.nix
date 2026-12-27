{ ... }:
{
  systemd.tmpfiles.rules = [
    "d /var/lib/prowlarr-container 0750 mimikyu users -"
    "d /var/lib/prowlarr-container/config 0750 mimikyu users -"
  ];

  virtualisation.oci-containers = {
    containers.prowlarr = {
      image = "lscr.io/linuxserver/prowlarr:3.2.1";
      volumes = [
        "/var/lib/prowlarr-container/config:/config"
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
