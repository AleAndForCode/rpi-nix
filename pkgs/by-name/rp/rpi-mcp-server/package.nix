{
  lib,
  fetchCrate,
  rustPlatform,
  writableTmpDirAsHomeHook,
  nix-update-script,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "rpi-mcp-server";
  version = "0.1.10";

  src = fetchCrate {
    inherit (finalAttrs) pname version;
    hash = "sha256-k2e4KauKFcy9zT5MpvBBp7xHwNQ1pnnvZJvGcGt1bmA=";
  };

  cargoHash = "sha256-UfMSSOH/dXfI54NDOtyngxMJC7Yeru21cauJJw57AqQ=";

  nativeBuildInputs = [ writableTmpDirAsHomeHook ];

  cargoBuildFlags = [ "--lib" ];
  doCheck = true;

  postInstall = ''
    test -s "$out/lib/librpi_mcp_server.so"
  '';

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "MCP server adapter exposing rpi agent capabilities";
    homepage = "https://github.com/pi-rust/rpi-extension/tree/main/packages/rpi-mcp-server";
    license = lib.licenses.mit;
    maintainers = [ ];
    platforms = [
      "x86_64-linux"
      "aarch64-linux"
    ];
  };
})
