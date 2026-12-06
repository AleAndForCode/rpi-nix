{
  lib,
  fetchCrate,
  rustPlatform,
  writableTmpDirAsHomeHook,
  nix-update-script,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "rpi-run-stats";
  version = "0.1.10";

  src = fetchCrate {
    inherit (finalAttrs) pname version;
    hash = "sha256-j+TXxKCdepwMGePnrLsyWE4dmlsFpHqYy2XzpOTSh1w=";
  };

  cargoHash = "sha256-dbqjhwc6aZjk/VuxlWlSeXcfxmmxV8qouNAT+o6iaZk=";

  nativeBuildInputs = [ writableTmpDirAsHomeHook ];

  cargoBuildFlags = [ "--lib" ];
  doCheck = true;

  postInstall = ''
    test -s "$out/lib/librpi_run_stats.so"
  '';

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "Live runtime monitoring panel for the rpi agent";
    homepage = "https://github.com/pi-rust/rpi-extension/tree/main/packages/rpi-run-stats";
    license = lib.licenses.mit;
    maintainers = [ ];
    platforms = [
      "x86_64-linux"
      "aarch64-linux"
    ];
  };
})
