#!/usr/bin/env bash
set -e

# Simple approach: Just run playwright and let Nix install the dependencies
# The FHS environment is too heavy for quick testing

echo "Running Playwright tests..."
echo ""

# Let Playwright install its own browsers if needed
export PLAYWRIGHT_BROWSERS_PATH="$HOME/.cache/ms-playwright"

# Run the tests
npx playwright test "$@"
