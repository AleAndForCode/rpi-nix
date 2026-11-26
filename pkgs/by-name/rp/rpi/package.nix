{
  lib,
  fetchFromGitHub,
  rustPlatform,
  pkg-config,
  sqlite,
  writableTmpDirAsHomeHook,
  git,
  testers,
  nix-update-script,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "rpi";
  version = "0.29.0";

  src = fetchFromGitHub {
    owner = "bigfish1913";
    repo = "pi-rust";
    tag = "v${finalAttrs.version}";
    hash = "sha256-hQXH3lN/4ZnbknFN+rNrfnFDzx9+fEefLssn+cGVXgw=";
  };

  cargoHash = "sha256-0r+poZ1dPhHWtMWoFjvpFE8Ls/nY2csrorykA1URO8A=";

  nativeBuildInputs = [
    pkg-config
    writableTmpDirAsHomeHook
  ];

  buildInputs = [ sqlite ];

  postPatch = ''
    # The test fixture looks for its native cdylib in target/debug.
    substituteInPlace crates/rpi-cli/tests/support/resource_fixture.rs \
      --replace-fail '.arg(&target)' $'.arg(&target)\n        .env_remove("CARGO_BUILD_TARGET")'

    # Exercise special-bit stripping with the sticky bit, which the sandbox permits.
    substituteInPlace crates/rpi-cli/tests/resource_management.rs \
      --replace-fail '("update", 0o7754)' '("update", 0o1754)' \
      --replace-fail '("reinstall", 0o4755)' '("reinstall", 0o1755)'
  '';

  env = {
    # Prefer nixpkgs' SQLite over the bundled libsqlite3-sys copy.
    LIBSQLITE3_SYS_USE_PKG_CONFIG = "1";
    # Match upstream CI and limit the size of the workspace test binaries.
    CARGO_PROFILE_DEV_DEBUG = "0";
    CARGO_PROFILE_TEST_DEBUG = "0";
    CARGO_INCREMENTAL = "0";
  };

  cargoBuildFlags = [
    "--package"
    "rpi-cli"
    "--bin"
    "rpi"
  ];

  nativeCheckInputs = [ git ];
  checkType = "debug";
  cargoTestFlags = [
    "--workspace"
    "--locked"
    "--no-fail-fast"
  ];
  doCheck = true;

  postInstall = ''
    test -x "$out/bin/rpi"
  '';

  passthru = {
    updateScript = nix-update-script { };
    tests.version = testers.testVersion {
      package = finalAttrs.finalPackage;
      command = "rpi --version";
    };
  };

  meta = {
    description = "Rust-native coding agent and terminal CLI";
    homepage = "https://github.com/bigfish1913/pi-rust";
    changelog = "https://github.com/bigfish1913/pi-rust/releases/tag/v${finalAttrs.version}";
    license = lib.licenses.mit;
    maintainers = [ ];
    mainProgram = "rpi";
    platforms = [
      "x86_64-linux"
      "aarch64-linux"
    ];
  };
})
