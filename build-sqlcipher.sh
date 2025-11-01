#!/usr/bin/env bash
set -e

VENDOR_DIR="$(pwd)/vendor"
BUILD_DIR="$(pwd)/build"
SQLCIPHER_SRC="$VENDOR_DIR/sqlcipher"
OPENSSL_BUILD="$BUILD_DIR/openssl"
OUTPUT_DIR="$BUILD_DIR/sqlcipher"

echo "Building SQLCipher for WebAssembly with OpenSSL crypto..."

# Clean previous build
rm -rf "$OUTPUT_DIR"
mkdir -p "$OUTPUT_DIR"

cd "$SQLCIPHER_SRC"

# Clean any previous builds
make distclean 2>/dev/null || true
rm -f *.h *.c mkkeywordhash lemon mksourceid 2>/dev/null || true

# Configure SQLCipher with OpenSSL crypto provider using native compiler first
# This will set up the build system
./configure \
  --enable-tempstore=yes \
  --disable-tcl \
  --with-crypto-lib=none

# Now build all the necessary prerequisites with native compiler
echo "Building prerequisites with native compiler..."
make keywordhash.h opcodes.h parse.h

# Build mksourceid with native compiler and keep it
gcc -o mksourceid tool/mksourceid.c

# Clean object files but keep generated headers
find . -name "*.o" -delete 2>/dev/null || true
find . -name "*.lo" -delete 2>/dev/null || true

# Now reconfigure for Emscripten with OpenSSL
export CC=emcc
export CXX=em++
export AR=emar
export RANLIB=emranlib

# Compiler flags for WebAssembly
CFLAGS="-O3 \
  -DSQLITE_HAS_CODEC \
  -DSQLITE_TEMP_STORE=2 \
  -DSQLCIPHER_CRYPTO_OPENSSL \
  -I$OPENSSL_BUILD/include"

LDFLAGS="-L$OPENSSL_BUILD/lib"

./configure \
  --host=wasm32 \
  --enable-tempstore=yes \
  --disable-tcl \
  --enable-threadsafe=no \
  CFLAGS="$CFLAGS" \
  LDFLAGS="$LDFLAGS" \
  --with-crypto-lib=openssl

# Build SQLCipher amalgamation
echo "Building SQLCipher amalgamation..."
make sqlite3.c

# Copy the amalgamation files to output directory
cp sqlite3.c "$OUTPUT_DIR/"
cp sqlite3.h "$OUTPUT_DIR/"

echo "SQLCipher amalgamation created at $OUTPUT_DIR"
ls -lh "$OUTPUT_DIR/"
