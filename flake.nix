{
  description = "Source-built Bigfish rPi and native extensions, packaged for nixpkgs";

  inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";

  outputs =
    { nixpkgs, ... }:
    let
      inherit (nixpkgs) lib;
      systems = [
        "x86_64-linux"
        "aarch64-linux"
      ];
      forAllSystems = lib.genAttrs systems;
      overlay = import ./overlay.nix;
      pkgsFor = forAllSystems (
        system:
        import nixpkgs {
          inherit system;
          overlays = [ overlay ];
        }
      );
    in
    {
      overlays.default = overlay;

      packages = forAllSystems (
        system:
        let
          pkgs = pkgsFor.${system};
        in
        {
          inherit (pkgs)
            rpi
            rpi-mcp-adapter
            rpi-mcp-server
            rpi-orchestrator
            rpi-run-stats
            rpi-subagents
            ;
          default = pkgs.rpi;
        }
      );

      checks = forAllSystems (
        system:
        let
          pkgs = pkgsFor.${system};
        in
        {
          inherit (pkgs)
            rpi
            rpi-mcp-adapter
            rpi-mcp-server
            rpi-orchestrator
            rpi-run-stats
            rpi-subagents
            ;
          rpi-version = pkgs.rpi.tests.version;
        }
      );

      devShells = forAllSystems (system: {
        default = pkgsFor.${system}.mkShell {
          packages = with pkgsFor.${system}; [
            git
            nix-update
            nixfmt
            shellcheck
            binutils
          ];
        };
      });

      formatter = forAllSystems (system: pkgsFor.${system}.nixfmt);
    };
}
