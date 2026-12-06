{ ... }:
let
  flake = "~/.dotfiles";
in
{
  home.shellAliases = {
    nrs = "sudo nixos-rebuild switch --flake ${flake}#nixos";
    hms = "home-manager switch --flake ${flake}#ollie";
    rebuild = "nrs && hms";
  };

  programs.bash.enable = true;

  programs.zsh = {
    enable = true;
    enableCompletion = true;
    autosuggestion.enable = true;
    syntaxHighlighting.enable = false;
  };
}
