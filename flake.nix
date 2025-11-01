{
  description = "SQLCipher WebAssembly build environment";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    flake-utils.url = "github:numtide/flake-utils";
  };

  outputs = { self, nixpkgs, flake-utils }:
    flake-utils.lib.eachDefaultSystem (system:
      let
        pkgs = nixpkgs.legacyPackages.${system};
      in
      {
        devShells.default = pkgs.mkShell {
          buildInputs = with pkgs; [
            # Emscripten for WebAssembly compilation
            emscripten

            # Build tools
            cmake
            gnumake
            pkg-config

            # Source code management
            git

            # TCL for SQLite/SQLCipher build
            tcl

            # Python for build scripts
            python3

            # Text processing
            perl

            # For testing
            nodejs

            # OpenSSL for native builds
            openssl
            openssl.dev
          ];

          shellHook = ''
            echo "SQLCipher WebAssembly build environment loaded"
            echo "Emscripten version: $(emcc --version | head -n1)"
          '';
        };
      }
    );
}
