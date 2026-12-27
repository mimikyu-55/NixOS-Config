{ ... }:
{
  systemd.tmpfiles.rules = [
    "d /var/lib/seerr-container 0750 mimikyu users -"
    "d /var/lib/seerr-container/config 0750 mimikyu users -"
  ];

  virtualisation.oci-containers = {
    containers.seerr = {
      image = "ghcr.io/seerr-team/seerr:v3.5.2";
      user = "1000:100";
      volumes = [
        "/var/lib/seerr-container/config:/app/config"
      ];
      environment = {
        TZ = "Europe/London";
        PORT = "5055";
      };
      extraOptions = [
        "--network=host"
        "--init"
      ];
    };
  };

  networking.firewall.allowedTCPPorts = [ 5055 ];
}