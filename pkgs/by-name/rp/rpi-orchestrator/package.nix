{
  lib,
  fetchCrate,
  rustPlatform,
  writableTmpDirAsHomeHook,
  nix-update-script,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "rpi-orchestrator";
  version = "0.1.6";

  src = fetchCrate {
    inherit (finalAttrs) pname version;
    hash = "sha256-VGFa/RRt+vM7Uz4E7+0RR41AKl7/iRU5We4ZH2n+YRM=";
  };

  cargoHash = "sha256-KIPfEg5qzG2Xd7XXLIchXikcalIpr4it8SThN+073CE=";

  nativeBuildInputs = [ writableTmpDirAsHomeHook ];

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
