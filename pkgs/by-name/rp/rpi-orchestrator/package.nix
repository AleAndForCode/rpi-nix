{
  lib,
  fetchCrate,
  rustPlatform,
  writableTmpDirAsHomeHook,
  nix-update-script,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "rpi-orchestrator";
  version = "0.1.21";

  src = fetchCrate {
    inherit (finalAttrs) pname version;
    hash = "sha256-IWAiy+5hvJWcRtxKrmIlLj5YAvtSkOrF+rQ+fCQEsH8=";
  };

  cargoHash = "sha256-lJlfblxtidWgjtZ/EjTM+4raL12h13UGxt7ZvrDg2PE=";

  nativeBuildInputs = [ writableTmpDirAsHomeHook ];

  postPatch = ''
    # crates.io omits the unpublished path-only rpi-abi-test-support
    # dev-dependency, so this test module cannot compile from the published
    # crate. The production library does not depend on it.
    substituteInPlace src/kit.rs \
      --replace-fail $'#[cfg(test)]\n#[path = "registration_tests.rs"]\nmod registration_tests;\n' ""
  '';

  # A native cdylib, not an executable or an npm extension.
  cargoBuildFlags = [ "--lib" ];
  doCheck = true;

  postInstall = ''
    test -s "$out/lib/librpi_orchestrator.so"
  '';

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "Native subprocess and task-graph orchestration extension for rPi";
    homepage = "https://github.com/pi-rust/rpi-extension/tree/main/packages/rpi-orchestrator";
    license = lib.licenses.mit;
    maintainers = [ ];
    platforms = [
      "x86_64-linux"
      "aarch64-linux"
    ];
  };
})
