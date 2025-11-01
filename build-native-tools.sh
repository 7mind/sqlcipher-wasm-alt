#!/usr/bin/env bash
set -e

BUILD_DIR="$(pwd)/build"
NATIVE_BUILD="$BUILD_DIR/native"
SQLCIPHER_NATIVE="$NATIVE_BUILD/sqlcipher"

echo "Building native SQLCipher and tools..."

# Create native build directory
mkdir -p "$NATIVE_BUILD"

# Get OpenSSL flags
if command -v pkg-config &> /dev/null && pkg-config --exists openssl; then
    OPENSSL_CFLAGS=$(pkg-config --cflags openssl)
    OPENSSL_LIBS=$(pkg-config --libs openssl)
    echo "Using pkg-config for OpenSSL"
else
    # Try to find OpenSSL in Nix store
    if [ -z "$OPENSSL_DEV" ]; then
        OPENSSL_DEV=$(nix-build '<nixpkgs>' -A openssl.dev --no-out-link 2>/dev/null)
    fi
    if [ -z "$OPENSSL_LIB" ]; then
        OPENSSL_LIB=$(nix-build '<nixpkgs>' -A openssl.out --no-out-link 2>/dev/null)
    fi

    if [ -n "$OPENSSL_DEV" ] && [ -d "$OPENSSL_DEV" ]; then
        OPENSSL_CFLAGS="-I$OPENSSL_DEV/include"
        OPENSSL_LIBS="-L$OPENSSL_LIB/lib -lssl -lcrypto"
        echo "Using Nix OpenSSL from $OPENSSL_DEV"
    else
        OPENSSL_CFLAGS="-I/usr/include"
        OPENSSL_LIBS="-lssl -lcrypto"
        echo "Using system OpenSSL"
    fi
fi

# Build native SQLCipher with system OpenSSL
echo "Compiling native SQLCipher amalgamation..."
cd vendor/sqlcipher

# Compile sqlite3.c as a static library for native use (using system OpenSSL)
gcc -c sqlite3.c \
    -DSQLITE_HAS_CODEC \
    -DSQLITE_TEMP_STORE=2 \
    -DSQLCIPHER_CRYPTO_OPENSSL \
    $OPENSSL_CFLAGS \
    -O3 \
    -o "$NATIVE_BUILD/sqlite3.o"

# Create static library
ar rcs "$NATIVE_BUILD/libsqlcipher.a" "$NATIVE_BUILD/sqlite3.o"

cd ../..

echo "Building create_db native executable..."
# Use system OpenSSL for native executable
g++ src/create_db.cpp \
    -I build/sqlcipher \
    -L "$NATIVE_BUILD" \
    -lsqlcipher \
    $OPENSSL_LIBS \
    -lpthread \
    -ldl \
    -o "$NATIVE_BUILD/create_db"

echo "Native tools built successfully!"
echo "Running create_db to generate encrypted database..."
"$NATIVE_BUILD/create_db"

echo "Done!"
