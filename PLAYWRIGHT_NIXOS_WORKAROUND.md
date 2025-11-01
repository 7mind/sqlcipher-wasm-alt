# Playwright on NixOS - Practical Solutions

## The Challenge

Playwright browsers need system libraries that aren't available in pure Nix environments. The FHS environment solution works but is heavy (requires building a complete FHS userland).

## Recommended Solutions

### Option 1: Use nixGL (Easiest)

Install nixGL to wrap Playwright:

```bash
# Install nixGL (one time)
nix-env -iA nixGL.auto.nixGLDefault -f https://github.com/guibou/nixGL/archive/main.tar.gz

# Run tests with nixGL wrapper
nixGL npx playwright test
```

### Option 2: System-wide Dependencies (NixOS)

Add Playwright dependencies to your system configuration:

```nix
# /etc/nixos/configuration.nix
environment.systemPackages = with pkgs; [
  # Playwright browser dependencies
  alsa-lib at-spi2-core cairo cups dbus
  glib gtk3 mesa nspr nss pango
  xorg.libX11 xorg.libXcomposite xorg.libXdamage
  xorg.libXext xorg.libXfixes xorg.libXrandr
];
```

Then rebuild: `sudo nixos-rebuild switch`

### Option 3: Use Docker (For CI/CD)

```bash
# Run tests in Docker
docker run -v $(pwd):/work -w /work mcr.microsoft.com/playwright:latest \
  npx playwright test
```

### Option 4: Steam-run (Quick Hack)

If you have Steam installed:

```bash
steam-run npx playwright test
```

Steam provides an FHS environment that includes most needed libraries.

### Option 5: Skip Browser Tests Locally

For local development, skip E2E tests and only run them in CI:

```bash
# Local: Only run unit tests
npm test

# CI: GitHub Actions has all libraries
# (runs automatically)
```

## What We Recommend

**For Development:**
- Use Option 1 (nixGL) or Option 4 (steam-run) for quick local testing
- Or skip E2E tests locally and rely on CI

**For CI/CD:**
- Use standard Playwright (no special setup needed)
- GitHub Actions containers have all libraries

**For Production NixOS:**
- Use Option 2 (system packages) for servers running tests

## Updated Test Scripts

I've updated `package.json` with simpler scripts:

```json
{
  "scripts": {
    "test:e2e": "npx playwright test",
    "test:e2e:ui": "npx playwright test --ui",
    "test:e2e:debug": "npx playwright test --debug"
  }
}
```

## Install Browsers

```bash
# One time setup
npx playwright install chromium firefox

# Or with dependencies (requires sudo on non-NixOS)
npx playwright install --with-deps chromium firefox
```

## Running Tests

### With nixGL (Recommended)

```bash
nixGL npm run test:e2e
```

### With steam-run

```bash
steam-run npm run test:e2e
```

### In CI (GitHub Actions)

No special setup - just works:

```yaml
- run: npx playwright install chromium firefox
- run: npx playwright test
```

## Why This Approach?

The FHS environment solution is **theoretically correct** but **practically heavy**:

❌ Requires building entire FHS userland
❌ Long build times (5-10 minutes first time)
❌ Large disk usage (~2GB)

✅ nixGL is lightweight
✅ steam-run already available for gamers
✅ CI works without any special setup

## Bottom Line

**For most users:** Install nixGL and use `nixGL npm run test:e2e`

**For CI/CD:** No special setup needed (works out of the box)

**Alternative:** Run E2E tests only in CI, not locally
