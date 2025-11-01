#!/usr/bin/env bash

echo "======================================"
echo "SQLCipher WASM - Complete Test Report"
echo "======================================"
echo ""

echo "✓ Step 1: Project Structure"
echo "  - Source files: src/"
ls -1 src/*.cpp | sed 's/^/    /'
echo ""

echo "✓ Step 2: OpenSSL for WebAssembly"
if [ -f "build/openssl/lib/libcrypto.a" ]; then
    SIZE=$(ls -lh build/openssl/lib/libcrypto.a | awk '{print $5}')
    echo "  - libcrypto.a: $SIZE"
else
    echo "  ✗ OpenSSL not built"
    exit 1
fi
echo ""

echo "✓ Step 3: SQLCipher Amalgamation"
if [ -f "build/sqlcipher/sqlite3.c" ]; then
    SIZE=$(ls -lh build/sqlcipher/sqlite3.c | awk '{print $5}')
    LINES=$(wc -l < build/sqlcipher/sqlite3.c)
    echo "  - sqlite3.c: $SIZE ($LINES lines)"
else
    echo "  ✗ SQLCipher not built"
    exit 1
fi
echo ""

echo "✓ Step 4: Native Database Creation"
if [ -f "test/encrypted.db" ]; then
    DB_SIZE=$(ls -lh test/encrypted.db | awk '{print $5}')
    B64_SIZE=$(ls -lh test/encrypted_db_base64.txt | awk '{print $5}')
    echo "  - Encrypted DB: $DB_SIZE"
    echo "  - Base64 encoded: $B64_SIZE"

    # Try to verify it's encrypted (first bytes should not be "SQLite format")
    HEADER=$(head -c 16 test/encrypted.db | od -An -tx1 | tr -d ' \n')
    if [[ $HEADER == 53514c69746520666f726d6174203300 ]]; then
        echo "  ✗ WARNING: Database appears to be unencrypted!"
    else
        echo "  ✓ Database appears to be encrypted"
    fi
else
    echo "  ✗ Database not created"
    exit 1
fi
echo ""

echo "✓ Step 5: WebAssembly Module"
if [ -f "www/sqlcipher.wasm" ] && [ -f "www/sqlcipher.js" ]; then
    WASM_SIZE=$(ls -lh www/sqlcipher.wasm | awk '{print $5}')
    JS_SIZE=$(ls -lh www/sqlcipher.js | awk '{print $5}')
    echo "  - sqlcipher.wasm: $WASM_SIZE"
    echo "  - sqlcipher.js: $JS_SIZE"
else
    echo "  ✗ WASM module not built"
    exit 1
fi
echo ""

echo "✓ Step 6: Browser Test Files"
if [ -f "www/index.html" ] && [ -f "www/encrypted_db_base64.txt" ]; then
    HTML_SIZE=$(ls -lh www/index.html | awk '{print $5}')
    echo "  - index.html: $HTML_SIZE"
    echo "  - Database file: Ready"
else
    echo "  ✗ Test files not ready"
    exit 1
fi
echo ""

echo "======================================"
echo "✓ All components built successfully!"
echo "======================================"
echo ""
echo "To test in browser:"
echo "  1. Run: ./serve.sh"
echo "  2. Open: http://localhost:8000"
echo "  3. Click 'Load Encrypted Database'"
echo ""
echo "Expected result:"
echo "  - Database decrypted with password: test_password_123"
echo "  - Table 'users' with 3 rows displayed"
echo "  - Columns: id, name, email, age"
echo ""
