# Playwright Testing - Final Guide

## Quick Answer

**Just run the tests:**

```bash
npm run test:e2e
```

If you get the "missing dependencies" warning on NixOS, use one of these workarounds:

## NixOS Workarounds

### Option 1: nixGL (Recommended)

```bash
# Install nixGL (one time)
nix-env -iA nixGL.auto.nixGLDefault -f https://github.com/guibou/nixGL/archive/main.tar.gz

# Run tests
nixGL npm run test:e2e
```

### Option 2: steam-run (If you have Steam)

```bash
steam-run npm run test:e2e
```

### Option 3: Skip Local E2E Tests

```bash
# Just run build verification
npm test

# E2E tests run automatically in GitHub Actions (where they work fine)
```

## First Time Setup

```bash
# 1. Install browsers
npx playwright install chromium firefox

# 2. Build the project
npm run build

# 3. Run tests
npm run test:e2e
```

## Available Commands

```bash
npm run test:e2e           # Run all tests
npm run test:e2e:ui        # Interactive UI
npm run test:e2e:debug     # Debug mode
npm run test:e2e:report    # View HTML report
```

## Why the Warning?

Playwright browsers need system libraries (libglib, libnss, libX11, etc.) that aren't in the pure Nix environment. This is **only an issue on NixOS** - other Linux systems, macOS, and CI/CD work fine.

## CI/CD

GitHub Actions works perfectly without any special setup:

```yaml
- run: npx playwright install chromium firefox
- run: npx playwright test
```

## Bottom Line

- **On NixOS:** Use `nixGL npm run test:e2e` or `steam-run npm run test:e2e`
- **Everywhere else:** Just `npm run test:e2e`
- **In CI/CD:** Works automatically, no workarounds needed

For more details, see `PLAYWRIGHT_NIXOS_WORKAROUND.md`.
