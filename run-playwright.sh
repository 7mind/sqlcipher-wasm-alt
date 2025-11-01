#!/usr/bin/env bash
set -e

# Run Playwright tests in FHS environment for proper browser support
echo "Running Playwright tests in FHS environment..."
echo ""

# Enter the FHS environment and run tests
nix develop .#playwright --command bash -c "
  export PLAYWRIGHT_BROWSERS_PATH=\$HOME/.cache/ms-playwright
  npx playwright test \$@
"
