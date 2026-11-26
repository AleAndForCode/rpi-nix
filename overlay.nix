final: _prev: {
  rpi = final.callPackage ./pkgs/by-name/rp/rpi/package.nix { };
  rpi-mcp-adapter = final.callPackage ./pkgs/by-name/rp/rpi-mcp-adapter/package.nix { };
  rpi-orchestrator = final.callPackage ./pkgs/by-name/rp/rpi-orchestrator/package.nix { };
  rpi-subagents = final.callPackage ./pkgs/by-name/rp/rpi-subagents/package.nix { };
}
