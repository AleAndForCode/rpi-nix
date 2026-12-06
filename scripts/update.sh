#!/usr/bin/env bash
set -euo pipefail

# Run from the development shell. The default refreshes hashes at the pinned version.
cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.."

if (( $# < 1 || $# > 2 )); then
  echo "Usage: $0 {rpi|rpi-mcp-adapter|rpi-mcp-server|rpi-orchestrator|rpi-run-stats|rpi-subagents} [skip|stable|VERSION]" >&2
  exit 2
fi

package=$1
version=${2:-skip}
case "$package" in
  rpi|rpi-mcp-adapter|rpi-mcp-server|rpi-orchestrator|rpi-run-stats|rpi-subagents) ;;
  *) echo "Unknown package: $package" >&2; exit 2 ;;
esac

exec nix-update --file scripts/packages.nix --version="$version" \
  --override-filename "pkgs/by-name/rp/$package/package.nix" "$package"
