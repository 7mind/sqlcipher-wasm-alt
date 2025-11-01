# Playwright Testing - Quick Start

## Setup (One Time)

```bash
# Enter Nix environment
direnv allow

# Install npm dependencies
npm install

# Install browsers (in FHS environment)
nix develop .#playwright --command npx playwright install chromium firefox

# Build WASM module
npm run build
```

## Run Tests

```bash
# All tests (headless)
npm run test:e2e

# Interactive UI mode
npm run test:e2e:ui

# Debug mode
npm run test:e2e:debug

# Specific browser
npx playwright test --project=chromium
npx playwright test --project=firefox

# Single test file
npx playwright test tests/sqlcipher.spec.ts
```

## View Results

```bash
# Show HTML report
npm run test:e2e:report
```

## Before Testing

Make sure you've built the WASM module:

```bash
npm run build
```

## Test Files Location

```
tests/
└── sqlcipher.spec.ts
```

## What Gets Tested

- ✅ WASM module loading
- ✅ Database decryption
- ✅ SQL query execution
- ✅ UI functionality
- ✅ Error handling

## Troubleshooting

**Tests fail?**
- Run `npm run build` first
- Check that `www/sqlcipher.wasm` exists
- Make sure port 8000 is free

**Need more details?**
See `TESTING.md` for complete documentation.
