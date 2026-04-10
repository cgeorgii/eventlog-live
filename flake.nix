{
  description = "Stream GHC eventlog data to OpenTelemetry";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    flake-utils.url = "github:numtide/flake-utils";
    all-cabal-hashes = {
      url = "github:commercialhaskell/all-cabal-hashes/hackage";
      flake = false;
    };
  };

  outputs =
    {
      self,
      nixpkgs,
      flake-utils,
      all-cabal-hashes,
    }:
    flake-utils.lib.eachDefaultSystem (
      system:
      let
        pkgs = nixpkgs.legacyPackages.${system};

        haskellPackages = (pkgs.haskell.packages.ghc9103.override {
          inherit all-cabal-hashes;
        }).extend (import ./nix/eventlog-live-otelcol/overlay.nix pkgs);

        eventlog-live =
          haskellPackages.callCabal2nix "eventlog-live" ./eventlog-live { };

        eventlog-live-otelcol =
          haskellPackages.callCabal2nix "eventlog-live-otelcol"
            ./eventlog-live-otelcol
            { inherit eventlog-live; };
      in
      {
        packages = {
          default = eventlog-live-otelcol;
          inherit eventlog-live eventlog-live-otelcol;
        };
      }
    )
    // {
      lib.dashboards = {
        heap = ./nix/eventlog-live-otelcol/config/grafana-dashboards-eventlog-heap.json;
        threads = ./nix/eventlog-live-otelcol/config/grafana-dashboards-eventlog-threads.json;
      };
    };
}
