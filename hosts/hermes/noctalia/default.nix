{ ... }:
{
  programs.noctalia.settings.idle.behavior.lock = {
    timeout = 300;
    action = "lock";
  };
}