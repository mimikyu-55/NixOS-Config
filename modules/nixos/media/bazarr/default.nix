{ ... }:
{
  systemd.tmpfiles.rules = [
    "d /var/lib/bazarr-container 0750 mimikyu users -"
    "d /var/lib/bazarr-container/config 0750 mimikyu users -"
  ];

  virtualisation.oci-containers = {
    containers.bazarr = {
      image = "lscr.io/linuxserver/bazarr:1.6.3";
      volumes = [
        "/var/lib/bazarr-container/config:/config"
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

  systemd.services.docker-bazarr.unitConfig.RequiresMountsFor = [ "/mnt/media" ];

  networking.firewall.allowedTCPPorts = [ 6767 ];
}
