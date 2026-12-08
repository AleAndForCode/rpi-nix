{
  lib,
  fetchFromGitHub,
  rustPlatform,
  pkg-config,
  sqlite,
  writableTmpDirAsHomeHook,
  git,
  coreutils,
  testers,
  nix-update-script,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "rpi";
  version = "1.0.1";

  src = fetchFromGitHub {
    owner = "bigfish1913";
    repo = "pi-rust";
    tag = "v${finalAttrs.version}";
    hash = "sha256-aYmsaLNedMGu1ISrHirLFgmsE31sodh6kLgWoIb/Fh4=";
  };

  cargoHash = "sha256-7zjd1tP9SERKl42SugAxdICeS9GDKL+eM56dSdOmn3Q=";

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

    # The Nix build sandbox does not provide these utilities under /bin.
    substituteInPlace crates/rpi-cli/src/host/bindings_tests.rs \
      --replace-fail '/bin/sleep' '${coreutils}/bin/sleep' \
      --replace-fail '/bin/pwd' '${coreutils}/bin/pwd' \
      --replace-fail '/bin/cat' '${coreutils}/bin/cat'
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

  nativeCheckInputs = [
    coreutils
    git
  ];
  checkType = "debug";
  cargoTestFlags = [
    "--workspace"
    "--locked"
    "--no-fail-fast"
  ];
  doCheck = true;

  # The local Nix builder attaches a TTY to stdout. Pipe the test output so
  # the upstream no-TTY clipboard guard exercises the environment it expects.
  checkPhase = ''
    set -o pipefail
    cargoCheckHook 2>&1 | tee cargo-test.log
  '';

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
