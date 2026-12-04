{ pkgs, ... }:
{
  programs.vscodium = {
    enable = true;

    # Added alongside extensions installed from the UI, which are kept
    profiles.default.extensions = with pkgs.vscode-extensions; [
      vytautassurvila.csharp-ls # C# language support for Unity scripts
    ];
  };

  programs.git = {
    enable = true;

    settings = {
      user.name = "Oliver";
      user.email = "github.visibly545@passmail.com";

      init.defaultBranch = "main";
      pull.rebase = true;
    };
  };

  programs.firefox.enable = true;
}
