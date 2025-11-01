# @7mind.io/sqlcipher-wasm

SQLCipher (encrypted SQLite) compiled to WebAssembly with OpenSSL crypto provider. Works in modern browsers without Node.js dependencies.

[![npm version](https://badge.fury.io/js/@7mind.io%2Fsqlcipher-wasm.svg)](https://www.npmjs.com/package/@7mind.io/sqlcipher-wasm)
[![License](https://img.shields.io/badge/License-BSD_3--Clause-blue.svg)](https://opensource.org/licenses/BSD-3-Clause)

## Features

- 🔒 **AES-256-CBC Encryption** via OpenSSL
- 🌐 **Pure Browser** - No Node.js APIs required
- 📦 **2.5MB Bundle** - Includes SQLCipher + OpenSSL
- 🔑 **PBKDF2 Key Derivation** with HMAC-SHA512
- 📝 **TypeScript Support** - Full type definitions included
- 🚀 **High Performance** - Near-native speed with WebAssembly

## Installation

```bash
npm install @7mind.io/sqlcipher-wasm
```

## Quick Start

```typescript
import createSQLCipherModule from '@7mind.io/sqlcipher-wasm';

// Initialize the WASM module
const Module = await createSQLCipherModule();

// Create database instance
const db = new Module.SQLCipherDB();

// Open encrypted database from base64
const base64Data = "..."; // your base64 encoded encrypted database
const password = "my_secret_password";

if (db.openFromBase64(base64Data, password)) {
  // Query the database
  const resultsJson = db.query("SELECT * FROM users");
  const results = JSON.parse(resultsJson);

  console.log(results);
  // [
  //   { id: 1, name: "Alice", email: "alice@example.com" },
  //   { id: 2, name: "Bob", email: "bob@example.com" }
  // ]
} else {
  console.error("Failed to open database:", db.getLastError());
}

// Clean up
db.delete();
```

## API Reference

### `createSQLCipherModule(options?): Promise<SQLCipherModule>`

Factory function to initialize the WebAssembly module.

**Parameters:**
- `options` (optional): Configuration options
  - `locateFile?: (path: string, prefix: string) => string` - Custom WASM file location

**Returns:** Promise that resolves to `SQLCipherModule`

### `SQLCipherDB`

Main database class for working with encrypted SQLite databases.

#### `openFromBase64(base64Data: string, password: string): boolean`

Opens an encrypted database from base64-encoded data.

**Parameters:**
- `base64Data`: Base64 encoded encrypted SQLite database
- `password`: Encryption password

**Returns:** `true` if successful, `false` otherwise

**Example:**
```typescript
const success = db.openFromBase64(base64Data, "my_password");
if (!success) {
  console.error(db.getLastError());
}
```

#### `query(sql: string): string`

Executes a SQL query and returns results as a JSON string.

**Parameters:**
- `sql`: SQL query to execute (SELECT statements only)

**Returns:** JSON string with results or error object

**Example:**
```typescript
const json = db.query("SELECT * FROM users WHERE age > 25");
const results = JSON.parse(json);

if ('error' in results) {
  console.error("Query failed:", results.error);
} else {
  results.forEach(row => {
    console.log(row.name, row.email);
  });
}
```

#### `getLastError(): string`

Returns the last error message.

**Returns:** Error message or empty string

#### `delete(): void`

Releases database resources. Always call when done.

## Creating Encrypted Databases

You can create encrypted SQLite databases using the native SQLCipher tools or our C++ utility.

### Option 1: Using SQLCipher CLI

```bash
# Install SQLCipher
brew install sqlcipher  # macOS
apt-get install sqlcipher  # Ubuntu/Debian

# Create encrypted database
sqlcipher encrypted.db
> PRAGMA key = 'your_password';
> CREATE TABLE users (id INTEGER PRIMARY KEY, name TEXT, email TEXT);
> INSERT INTO users VALUES (1, 'Alice', 'alice@example.com');
> .quit

# Convert to base64
base64 encrypted.db > encrypted_db_base64.txt
```

### Option 2: Using the Build Tools

This package includes native C++ tools for creating test databases:

```bash
git clone https://github.com/7mind/sqlcipher-wasm.git
cd sqlcipher-wasm
./build-native-tools.sh

# Creates:
# - test/encrypted.db
# - test/encrypted_db_base64.txt
```

## Complete Example

```typescript
import createSQLCipherModule from '@7mind.io/sqlcipher-wasm';

async function loadAndQueryDatabase() {
  // Initialize WASM module
  const Module = await createSQLCipherModule();

  // Fetch encrypted database
  const response = await fetch('/path/to/encrypted_db_base64.txt');
  const base64Data = await response.text();

  // Open database
  const db = new Module.SQLCipherDB();
  const password = 'my_secret_password';

  if (!db.openFromBase64(base64Data, password)) {
    throw new Error(`Failed to open: ${db.getLastError()}`);
  }

  try {
    // Query users
    const usersJson = db.query('SELECT * FROM users ORDER BY name');
    const users = JSON.parse(usersJson);

    if ('error' in users) {
      throw new Error(users.error);
    }

    console.log(`Found ${users.length} users`);
    users.forEach(user => {
      console.log(`${user.name} <${user.email}>`);
    });

    // Query with filter
    const adultsJson = db.query('SELECT * FROM users WHERE age >= 18');
    const adults = JSON.parse(adultsJson);
    console.log(`${adults.length} adults`);

  } finally {
    // Always clean up
    db.delete();
  }
}

loadAndQueryDatabase().catch(console.error);
```

## TypeScript Usage

Full TypeScript support with included definitions:

```typescript
import createSQLCipherModule, {
  SQLCipherModule,
  SQLCipherDB,
  QueryResult,
  QueryResultRow
} from '@7mind.io/sqlcipher-wasm';

async function example() {
  const Module: SQLCipherModule = await createSQLCipherModule();
  const db: SQLCipherDB = new Module.SQLCipherDB();

  // TypeScript knows the return types
  const success: boolean = db.openFromBase64(data, password);
  const results: string = db.query("SELECT * FROM users");
  const error: string = db.getLastError();
}
```

## Browser Compatibility

Requires a modern browser with:
- ✅ WebAssembly support
- ✅ ES6 modules
- ✅ Fetch API

**Tested on:**
- Chrome/Edge 90+
- Firefox 88+
- Safari 14+

## Bundle Size

| File | Size | Gzipped |
|------|------|---------|
| sqlcipher.wasm | ~2.5 MB | ~800 KB |
| sqlcipher.js | ~100 KB | ~30 KB |

**Total:** ~2.6 MB (~830 KB gzipped)

## Security Considerations

⚠️ **Important Security Notes:**

1. **Password Security**
   - Use strong, unique passwords
   - Never hardcode passwords in client code
   - Consider using key derivation from user input

2. **Transport Security**
   - Always use HTTPS in production
   - Consider additional encryption for database transport
   - Validate database integrity before decryption

3. **Client-Side Limitations**
   - Browser memory is not secure storage
   - Decrypted data exists in JavaScript memory
   - Clear sensitive data when done

4. **Query Safety**
   - Validate and sanitize all user inputs
   - Use parameterized queries when possible
   - This package currently supports SELECT only

## Technical Details

### Encryption

- **Algorithm:** AES-256-CBC
- **Key Derivation:** PBKDF2
- **Authentication:** HMAC-SHA512
- **Crypto Provider:** OpenSSL 3.0.15

### Build Information

- **SQLCipher:** v4.5.7
- **OpenSSL:** v3.0.15
- **Emscripten:** 4.0.12
- **WASM Features:**
  - Memory growth enabled
  - Virtual filesystem (MEMFS)
  - ES6 module export

## Troubleshooting

### "Failed to load WASM module"

- Ensure files are served via HTTP/HTTPS (not `file://`)
- Check CORS headers if loading from different domain
- Verify `sqlcipher.wasm` is accessible

### "Failed to open database" / "file is not a database"

- Verify the password is correct
- Check that base64 data is not corrupted
- Ensure database was created with compatible SQLCipher version

### "Module.SQLCipherDB is not a constructor"

- Wait for module initialization: `await createSQLCipherModule()`
- Check that WASM file loaded successfully

## Examples

See the [GitHub repository](https://github.com/7mind/sqlcipher-wasm) for:
- Complete browser example
- Database creation utilities
- Integration tests
- Build scripts

## Development

```bash
# Clone repository
git clone https://github.com/7mind/sqlcipher-wasm.git
cd sqlcipher-wasm

# Build (requires Nix)
nix develop
npm run build

# Test
npm test

# Serve example
npm run serve
```

## Contributing

Contributions welcome! Please see [CONTRIBUTING.md](https://github.com/7mind/sqlcipher-wasm/blob/main/CONTRIBUTING.md)

## License

BSD 3-Clause License - see [LICENSE](https://github.com/7mind/sqlcipher-wasm/blob/main/LICENSE)

### Third-Party Licenses

- **SQLCipher:** BSD-style license
- **OpenSSL:** Apache License 2.0
- **Emscripten:** MIT License

## Support

- 🐛 [Report Issues](https://github.com/7mind/sqlcipher-wasm/issues)
- 💬 [Discussions](https://github.com/7mind/sqlcipher-wasm/discussions)
- 📧 Contact: [7mind.io](https://7mind.io)

## Changelog

See [CHANGELOG.md](https://github.com/7mind/sqlcipher-wasm/blob/main/CHANGELOG.md) for release history.

---

Made with ❤️ by [7mind.io](https://7mind.io)
