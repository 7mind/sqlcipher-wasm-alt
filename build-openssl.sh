#!/usr/bin/env bash
set -e

VENDOR_DIR="$(pwd)/vendor"
BUILD_DIR="$(pwd)/build"
OPENSSL_SRC="$VENDOR_DIR/openssl"
OPENSSL_BUILD="$BUILD_DIR/openssl"

echo "Building OpenSSL for WebAssembly..."

# Clean previous build
rm -rf "$OPENSSL_BUILD"
mkdir -p "$OPENSSL_BUILD"

cd "$OPENSSL_SRC"

# Clean any previous configuration
make clean 2>/dev/null || true

# Set up Emscripten environment variables directly
export CC=emcc
export CXX=em++
export AR=emar
export RANLIB=emranlib

# Configure OpenSSL for Emscripten
# We disable asm, threads, and shared libraries for WebAssembly
./Configure \
  no-asm \
  no-threads \
  no-engine \
  no-weak-ssl-ciphers \
  no-shared \
  --prefix="$OPENSSL_BUILD" \
  --openssldir="$OPENSSL_BUILD/ssl" \
  linux-generic32

# Build OpenSSL libraries only
make -j$(nproc) build_libs

# Install to build directory
make install_dev

echo "OpenSSL built successfully at $OPENSSL_BUILD"
