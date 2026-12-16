{ pkgs, ... }:
{
  programs.yazi = {
    enable = true;
    enableZshIntegration = true; 

    settings = {
      opener.markdown = [
        { run = ''mdd "%s"''; block = true; desc = "mddog"; }
      ];
      open.prepend_rules = [
        { url = "*.md"; use = [ "markdown" "edit" ]; }
      ];
    };
  };
}