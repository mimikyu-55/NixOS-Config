{ inputs, lib, ... }:
let
  readToml = file: builtins.fromTOML (builtins.readFile file);
in
{
  imports = [ inputs.noctalia.homeModules.default ];
  programs.noctalia = {
    enable = true;
    settings = lib.foldl lib.recursiveUpdate { } (
      map readToml [
        ./config/wallpaper.toml
        ./config/bar.toml
      ]
    );
  };
}
