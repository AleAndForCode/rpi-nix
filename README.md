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
| `rpi` (also `default`) | 1.0.1 | GitHub tag `v1.0.1` |
| `rpi-mcp-adapter` | 0.2.17 | crates.io |
| `rpi-mcp-server` | 0.1.10 | crates.io |
| `rpi-orchestrator` | 0.1.21 | crates.io |
| `rpi-run-stats` | 0.1.10 | crates.io |
| `rpi-subagents` | 0.1.21 | crates.io |

The flake exposes `x86_64-linux` and `aarch64-linux` outputs. Builds and the
offline plugin smoke test were verified on `x86_64-linux`. The `aarch64-linux`
outputs were checked by evaluation. All five extensions are installed
independently of the CLI. Run stats displays live runtime token, latency, tool,
and cost metrics. The MCP adapter lets rpi use MCP servers over stdio and
Streamable HTTP, while the MCP server exposes rpi agent capabilities as an MCP
server. Orchestrator launches subprocesses and accepts per-task provider and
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

Build any native extension separately.

```sh
nix build .#rpi-mcp-adapter -L -o result-mcp-adapter
nix build .#rpi-mcp-server -L -o result-mcp-server
nix build .#rpi-orchestrator -L -o result-orchestrator
nix build .#rpi-run-stats -L -o result-run-stats
nix build .#rpi-subagents -L -o result-subagents
```

Each extension installs a shared library under `lib/`. Pass the library
directory to `rpi --extensions-dir` to load an extension. Repeat the flag to
load more than one.

```sh
nix run .#rpi -- --extensions-dir "$PWD/result-mcp-adapter/lib"
```

## Use from another flake

Add `rpi-nix` to your flake inputs.

```nix
inputs.rpi-nix.url = "github:AleAndForCode/rpi-nix";
```

Use `inputs.rpi-nix.packages.${system}.rpi` to consume the package with this
flake's pinned toolchain. To expose the packages as `pkgs.rpi`,
`pkgs.rpi-mcp-adapter`, `pkgs.rpi-mcp-server`, `pkgs.rpi-orchestrator`,
`pkgs.rpi-run-stats`, and `pkgs.rpi-subagents`, apply the overlay. It uses the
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

  home.file.".rpi/agent/extensions/librpi_mcp_adapter.so".source =
    "${pkgs.rpi-mcp-adapter}/lib/librpi_mcp_adapter.so";

  home.file.".rpi/agent/extensions/librpi_mcp_server.so".source =
    "${pkgs.rpi-mcp-server}/lib/librpi_mcp_server.so";

  home.file.".rpi/agent/extensions/librpi_orchestrator.so".source =
    "${pkgs.rpi-orchestrator}/lib/librpi_orchestrator.so";

  home.file.".rpi/agent/extensions/librpi_run_stats.so".source =
    "${pkgs.rpi-run-stats}/lib/librpi_run_stats.so";
}
```

The MCP adapter reads server definitions from a project file such as
`.rpi/mcp.json`:

```json
{
  "mcpServers": {
    "local": {
      "command": "my-mcp-server",
      "args": ["--stdio"]
    },
    "remote": {
      "url": "http://127.0.0.1:8931/mcp"
    }
  }
}
```

It supports MCP servers over stdio and Streamable HTTP, but not legacy HTTP+SSE
endpoints. Stdio servers must be available in the runtime `PATH` or referenced
by an absolute path.

The MCP adapter and MCP server serve opposite directions. The adapter connects
rpi to external MCP servers. Loading `rpi-mcp-server` enables `rpi --mcp`, which
exposes rpi's agent capabilities over MCP stdio. The MCP server starts a native
`rpi --mode rpc` child, so a compatible `rpi` executable must be available in
`PATH` or through `RPI_BIN`.

Run stats adds a live runtime monitor. Use `/stats on` to show it or F8 to
toggle it.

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
nix develop -c bash scripts/update.sh rpi 1.0.1
```

Use `rpi-mcp-adapter`, `rpi-mcp-server`, `rpi-orchestrator`, `rpi-run-stats`, or
`rpi-subagents` in the same commands to update an extension. The updater
evaluates the checkout on each pass so Cargo dependency hashing picks up any
change to the source hash.

## References

- [rpi 1.0.1 release](https://github.com/bigfish1913/pi-rust/releases/tag/v1.0.1)
- [MCP adapter crate](https://crates.io/crates/rpi-mcp-adapter)
- [MCP server crate](https://crates.io/crates/rpi-mcp-server)
- [Orchestrator documentation](https://docs.rs/rpi-orchestrator/0.1.21/rpi_orchestrator/)
- [Run stats crate](https://crates.io/crates/rpi-run-stats)
- [Subagents crate](https://crates.io/crates/rpi-subagents)
- [Rust packaging in nixpkgs](https://nixos.org/manual/nixpkgs/unstable/#compiling-rust-applications-with-cargo)
- [nix-update](https://github.com/Mic92/nix-update)
