{
  lib,
  fetchCrate,
  rustPlatform,
  writableTmpDirAsHomeHook,
  nix-update-script,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "rpi-subagents";
  version = "0.1.17";

  src = fetchCrate {
    inherit (finalAttrs) pname version;
    hash = "sha256-5DfZABAoN0O8BBGDv1TvFHvaCxrq+B8FHFcgwgVOs9A=";
  };

  cargoHash = "sha256-B8NPABGhon2PgDwkLRxCAYj3QxgTPKoRj2+Pqpw6ZrM=";

  nativeBuildInputs = [ writableTmpDirAsHomeHook ];

  cargoBuildFlags = [ "--lib" ];
  doCheck = true;

  postInstall = ''
    test -s "$out/lib/librpi_subagents.so"
  '';

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "Native host-managed subagent extension for rPi";
    homepage = "https://github.com/pi-rust/rpi-extension/tree/main/packages/rpi-subagents";
    license = lib.licenses.mit;
    maintainers = [ ];
    platforms = [
      "x86_64-linux"
      "aarch64-linux"
    ];
  };
})
