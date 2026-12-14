
{
  description = "React + Rust WebAssembly development environment";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    flake-utils.url = "github:numtide/flake-utils";

    rust-overlay.url = "github:oxalica/rust-overlay";
  };

  outputs = { self, nixpkgs, flake-utils, rust-overlay }:
    flake-utils.lib.eachDefaultSystem (system:
      let
        pkgs = import nixpkgs {
          inherit system;
          overlays = [
            rust-overlay.overlays.default
          ];
        };

        rustToolchain = pkgs.rust-bin.stable.latest.default.override {
          extensions = [
            "rust-src"
            "rustfmt"
            "clippy"
          ];

          targets = [
            "wasm32-unknown-unknown"
          ];
        };

      in {
        devShells.default = pkgs.mkShell {
          packages = with pkgs; [
            # Rust
            rustToolchain
            cargo-generate

            # WebAssembly
            wasm-pack
            wasm-bindgen-cli
            binaryen
            wabt

            # JavaScript
            nodejs_22

            # Build dependencies
            pkg-config
            openssl
            clang
            lld
            gcc
            gnumake

            # Utilities
            git
            jq
          ];

          RUST_BACKTRACE = "1";

          shellHook = ''
            export PATH="$PWD/node_modules/.bin:$PATH"

            echo ""
            echo "React + Rust WebAssembly Development"
            echo "------------------------------------"
            echo "Rust:      $(rustc --version)"
            echo "Cargo:     $(cargo --version)"
            echo "Node:      $(node --version)"
            echo "npm:       $(npm --version)"
            echo "wasm-pack: $(wasm-pack --version)"
            echo "wasm2wat:  $(wasm2wat --version)"
            echo ""
          '';
        };
      }
    );
}

