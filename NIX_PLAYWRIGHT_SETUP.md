# Playwright with Nix - Complete Setup Guide

## The Problem

Playwright browsers need system libraries (like `libglib`, `libnss`, `libX11`, etc.) that aren't available in the standard Nix environment. This causes the "Host system is missing dependencies" warning.

## The Solution

We use a **FHS (Filesystem Hierarchy Standard) environment** that provides all the necessary libraries for Playwright browsers.

## Architecture

```
┌─────────────────────────────────────┐
│ Default Nix Shell                   │
│ - Build tools (emscripten, etc.)    │
│ - Development tools                 │
│ - npm, node                         │
└─────────────────────────────────────┘

┌─────────────────────────────────────┐
│ FHS Nix Shell (.#playwright)        │
│ - All browser dependencies          │
│ - System libraries (glib, X11, etc.)│
│ - Playwright execution environment  │
└─────────────────────────────────────┘
```

## First Time Setup

### 1. Install Browsers in FHS Environment

```bash
# Enter the FHS environment specifically for Playwright
nix develop .#playwright

# Inside the FHS shell, install browsers
npx playwright install chromium firefox

# Exit the FHS shell
exit
```

### 2. Verify Installation

```bash
# Back in your normal environment, check browsers are installed
ls -la ~/.cache/ms-playwright/
```

You should see directories like:
- `chromium-1234/`
- `firefox-5678/`

## Running Tests

### Option 1: Using npm Scripts (Recommended)

The npm scripts automatically use the FHS wrapper:

```bash
# Run all tests
npm run test:e2e

# Interactive UI mode
npm run test:e2e:ui

# Debug mode
npm run test:e2e:debug
```

### Option 2: Manual FHS Shell

Enter the FHS shell manually:

```bash
# Enter FHS environment
nix develop .#playwright

# Run Playwright commands directly
npx playwright test
npx playwright test --ui
npx playwright test --debug

# Exit when done
exit
```

### Option 3: One-liner

```bash
nix develop .#playwright --command npx playwright test
```

## How It Works

### The Wrapper Script

`run-playwright.sh` automatically enters the FHS environment:

```bash
#!/usr/bin/env bash
nix develop .#playwright --command bash -c "
  export PLAYWRIGHT_BROWSERS_PATH=\$HOME/.cache/ms-playwright
  npx playwright test \$@
"
```

### Flake Configuration

The `flake.nix` defines two environments:

**1. Default Environment** (for building):
```nix
devShells.default = pkgs.mkShell {
  buildInputs = [ emscripten nodejs ... ];
}
```

**2. FHS Environment** (for Playwright):
```nix
devShells.playwright = buildFHSUserEnv {
  targetPkgs = pkgs: [
    alsa-lib at-spi2-core cairo cups
    dbus glib gtk3 mesa nss pango
    xorg.libX11 xorg.libXcomposite ...
  ];
}
```

## Troubleshooting

### "Host system is missing dependencies"

**Solution:** Run tests through the FHS environment:
```bash
npm run test:e2e
# or
nix develop .#playwright --command npx playwright test
```

### Browsers not found

**Solution:** Install browsers in the FHS environment:
```bash
nix develop .#playwright --command npx playwright install chromium firefox
```

### "PLAYWRIGHT_BROWSERS_PATH not set"

**Solution:** The wrapper script sets this automatically. If running manually:
```bash
export PLAYWRIGHT_BROWSERS_PATH=$HOME/.cache/ms-playwright
```

### Tests hang on startup

**Cause:** Server might not be starting
**Solution:** Check that port 8000 is free:
```bash
lsof -i :8000
# If something is using it, kill it or change the port in playwright.config.ts
```

### Permission denied on run-playwright.sh

**Solution:** Make it executable:
```bash
chmod +x run-playwright.sh
```

## Environment Variables

The FHS environment sets these automatically:

```bash
PLAYWRIGHT_BROWSERS_PATH=$HOME/.cache/ms-playwright
PLAYWRIGHT_SKIP_BROWSER_DOWNLOAD=1
```

## CI/CD Integration

For GitHub Actions, the workflow doesn't use Nix FHS (not needed in containers):

```yaml
- name: Install Playwright
  run: |
    npm install -D @playwright/test
    npx playwright install chromium firefox
```

The FHS environment is only needed for local Nix development.

## Available Shells

```bash
# Default development shell (building, development)
nix develop

# Playwright FHS shell (running tests)
nix develop .#playwright

# Shortcut in default shell
direnv allow
playwright-fhs  # Alias to enter FHS environment
```

## Complete Workflow Example

```bash
# 1. Enter development environment
direnv allow

# 2. Install npm dependencies
npm install

# 3. Build the project
npm run build

# 4. Install browsers (one time, in FHS env)
nix develop .#playwright --command npx playwright install chromium firefox

# 5. Run tests (automatically uses FHS env)
npm run test:e2e

# 6. Or run with UI
npm run test:e2e:ui
```

## Directory Structure

```
~/.cache/ms-playwright/     # Playwright browsers
  ├── chromium-1234/
  └── firefox-5678/

/home/pavel/work/safe/drafts/sqlcjs2/
  ├── flake.nix              # Defines both environments
  ├── run-playwright.sh      # FHS wrapper script
  ├── playwright.config.ts   # Playwright config
  └── tests/
      └── sqlcipher.spec.ts  # Test files
```

## Why Not Just Install System Libraries?

In NixOS, we prefer isolated, reproducible environments. The FHS environment:

✅ **Reproducible** - Everyone gets the same libraries
✅ **Isolated** - Doesn't pollute the system
✅ **Declarative** - Defined in flake.nix
✅ **Clean** - No manual dependency management

## Quick Reference

| Task | Command |
|------|---------|
| Install browsers | `nix develop .#playwright --command npx playwright install chromium firefox` |
| Run tests | `npm run test:e2e` |
| Debug tests | `npm run test:e2e:debug` |
| UI mode | `npm run test:e2e:ui` |
| Enter FHS shell | `nix develop .#playwright` |
| Check browsers | `ls ~/.cache/ms-playwright/` |

## Resources

- [Nix FHS Environments](https://nixos.wiki/wiki/Packaging/Binaries)
- [Playwright System Requirements](https://playwright.dev/docs/intro#system-requirements)
- [NixOS Playwright](https://search.nixos.org/packages?query=playwright)

---

**Note:** This setup is specific to NixOS/Nix development. In other environments (Linux, macOS, Windows), Playwright works normally without FHS.
