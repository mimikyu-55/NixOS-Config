{ lib, ... }:
{
  programs.noctalia.settings = lib.importTOML ./noctalia.toml;
}
