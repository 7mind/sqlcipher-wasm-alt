#!/usr/bin/env bash
set -e

echo "======================================"
echo "Building sqlcipher-wasm for npm"
echo "======================================"
echo ""

# Check if we're in Nix environment
if [ -z "$IN_NIX_SHELL" ] && [ -z "$DEVSHELL" ]; then
    echo "⚠️  Warning: Not in Nix environment"
    echo "   Consider running: nix develop"
    echo ""
fi

# Create dist directory
echo "Step 1: Preparing directories..."
mkdir -p dist
echo "✓ Directories ready"
echo ""

# Build OpenSSL
echo "Step 2: Building OpenSSL for WebAssembly..."
if [ ! -f "build/openssl/lib/libcrypto.a" ]; then
    ./build-openssl.sh
else
    echo "✓ OpenSSL already built (skipping)"
fi
echo ""

# Build SQLCipher amalgamation
echo "Step 3: Building SQLCipher amalgamation..."
if [ ! -f "build/sqlcipher/sqlite3.c" ]; then
    ./build-sqlcipher.sh
else
    echo "✓ SQLCipher already built (skipping)"
fi
echo ""

# Build WASM module
echo "Step 4: Building WebAssembly module..."
./build-wasm.sh
echo ""

# Copy files to dist/
echo "Step 5: Copying files to dist/..."
cp www/sqlcipher.js dist/
cp www/sqlcipher.wasm dist/

# Verify TypeScript definitions exist
if [ ! -f "dist/sqlcipher.d.ts" ]; then
    echo "⚠️  Warning: TypeScript definitions not found at dist/sqlcipher.d.ts"
fi

echo "✓ Files copied to dist/"
echo ""

# Calculate sizes
WASM_SIZE=$(ls -lh dist/sqlcipher.wasm | awk '{print $5}')
JS_SIZE=$(ls -lh dist/sqlcipher.js | awk '{print $5}')

echo "======================================"
echo "✓ Build complete!"
echo "======================================"
echo ""
echo "Package contents:"
echo "  - sqlcipher.wasm: $WASM_SIZE"
echo "  - sqlcipher.js: $JS_SIZE"
echo "  - sqlcipher.d.ts: TypeScript definitions"
echo ""
echo "To publish to npm:"
echo "  npm publish --access public"
echo ""
