#!/usr/bin/env bash
set -euo pipefail
cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.."

if (( $# == 0 )); then
  set -- rpi rpi-mcp-adapter rpi-mcp-server rpi-orchestrator rpi-run-stats rpi-subagents
fi

status=0
for package in "$@"; do
  case "$package" in
    rpi|rpi-mcp-adapter|rpi-mcp-server|rpi-orchestrator|rpi-run-stats|rpi-subagents) ;;
    *) echo "Unknown package: $package" >&2; exit 2 ;;
  esac
  printf '\n== %s ==\n' "$package"
  nix build ".#$package" --no-link
  nix path-info -Sh ".#$package"
  closure=$(nix path-info -r ".#$package")
  # Check common interpreter/compiler package names in the runtime closure.
  # This is not a source audit and cannot detect statically embedded engines.
  if printf '%s\n' "$closure" | grep -E '/nix/store/[^/]+-(nodejs[^/]*|npm[^/]*|pnpm[^/]*|yarn[^/]*|python[23]?[^/]*|pypy[^/]*|rustc[^/]*|cargo(-[0-9][^/]*)?|quickjs[^/]*|rquickjs[^/]*)$'; then
    echo "Review the matching runtime dependencies above." >&2
    status=1
  else
    echo "No matching interpreter/compiler store paths found."
  fi
done
exit "$status"
