# Testing Guide

## Running Playwright Tests Locally

### First Time Setup

1. **Enter Nix environment:**
   ```bash
   direnv allow
   # or
   nix develop
   ```

2. **Install npm dependencies:**
   ```bash
   npm install
   ```

3. **Install Playwright browsers (in FHS environment):**
   ```bash
   nix develop .#playwright --command npx playwright install chromium firefox
   ```

4. **Build the WASM module:**
   ```bash
   npm run build
   ```

### Why FHS Environment?

Playwright browsers require system libraries that aren't available in the standard Nix environment. We use an FHS (Filesystem Hierarchy Standard) environment that provides these libraries.

### Running Tests

**Run all tests (headless):**
```bash
npm run test:e2e
```

**Run with UI (interactive):**
```bash
npm run test:e2e:ui
```

**Debug mode (step through tests):**
```bash
npm run test:e2e:debug
```

**Run specific browser:**
```bash
npx playwright test --project=chromium
npx playwright test --project=firefox
```

**Run specific test file:**
```bash
npx playwright test tests/sqlcipher.spec.ts
```

**View test report:**
```bash
npm run test:e2e:report
```

## Test Structure

```
tests/
└── sqlcipher.spec.ts    # Main test suite
```

### Test Coverage

The test suite covers:

✅ **Module Loading**
- WASM module initialization
- JavaScript loader
- WASM file download

✅ **Database Operations**
- Base64 database loading
- Decryption with password
- SQL query execution

✅ **UI Functionality**
- Page rendering
- Button states
- Status messages
- Result display

✅ **Data Verification**
- Query results (3 users)
- User names and emails
- Custom query filtering

✅ **Error Handling**
- Disabled states
- Loading states
- Error messages

## Writing New Tests

Create a new test file in `tests/`:

```typescript
import { test, expect } from '@playwright/test';

test('my new test', async ({ page }) => {
  await page.goto('/');

  // Your test code here
  await expect(page.locator('#element')).toBeVisible();
});
```

## Configuration

Playwright configuration is in `playwright.config.ts`:

- **Test directory:** `./tests`
- **Base URL:** `http://localhost:8000`
- **Auto-start server:** Yes (Python HTTP server)
- **Browsers:** Chromium, Firefox

### Modify Configuration

Edit `playwright.config.ts` to:
- Add more browsers (WebKit/Safari)
- Change timeout settings
- Adjust retry behavior
- Configure screenshots/videos

## CI/CD Integration

Tests run automatically in GitHub Actions:

```yaml
- name: Install Playwright
  run: |
    npm install -D @playwright/test
    npx playwright install ${{ matrix.browser }}

- name: Run Browser Tests
  run: npx playwright test --project=${{ matrix.browser }}
```

## Debugging Tests

### Visual Debugging

```bash
# Run with UI mode
npm run test:e2e:ui
```

### Step-through Debugging

```bash
# Run in debug mode
npm run test:e2e:debug
```

### Screenshots on Failure

Tests automatically capture screenshots on failure in `test-results/`.

### Trace Viewer

View execution traces:
```bash
npx playwright show-trace test-results/trace.zip
```

## Common Issues

### Port 8000 Already in Use

Change port in `playwright.config.ts`:
```typescript
webServer: {
  command: 'cd www && python3 -m http.server 8001',
  url: 'http://localhost:8001',
}
```

### WASM Module Not Found

Ensure you've built the module:
```bash
npm run build
```

Check that `www/sqlcipher.wasm` exists.

### Browser Not Installed

Install missing browsers:
```bash
npx playwright install chromium firefox webkit
```

### Tests Timeout

Increase timeout in test file:
```typescript
test('my test', async ({ page }) => {
  // Set timeout for this test
  test.setTimeout(30000); // 30 seconds

  await expect(page.locator('#status')).toContainText('success', {
    timeout: 15000 // 15 seconds for this specific assertion
  });
});
```

## Test Patterns

### Wait for WASM Module

```typescript
await expect(page.locator('#status')).toContainText(
  'WebAssembly module loaded successfully',
  { timeout: 10000 }
);
```

### Click and Wait for Results

```typescript
await page.click('#loadBtn');
await expect(page.locator('#results')).toContainText('Query Results');
```

### Check Network Requests

```typescript
const wasmRequest = page.waitForResponse(response =>
  response.url().includes('sqlcipher.wasm')
);
await page.goto('/');
const response = await wasmRequest;
expect(response.status()).toBe(200);
```

### Mock User Input

```typescript
await page.evaluate(() => {
  window.prompt = () => 'SELECT * FROM users';
});
await page.click('#queryBtn');
```

## Performance Testing

Monitor bundle loading:

```typescript
test('should load quickly', async ({ page }) => {
  const start = Date.now();
  await page.goto('/');
  await expect(page.locator('#status')).toContainText('loaded');
  const duration = Date.now() - start;

  expect(duration).toBeLessThan(5000); // 5 seconds
});
```

## Running Tests in Different Environments

### Local Development

```bash
npm run test:e2e:ui
```

### CI (GitHub Actions)

Runs automatically on push/PR to main branch.

### Docker

```bash
docker run -v $(pwd):/work -w /work mcr.microsoft.com/playwright:latest \
  npx playwright test
```

## Test Reports

After running tests, view the HTML report:

```bash
npx playwright show-report
```

Reports are saved in `playwright-report/`.

## Coverage

To see what's being tested:

```bash
# Run tests with coverage
npx playwright test --reporter=html

# View report
npx playwright show-report
```

## Best Practices

1. **Always wait for WASM module** before interacting with database
2. **Use specific selectors** (IDs preferred over classes)
3. **Set appropriate timeouts** for async operations
4. **Clean up after tests** if creating persistent state
5. **Use descriptive test names** that explain what's being tested
6. **Group related tests** with `test.describe()`
7. **Don't test implementation details** - focus on user behavior

## Resources

- [Playwright Documentation](https://playwright.dev/)
- [Best Practices](https://playwright.dev/docs/best-practices)
- [Debugging Guide](https://playwright.dev/docs/debug)
- [API Reference](https://playwright.dev/docs/api/class-test)
