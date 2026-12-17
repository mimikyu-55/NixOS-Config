{ ... }:
{
  virtualisation.docker.enable = true;
  users.users.ollie.extraGroups = [ "docker" ];
  virtualisation.oci-containers.backend = "docker";
  virtualisation.docker.autoPrune.enable = true;
}
