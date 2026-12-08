{
  lib,
  fetchCrate,
  rustPlatform,
  writableTmpDirAsHomeHook,
  procps,
  nix-update-script,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "rpi-mcp-adapter";
  version = "0.2.17";

  src = fetchCrate {
    inherit (finalAttrs) pname version;
    hash = "sha256-dIQCb6y8zzzDn4lUEjviYhrU9whoJt49UZ37KfdJbyg=";
  };

  cargoHash = "sha256-o2Fv2JNZRIPIcNQsTXcm5fklg2ZSLutLD/Ygx7lZXK0=";

  nativeBuildInputs = [ writableTmpDirAsHomeHook ];

  postPatch = ''
    # crates.io omits the unpublished path-only rpi-abi-test-support
    # dev-dependency, so this integration target cannot compile from the
    # published crate. The production library does not depend on it.
    substituteInPlace Cargo.toml \
      --replace-fail $'[[test]]\nname = "registration_isolation"\npath = "tests/registration_isolation.rs"\n' ""
  '';

  # A native cdylib, not an executable or an npm extension.
  cargoBuildFlags = [ "--lib" ];
  doCheck = true;

  nativeCheckInputs = [ procps ];

  postInstall = ''
    test -s "$out/lib/librpi_mcp_adapter.so"
  '';

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "Native MCP client adapter extension for rPi";
    homepage = "https://github.com/pi-rust/rpi-extension/tree/main/packages/rpi-mcp-adapter";
    license = lib.licenses.mit;
    maintainers = [ ];
    platforms = [
      "x86_64-linux"
      "aarch64-linux"
    ];
  };
})
