#!/usr/bin/env bash
set -e

BUILD_DIR="$(pwd)/build"
SQLCIPHER_DIR="$BUILD_DIR/sqlcipher"
OPENSSL_DIR="$BUILD_DIR/openssl"
OUTPUT_DIR="$(pwd)/www"
TEMP_DIR="$BUILD_DIR/temp_wasm"

echo "Building SQLCipher WebAssembly module..."

# Make sure directories exist
mkdir -p "$OUTPUT_DIR"
mkdir -p "$TEMP_DIR"

# First, compile SQLCipher as C
echo "Compiling SQLCipher amalgamation..."
emcc -c "$SQLCIPHER_DIR/sqlite3.c" \
    -I"$SQLCIPHER_DIR" \
    -I"$OPENSSL_DIR/include" \
    -DSQLITE_HAS_CODEC \
    -DSQLITE_TEMP_STORE=2 \
    -DSQLCIPHER_CRYPTO_OPENSSL \
    -DSQLITE_OMIT_LOAD_EXTENSION \
    -DSQLITE_ENABLE_DESERIALIZE \
    -O3 \
    -o "$TEMP_DIR/sqlite3.o"

# Compile the C++ wrapper
echo "Compiling C++ wrapper..."
em++ -c src/sqlcipher_wasm.cpp \
    -I"$SQLCIPHER_DIR" \
    -I"$OPENSSL_DIR/include" \
    -DSQLITE_HAS_CODEC \
    -DSQLITE_TEMP_STORE=2 \
    -DSQLCIPHER_CRYPTO_OPENSSL \
    -O3 \
    -std=c++11 \
    -o "$TEMP_DIR/sqlcipher_wasm.o"

# Link everything together
echo "Linking WebAssembly module..."
em++ "$TEMP_DIR/sqlite3.o" \
    "$TEMP_DIR/sqlcipher_wasm.o" \
    -L"$OPENSSL_DIR/lib" \
    -lssl \
    -lcrypto \
    -O3 \
    -s WASM=1 \
    -s ALLOW_MEMORY_GROWTH=1 \
    -s MODULARIZE=1 \
    -s EXPORT_ES6=1 \
    -s EXPORT_NAME="'createSQLCipherModule'" \
    -s ENVIRONMENT='web' \
    -s FILESYSTEM=1 \
    -s EXPORTED_RUNTIME_METHODS='["ccall","cwrap","FS"]' \
    -s FORCE_FILESYSTEM=1 \
    -s INITIAL_MEMORY=33554432 \
    -s MAXIMUM_MEMORY=2147483648 \
    --bind \
    -o "$OUTPUT_DIR/sqlcipher.js"

echo "WebAssembly module built successfully!"
echo "Output: $OUTPUT_DIR/sqlcipher.js"
echo "        $OUTPUT_DIR/sqlcipher.wasm"

ls -lh "$OUTPUT_DIR"/*.{js,wasm} 2>/dev/null || true
