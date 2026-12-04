{ inputs, pkgs, ... }:
{
  services.jellyfin = {
    enable = true;
    package = inputs.nixpkgs-unstable.legacyPackages.${pkgs.stdenv.hostPlatform.system}.jellyfin;
  };

  # Media library, writable by both ollie and the jellyfin service
  users.users.ollie.extraGroups = [ "jellyfin" ];
  systemd.tmpfiles.rules = [ "d /mnt/media 2775 ollie jellyfin -" ];
}
