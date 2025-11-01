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
            nodePackages.npm

            # OpenSSL for native builds
            openssl
            openssl.dev
          ];

          shellHook = ''
            echo "SQLCipher WebAssembly build environment loaded"
            echo "Emscripten version: $(emcc --version | head -n1)"
            echo ""
            echo "For Playwright tests, use: npm run test:e2e"
          '';
        };

        # FHS environment for Playwright with all browser dependencies
        devShells.playwright = (pkgs.buildFHSEnv {
          name = "playwright-fhs";
          targetPkgs = pkgs: with pkgs; [
            # Node.js and tools
            nodejs
            nodePackages.npm
            python3

            # Playwright browser dependencies
            alsa-lib
            at-spi2-atk
            at-spi2-core
            atk
            cairo
            cups
            dbus
            expat
            glib
            gtk3
            libdrm
            libxkbcommon
            mesa
            nspr
            nss
            pango
            udev
            xorg.libX11
            xorg.libXcomposite
            xorg.libXdamage
            xorg.libXext
            xorg.libXfixes
            xorg.libXrandr
            xorg.libxcb

            # Additional dependencies
            fontconfig
            freetype
            stdenv.cc.cc.lib
          ];

          runScript = "bash";

          profile = ''
            export PLAYWRIGHT_BROWSERS_PATH=$HOME/.cache/ms-playwright
          '';
        }).env;
      }
    );
}
