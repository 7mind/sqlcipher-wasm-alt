# Playwright + Nix Setup - Summary

## ✅ Problem Solved

Playwright browsers now work correctly in NixOS by using an FHS (Filesystem Hierarchy Standard) environment that provides all necessary system libraries.

## 📁 Files Created/Modified

1. **`flake.nix`** - Updated with FHS environment
   - Default shell: Building and development
   - Playwright shell: FHS environment with all browser dependencies

2. **`run-playwright.sh`** - Wrapper script for running tests in FHS

3. **`package.json`** - Updated test scripts to use FHS wrapper

4. **Documentation:**
   - `NIX_PLAYWRIGHT_SETUP.md` - Complete Nix+Playwright guide
   - `PLAYWRIGHT_QUICKSTART.md` - Updated for Nix
   - `TESTING.md` - Updated for Nix environment

## 🚀 Quick Start

### One-Time Setup

```bash
# 1. Install browsers in FHS environment
nix develop .#playwright --command npx playwright install chromium firefox

# 2. Install npm dependencies
npm install

# 3. Build WASM module
npm run build
```

### Running Tests

```bash
# All these automatically use the FHS environment:
npm run test:e2e        # Run all tests
npm run test:e2e:ui     # Interactive UI mode
npm run test:e2e:debug  # Debug mode
```

## 🔧 How It Works

### Two Nix Environments

**1. Default (`nix develop`)**
- For building: emscripten, OpenSSL, SQLCipher
- For development: git, editors, tools
- Does NOT include Playwright browser dependencies

**2. Playwright (`nix develop .#playwright`)**
- FHS environment with all system libraries
- Includes: libX11, cairo, nss, gtk3, etc.
- Only for running Playwright tests

### Automatic Wrapper

When you run `npm run test:e2e`, it:
1. Enters FHS environment (`nix develop .#playwright`)
2. Sets `PLAYWRIGHT_BROWSERS_PATH`
3. Runs Playwright tests
4. Exits FHS environment

### Manual Usage

You can also manually enter the FHS environment:

```bash
# Enter FHS shell
nix develop .#playwright

# Now you're in FHS environment with all libraries
npx playwright test
npx playwright test --ui
npx playwright install chromium

# Exit when done
exit
```

## 📊 Available Commands

| Command | Description |
|---------|-------------|
| `npm run test:e2e` | Run all Playwright tests |
| `npm run test:e2e:ui` | Interactive UI mode |
| `npm run test:e2e:debug` | Debug mode |
| `npm run test:e2e:report` | View HTML report |
| `nix develop .#playwright` | Enter FHS shell manually |

## 🎯 What's Tested

The test suite (`tests/sqlcipher.spec.ts`) includes:

✅ WASM module loading
✅ Database decryption
✅ SQL query execution
✅ UI functionality
✅ Error handling
✅ Network requests
✅ Custom queries

**Total:** 12 tests

## 🐛 Troubleshooting

### "Host system is missing dependencies"

**Before fix:**
```
╔══════════════════════════════════════════════════╗
║ Host system is missing dependencies...           ║
║ libglib-2.0.so.0, libnss3.so, libX11.so.6, etc. ║
╚══════════════════════════════════════════════════╝
```

**After fix:**
```bash
npm run test:e2e  # Works! Uses FHS environment
```

### Browsers not installed

```bash
nix develop .#playwright --command npx playwright install chromium firefox
```

### Manual FHS shell

```bash
nix develop .#playwright
# You're now in FHS environment
```

## 📦 Directory Structure

```
~/.cache/ms-playwright/    # Browsers installed here
  ├── chromium-1234/
  └── firefox-5678/

Project root:
  ├── flake.nix             # Defines both environments
  ├── run-playwright.sh     # FHS wrapper
  ├── playwright.config.ts  # Playwright config
  ├── tests/
  │   └── sqlcipher.spec.ts # Tests
  └── package.json          # npm scripts
```

## 🔄 CI/CD

GitHub Actions doesn't need FHS (containers have all libraries):

```yaml
- name: Install Playwright
  run: |
    npm install -D @playwright/test
    npx playwright install chromium firefox

- name: Run Browser Tests
  run: npx playwright test
```

The FHS environment is **only needed for local Nix development**.

## 📚 Documentation

- **`NIX_PLAYWRIGHT_SETUP.md`** - Complete guide with explanations
- **`PLAYWRIGHT_QUICKSTART.md`** - Quick reference
- **`TESTING.md`** - Full testing documentation

## ✨ Benefits

✅ **Reproducible** - Everyone gets the same environment
✅ **Isolated** - Doesn't pollute your system
✅ **Declarative** - All in `flake.nix`
✅ **Easy** - Just run `npm run test:e2e`
✅ **CI-ready** - Works in GitHub Actions

## 🎉 Summary

You can now run Playwright tests in NixOS without any "missing dependencies" warnings. The FHS environment provides all necessary system libraries, and the wrapper script makes it transparent - just run `npm run test:e2e`!
