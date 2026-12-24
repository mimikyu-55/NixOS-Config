{ ... }:
{
  programs.mangohud = {
    enable = true;
    settings = {
      fps = true;
      gpu_temp = true;
      cpu_temp = true;

      no_display = true;
    };
  };
}
