{
  lib,
  rustPlatform,
  fetchFromGitHub,
}:
rustPlatform.buildRustPackage rec {
  pname = "soloist-mpris";
  version = "0.2.2";

  src = fetchFromGitHub {
    owner = "TobiasVeiga00";
    repo = "soloist-mpris";
    rev = "v${version}";
    hash = "sha256-VytHdJL5IqZ2DWiPo7A3BTDaDIyeWFlUZ20H/Fs5354=";
  };

  cargoHash = "sha256-UOJHwsSepwPgoZSbgL028B2i1lDOQGx1ZXIH1rCucfY=";

  meta = {
    description = "MPRIS bridge for Spotify Soloist";
    homepage = "https://github.com/TobiasVeiga00/soloist-mpris";
    license = lib.licenses.mit;
    mainProgram = "soloist-mpris";
  };
}
