{
  lib,
  fetchCrate,
  rustPlatform,
  writableTmpDirAsHomeHook,
  nix-update-script,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "rpi-mcp-server";
  version = "0.1.8";

  src = fetchCrate {
    inherit (finalAttrs) pname version;
    hash = "sha256-42hMnC+FScXqJrcS51Q3rJTn/p9bLgvVQAWdBSlWf/k=";
  };

  cargoHash = "sha256-fsl/nSpfmM7TxdW2E9zMwULsK/7YRjsoLY5Q2amn6k0=";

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
