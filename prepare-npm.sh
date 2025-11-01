#!/usr/bin/env bash
set -e

echo "======================================"
echo "Preparing package for npm publication"
echo "======================================"
echo ""

# Check if dist/ exists and has files
if [ ! -f "dist/sqlcipher.wasm" ] || [ ! -f "dist/sqlcipher.js" ]; then
    echo "Error: WASM module not found in dist/"
    echo "Run: npm run build"
    exit 1
fi

# Check if TypeScript definitions exist
if [ ! -f "dist/sqlcipher.d.ts" ]; then
    echo "Warning: TypeScript definitions not found"
    echo "Creating placeholder..."
    touch dist/sqlcipher.d.ts
fi

# Copy npm README (different from development README)
echo "Step 1: Preparing README for npm..."
if [ -f "README.npm.md" ]; then
    cp README.npm.md README.md.npm-temp
    echo "✓ Using README.npm.md"
else
    echo "Warning: README.npm.md not found, using README.md"
fi

# Verify package.json
echo ""
echo "Step 2: Verifying package.json..."
node -e "
const pkg = require('./package.json');
if (!pkg.name.startsWith('@7mind.io/')) {
    console.error('Error: Package name must start with @7mind.io/');
    process.exit(1);
}
if (!pkg.version.match(/^\d+\.\d+\.\d+/)) {
    console.error('Error: Invalid version format');
    process.exit(1);
}
if (!pkg.files || !pkg.files.includes('dist/sqlcipher.js')) {
    console.error('Error: package.json files array missing required files');
    process.exit(1);
}
console.log('✓ Package name:', pkg.name);
console.log('✓ Version:', pkg.version);
console.log('✓ License:', pkg.license);
"

# Calculate sizes
echo ""
echo "Step 3: Analyzing bundle sizes..."
WASM_SIZE=$(ls -lh dist/sqlcipher.wasm | awk '{print $5}')
JS_SIZE=$(ls -lh dist/sqlcipher.js | awk '{print $5}')
WASM_GZIP=$(gzip -c dist/sqlcipher.wasm | wc -c | awk '{printf "%.1f KB", $1/1024}')
JS_GZIP=$(gzip -c dist/sqlcipher.js | wc -c | awk '{printf "%.1f KB", $1/1024}')

echo "  WASM: $WASM_SIZE (gzipped: $WASM_GZIP)"
echo "  JS:   $JS_SIZE (gzipped: $JS_GZIP)"

# Show what will be published
echo ""
echo "Step 4: Files to be published:"
npm pack --dry-run 2>&1 | grep -E '^\s+\d+\.\d+\s+[kM]?B' | head -20

# Verify no node_modules will be included
if npm pack --dry-run 2>&1 | grep -q node_modules; then
    echo ""
    echo "⚠️  Warning: node_modules will be included!"
    echo "   Check .npmignore"
fi

echo ""
echo "======================================"
echo "✓ Package ready for publication"
echo "======================================"
echo ""
echo "Next steps:"
echo "  1. Review the changes: npm pack --dry-run"
echo "  2. Test locally: npm pack && npm install ./@7mind.io-sqlcipher-wasm-*.tgz"
echo "  3. Publish: npm publish --access public"
echo ""
echo "Or use automated publishing:"
echo "  git add . && git commit -m 'chore: prepare v1.0.0'"
echo "  git push origin main"
echo ""
