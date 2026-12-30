{ pkgs, ... }:
{
  users.users.max = {
    isNormalUser = true;
    shell = pkgs.zsh;
    packages = with pkgs; [ firefox krita ];
  };
}