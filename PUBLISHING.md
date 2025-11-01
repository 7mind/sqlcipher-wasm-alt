# Publishing Guide

This guide covers publishing `@7mind.io/sqlcipher-wasm` to npm and maintaining the GitHub repository.

## Prerequisites

### npm Account Setup

1. **Create/login to npm account:**
   ```bash
   npm login
   ```

2. **Verify you're part of @7mind.io organization:**
   ```bash
   npm org ls 7mind.io
   ```

3. **If not a member, request access or create the org:**
   ```bash
   npm org create 7mind.io
   ```

### GitHub Repository Setup

1. **Create repository at:** https://github.com/7mind/sqlcipher-wasm

2. **Add secrets for CI/CD:**
   - `NPM_TOKEN`: npm access token (https://www.npmjs.com/settings/YOUR_USERNAME/tokens)
   - `CACHIX_AUTH_TOKEN`: Cachix token for Nix cache (optional but recommended)

3. **Enable GitHub Actions** in repository settings

## Pre-Publish Checklist

Before publishing a new version:

- [ ] All tests pass locally (`./test-complete.sh`)
- [ ] Browser tests work (`./serve.sh` and manual testing)
- [ ] Version number updated in `package.json`
- [ ] `CHANGELOG.md` updated with changes
- [ ] Documentation is up to date
- [ ] No uncommitted changes (`git status` is clean)
- [ ] Build artifacts are fresh (`npm run build`)

## Publishing to npm

### Automated (via GitHub Actions)

The recommended way is to use GitHub Actions:

1. **Update version in package.json:**
   ```bash
   npm version patch  # or minor, or major
   ```

2. **Update CHANGELOG.md** with release notes

3. **Commit and push:**
   ```bash
   git add package.json CHANGELOG.md
   git commit -m "chore: release v1.0.1"
   git push origin main
   ```

4. **GitHub Actions will automatically:**
   - Build the package
   - Run tests
   - Publish to npm (if version doesn't exist)
   - Create GitHub release

### Manual Publishing

If you need to publish manually:

1. **Build the package:**
   ```bash
   npm run build
   ```

2. **Verify contents:**
   ```bash
   npm pack --dry-run
   ```

   Should include:
   - `dist/sqlcipher.js`
   - `dist/sqlcipher.wasm`
   - `dist/sqlcipher.d.ts`
   - `package.json`
   - `README.md` (npm version)
   - `LICENSE`

3. **Test the package locally:**
   ```bash
   npm pack
   # Creates @7mind.io-sqlcipher-wasm-1.0.0.tgz

   # In another project:
   npm install /path/to/@7mind.io-sqlcipher-wasm-1.0.0.tgz
   ```

4. **Publish to npm:**
   ```bash
   npm publish --access public
   ```

5. **Verify publication:**
   ```bash
   npm view @7mind.io/sqlcipher-wasm
   ```

## Version Management

We follow [Semantic Versioning](https://semver.org/):

- **MAJOR** (1.0.0 -> 2.0.0): Breaking API changes
- **MINOR** (1.0.0 -> 1.1.0): New features, backward compatible
- **PATCH** (1.0.0 -> 1.0.1): Bug fixes, backward compatible

### Version Bump Commands

```bash
# Patch release (bug fixes)
npm version patch -m "chore: release v%s"

# Minor release (new features)
npm version minor -m "chore: release v%s"

# Major release (breaking changes)
npm version major -m "chore: release v%s"
```

## GitHub Releases

### Automated

GitHub Actions creates releases automatically when publishing.

### Manual Release

1. **Go to:** https://github.com/7mind/sqlcipher-wasm/releases/new

2. **Fill in:**
   - Tag: `v1.0.0` (must match package.json version)
   - Title: `Release v1.0.0`
   - Description: Copy from CHANGELOG.md

3. **Attach artifacts** (optional):
   - `sqlcipher.wasm`
   - `sqlcipher.js`

## Post-Publish Tasks

After publishing a new version:

1. **Verify on npm:**
   ```bash
   npm view @7mind.io/sqlcipher-wasm
   ```

2. **Test installation:**
   ```bash
   npm install @7mind.io/sqlcipher-wasm
   ```

3. **Update documentation** if needed

4. **Announce release:**
   - GitHub Discussions
   - Twitter/Social media
   - Email to users (if applicable)

## Troubleshooting

### "You do not have permission to publish"

- Verify you're logged in: `npm whoami`
- Check organization membership: `npm org ls 7mind.io`
- Ensure package name is correct: `@7mind.io/sqlcipher-wasm`

### "Version already exists"

- Check current version: `npm view @7mind.io/sqlcipher-wasm version`
- Bump version: `npm version patch`
- Cannot unpublish versions (npm policy)

### Build fails in CI

- Check GitHub Actions logs
- Ensure Nix environment works locally: `nix develop --command npm run build`
- Verify all dependencies are in flake.nix

### Package size too large

Current package (~2.6 MB) is acceptable for WebAssembly.

To check:
```bash
npm pack
tar -tzf @7mind.io-sqlcipher-wasm-*.tgz | head -20
```

## Beta/Alpha Releases

For pre-release versions:

```bash
# Update version
npm version prerelease --preid=beta
# Results in: 1.0.0-beta.0

# Publish with tag
npm publish --tag beta --access public

# Users install with:
npm install @7mind.io/sqlcipher-wasm@beta
```

## Rollback

If you need to rollback:

1. **Deprecate bad version:**
   ```bash
   npm deprecate @7mind.io/sqlcipher-wasm@1.0.1 "This version has issues, please use 1.0.0"
   ```

2. **Publish fixed version:**
   ```bash
   npm version patch
   npm publish --access public
   ```

Note: You cannot unpublish after 72 hours.

## Maintenance

### Regular Tasks

- **Weekly:** Check for dependency updates
- **Monthly:** Review and close old issues
- **Quarterly:** Update dependencies (OpenSSL, SQLCipher)

### Security Updates

If a security issue is found:

1. **Fix immediately** in a private branch
2. **Publish patch** ASAP
3. **Create security advisory** on GitHub
4. **Notify users** via npm deprecation message if needed

## Package.json Fields

Key fields for npm publishing:

```json
{
  "name": "@7mind.io/sqlcipher-wasm",
  "version": "1.0.0",
  "main": "dist/sqlcipher.js",
  "types": "dist/sqlcipher.d.ts",
  "files": ["dist/", "README.md", "LICENSE"],
  "publishConfig": {
    "access": "public"
  }
}
```

## Documentation Updates

When publishing, ensure:

- [ ] README.npm.md is copied to README.md for npm
- [ ] API changes reflected in TypeScript definitions
- [ ] Examples are tested and working
- [ ] CHANGELOG.md is complete

## Contact

For publishing issues:
- Email: devops@7mind.io
- GitHub: @7mind/maintainers
