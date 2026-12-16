{
  lib,
  fetchCrate,
  rustPlatform,
  writableTmpDirAsHomeHook,
  nix-update-script,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "rpi-mcp-server";
  version = "0.1.11";

  src = fetchCrate {
    inherit (finalAttrs) pname version;
    hash = "sha256-zQ7xGJdNkh3PiZtmPuL++mfo27qC2s6scuTXzUcL0Fg=";
  };

  cargoHash = "sha256-7QZNT0G5iSCMzrlboJY2vN2dut6wXeepUlPHefP2epM=";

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
