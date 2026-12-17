{ ... }:
{
  virtualisation.oci-containers = {
    containers.flaresolverr = {
      image = "ghcr.io/flaresolverr/flaresolverr:v3.5.2";
      environment = {
        TZ = "Europe/London";
      };
      extraOptions = [ "--network=host" ];
    };
  };
}