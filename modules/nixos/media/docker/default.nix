{ ... }:
{
  virtualisation.docker.enable = true;
  users.users.mimikyu.extraGroups = [ "docker" ];
  virtualisation.oci-containers.backend = "docker";
  virtualisation.docker.autoPrune.enable = true;
}
