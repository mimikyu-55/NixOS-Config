{ pkgs, ... }:
{
  users.users.max = {
    isNormalUser = true;
    shell = pkgs.zsh;
  };
}