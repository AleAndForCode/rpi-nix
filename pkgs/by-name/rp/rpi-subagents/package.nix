{
  lib,
  fetchCrate,
  rustPlatform,
  writableTmpDirAsHomeHook,
  nix-update-script,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "rpi-subagents";
  version = "0.1.21";

  src = fetchCrate {
    inherit (finalAttrs) pname version;
    hash = "sha256-jlwHyyKAYPdDvKlXJKB4jGkJN3SS5bXhyXLt13SnY70=";
  };

  cargoHash = "sha256-RWQz4M8ZTk6Ea6UcJs8Qk56qA1//DdO6LTJpodhiXg0=";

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
