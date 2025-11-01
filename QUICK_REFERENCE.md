# Quick Reference Card

## Essential Commands

### Building
```bash
npm run build              # Build everything
npm run build:wasm         # Build WASM only
npm test                   # Run verification tests
```

### Publishing
```bash
npm version patch          # Bump version (1.0.0 → 1.0.1)
npm publish --access public # Publish to npm
npm pack --dry-run         # Preview package contents
```

### Development
```bash
./serve.sh                 # Start dev server
nix develop                # Enter Nix shell
direnv allow               # Enable direnv
```

## File Locations

| What | Where |
|------|-------|
| Source code | `src/` |
| Build output | `dist/` |
| TypeScript defs | `dist/sqlcipher.d.ts` |
| npm config | `package.json` |
| Documentation | `README.npm.md` |
| License | `LICENSE` |

## Package Info

```json
{
  "name": "@7mind.io/sqlcipher-wasm",
  "version": "1.0.0",
  "license": "BSD-3-Clause",
  "repository": "7mind/sqlcipher-wasm"
}
```

## Quick Usage Example

```typescript
import createSQLCipherModule from '@7mind.io/sqlcipher-wasm';

// Load module
const Module = await createSQLCipherModule();
const db = new Module.SQLCipherDB();

// Open encrypted database
const success = db.openFromBase64(base64Data, "password");

// Query
const results = JSON.parse(db.query("SELECT * FROM users"));

// Cleanup
db.delete();
```

## Publishing Workflow

1. `npm version patch` - Bump version
2. Update `CHANGELOG.md`
3. `git push origin main` - Push to GitHub
4. GitHub Actions publishes automatically

## Important URLs

- **GitHub:** https://github.com/7mind/sqlcipher-wasm
- **npm:** https://www.npmjs.com/package/@7mind.io/sqlcipher-wasm
- **Issues:** https://github.com/7mind/sqlcipher-wasm/issues

## Troubleshooting

| Problem | Solution |
|---------|----------|
| Build fails | Check Nix environment: `nix develop` |
| WASM not loading | Serve via HTTP, not file:// |
| Database won't open | Verify password and base64 |
| npm publish fails | Check org membership and token |

## Support

- 📧 support@7mind.io
- 🐛 GitHub Issues
- 💬 GitHub Discussions
