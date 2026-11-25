# rpi-nix

Nix packaging for [bigfish1913/pi-rust](https://github.com/bigfish1913/pi-rust)
and its native Rust extensions from [pi-rust/rpi-extension](https://github.com/pi-rust/rpi-extension).

The flake builds the CLI and optional plugins from pinned sources with
`rustPlatform.buildRustPackage`.

## Quick start

With Nix flakes enabled, run the CLI directly from GitHub.

```sh
nix run github:AleAndForCode/rpi-nix -- --version
```

## Packaged releases

| Attribute | Version | Source |
| --- | --- | --- |
| `rpi` (also `default`) | 0.28.0 | GitHub tag `v0.28.0` |
| `rpi-orchestrator` | 0.1.6 | crates.io |
| `rpi-subagents` | 0.1.17 | crates.io |

The flake exposes `x86_64-linux` and `aarch64-linux` outputs. Builds and the
offline plugin smoke test were verified on `x86_64-linux`. The `aarch64-linux`
outputs were checked by evaluation. Both extensions are installed independently
of the CLI. Orchestrator launches subprocesses and accepts per-task provider and
model fields. Subagents delegates to host-managed children that inherit the
parent session's provider, model, and thinking level.

## Build from a checkout

Clone the repository and build the CLI.

```sh
git clone https://github.com/AleAndForCode/rpi-nix.git
cd rpi-nix
nix build .#rpi -L
./result/bin/rpi --version
```

Build either native extension separately.

```sh
nix build .#rpi-orchestrator -L -o result-orchestrator
nix build .#rpi-subagents -L -o result-subagents
```

Each extension installs a shared library under `lib/`. Pass the library
directory to `rpi --extensions-dir` to load an extension. Repeat the flag to
load both.

```sh
nix run .#rpi -- --extensions-dir "$PWD/result-orchestrator/lib"
```

## Use from another flake

Add `rpi-nix` to your flake inputs.

```nix
inputs.rpi-nix.url = "github:AleAndForCode/rpi-nix";
```

Use `inputs.rpi-nix.packages.${system}.rpi` to consume the package with this
flake's pinned toolchain. To expose the packages as `pkgs.rpi`,
`pkgs.rpi-orchestrator`, and `pkgs.rpi-subagents`, apply the overlay. It uses the
Rust toolchain from the package set you apply it to.

```nix
nixpkgs.overlays = [ inputs.rpi-nix.overlays.default ];
```

With the overlay applied, Home Manager can install the CLI and link an
extension into rpi's default user extension directory.

```nix
{ pkgs, ... }:
{
  home.packages = [ pkgs.rpi ];

  home.file.".rpi/agent/extensions/librpi_orchestrator.so".source =
    "${pkgs.rpi-orchestrator}/lib/librpi_orchestrator.so";
}
```

Orchestrator launches the `rpi` executable as a subprocess and needs it on
`PATH`. To update a Nix-managed installation, update the flake input.

## Development

Package definitions live under `pkgs/by-name/rp/` and use the upstream Cargo
lockfiles. The CLI builds with upstream's default features, which leave its
optional SQLite backend disabled. The CLI and extension derivations all run
their Rust tests in the Nix build sandbox.

```sh
nix flake check -L
nix fmt -- flake.nix overlay.nix scripts/packages.nix pkgs/by-name/rp/*/package.nix
nix develop -c shellcheck scripts/*.sh
nix develop -c bash scripts/check-closure.sh
```

Refresh the hashes for a pinned release, or select a new version.

```sh
nix develop -c bash scripts/update.sh rpi
nix develop -c bash scripts/update.sh rpi stable
nix develop -c bash scripts/update.sh rpi 0.28.0
```

Use `rpi-orchestrator` or `rpi-subagents` in the same commands to update an
extension. The updater evaluates the checkout on each pass so Cargo dependency
hashing picks up any change to the source hash.

## References

- [rpi 0.28.0 release](https://github.com/bigfish1913/pi-rust/releases/tag/v0.28.0)
- [Orchestrator documentation](https://docs.rs/rpi-orchestrator/0.1.6/rpi_orchestrator/)
- [Subagents crate](https://crates.io/crates/rpi-subagents)
- [Rust packaging in nixpkgs](https://nixos.org/manual/nixpkgs/unstable/#compiling-rust-applications-with-cargo)
- [nix-update](https://github.com/Mic92/nix-update)
