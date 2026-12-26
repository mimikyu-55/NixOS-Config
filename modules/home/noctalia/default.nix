{ inputs, lib, ... }:
{
  imports = [ inputs.noctalia.homeModules.default ];
  programs.noctalia = {
    enable = true;
    settings = lib.foldl lib.recursiveUpdate { } (
      map lib.importTOML [
        ./config/bar.toml
        ./config/dock.toml
        ./config/idle.toml
        ./config/launcher.toml
        ./config/wallpaper.toml
      ]
    );
  };
}
