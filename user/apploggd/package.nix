{
  buildDotnetModule,
  fetchFromGitHub,
  dotnetCorePackages,
  libice,
  libsm,
  libx11,
  libxcursor,
  libxext,
  libxi,
  libxrandr,
  libxcomposite,
  libxdamage,
  libxfixes,
  libxcb,
  libxkbcommon,
  fontconfig,
  alsa-lib,
  at-spi2-core,
  cairo,
  cups,
  dbus,
  expat,
  libgbm,
  glib,
  nspr,
  nss,
  pango,
  systemdLibs,
}:
buildDotnetModule {
  pname = "apploggd";
  version = "1.3.0-unstable-2026-12-09";

  # My fork, for the login fix (nik250dev/apploggd#16)
  src = fetchFromGitHub {
    owner = "mimikyu-55";
    repo = "apploggd";
    rev = "3432093e6c41909acb9bc7575f07156a021857ef";
    hash = "sha256-GUn6dPxRu8cCp4g1GXhjYGKoH5xHsitEtPtsMQ+Qypg=";
  };

  projectFile = "app/BackloggdMirror/BackloggdMirror.csproj";
  nugetDeps = ./deps.json;
  dotnet-sdk = dotnetCorePackages.sdk_8_0;
  dotnet-runtime = dotnetCorePackages.runtime_8_0;
  executables = [ "Apploggd" ];

  # The app writes its own menu and autostart entries with its process path,
  # which is the unwrapped binary in the store; point them at the wrapper on PATH
  postPatch = ''
    substituteInPlace app/BackloggdMirror/Services/Platform/Linux/LinuxDesktopFile.cs \
      --replace-fail 'return Environment.ProcessPath;' 'return "Apploggd";'
  '';

  # Avalonia's X11 backend, plus what the Chromium that Playwright downloads needs
  runtimeDeps = [
    libice
    libsm
    libx11
    libxcursor
    libxext
    libxi
    libxrandr
    libxcomposite
    libxdamage
    libxfixes
    libxcb
    libxkbcommon
    fontconfig
    alsa-lib
    at-spi2-core
    cairo
    cups
    dbus
    expat
    libgbm
    glib
    nspr
    nss
    pango
    systemdLibs
  ];
}
