{ pkgs, config, ... }:
{
  programs.vscodium = {
    enable = true;

    profiles.default.extensions = with pkgs.vscode-extensions; [
      anthropic.claude-code
      jnoortheen.nix-ide
      leonardssh.vscord
      ms-dotnettools.vscode-dotnet-runtime
      tamasfe.even-better-toml
      vscode-icons-team.vscode-icons
      vytautassurvila.csharp-ls
    ];
  };

    xdg.configFile."VSCodium/User/settings.json".source =
      config.lib.file.mkOutOfStoreSymlink
        "${config.home.homeDirectory}/.dotfiles/vscodium/settings.json";
}
