{
  lib,
  rustPlatform,
  fetchFromGitHub,
  pkg-config,
  sqlite,
}:
rustPlatform.buildRustPackage rec {
  pname = "blip";
  version = "0.10.2";

  nativeBuildInputs = [ pkg-config ];
  buildInputs = [ sqlite ];
  preCheck = "export HOME=$(mktemp -d)";

  src = fetchFromGitHub {
    owner = "picogeeks";
    repo = "blip";
    rev = "v${version}";
    hash = "sha256-tdEe3hGfd0DWr2DUDWlC4wSpNVprI4TEiYbUMfXodU4=";
  };

  cargoHash = "sha256-LEaccZaTh32a6ckSl08ZM4f9BBEcnU4QluCen/faUAg=";

  meta = {
    description = "Lightweight internet speed test utility";
    homepage = "https://github.com/picogeeks/blip";
    license = lib.licenses.mit;
    mainProgram = "blip";
  };
}
