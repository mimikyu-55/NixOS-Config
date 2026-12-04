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

  programs.obs-studio = {
    enable = true;

    # nixpkgs' OBS doesn't search the NVIDIA driver's library path, so NVENC
    # fails to load (libnvidia-encode.so.1) without this
    package = pkgs.symlinkJoin {
      name = "obs-studio-nvenc";
      paths = [ pkgs.obs-studio ];
      nativeBuildInputs = [ pkgs.makeWrapper ];
      postBuild = ''
        wrapProgram $out/bin/obs --prefix LD_LIBRARY_PATH : /run/opengl-driver/lib
      '';
    };

    plugins = with pkgs.obs-studio-plugins; [
      obs-pipewire-audio-capture # Record audio from individual apps
    ];
  };
}
