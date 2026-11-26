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
  version = "0.2.11";

  src = fetchCrate {
    inherit (finalAttrs) pname version;
    hash = "sha256-fo0uL/XPdd0F7tdColcLfsypEyL4RAWobw7U25ZL6mo=";
  };

  cargoHash = "sha256-zr1siKwsIklWnkx919sC3KWkThtY5kiyyLWO/v5iitc=";

  nativeBuildInputs = [ writableTmpDirAsHomeHook ];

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
