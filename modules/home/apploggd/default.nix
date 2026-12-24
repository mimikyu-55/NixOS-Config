{ pkgs, ... }:
{
  home.packages = [ (pkgs.callPackage ../../../pkgs/apploggd/package.nix { }) ];
}
