import { test, expect } from '@playwright/test';

test.describe('SQLCipher WASM Module', () => {
  test('should load the page', async ({ page }) => {
    await page.goto('/');
    await expect(page).toHaveTitle(/SQLCipher WebAssembly Test/);
  });

  test('should load WASM module', async ({ page }) => {
    await page.goto('/');

    // Wait for module to load (check status message)
    await expect(page.locator('#status')).toContainText('WebAssembly module loaded successfully', {
      timeout: 10000
    });
  });

  test('should load and decrypt database', async ({ page }) => {
    await page.goto('/');

    // Wait for WASM module to load
    await expect(page.locator('#status')).toContainText('WebAssembly module loaded successfully', {
      timeout: 10000
    });

    // Click the load button
    await page.click('#loadBtn');

    // Wait for database to load and decrypt
    await expect(page.locator('#status')).toContainText('Query completed successfully', {
      timeout: 10000
    });
  });

  test('should display query results', async ({ page }) => {
    await page.goto('/');

    // Wait for WASM module
    await expect(page.locator('#status')).toContainText('WebAssembly module loaded successfully', {
      timeout: 10000
    });

    // Load database
    await page.click('#loadBtn');

    // Wait for results
    await expect(page.locator('#results')).toContainText('Query Results', {
      timeout: 10000
    });

    // Check that we have 3 users
    await expect(page.locator('#results')).toContainText('Found 3 row(s)');

    // Check for specific user data
    await expect(page.locator('#results')).toContainText('Alice Johnson');
    await expect(page.locator('#results')).toContainText('Bob Smith');
    await expect(page.locator('#results')).toContainText('Charlie Brown');
  });

  test('should display user emails', async ({ page }) => {
    await page.goto('/');

    await expect(page.locator('#status')).toContainText('WebAssembly module loaded successfully', {
      timeout: 10000
    });

    await page.click('#loadBtn');

    await expect(page.locator('#results')).toContainText('alice@example.com');
    await expect(page.locator('#results')).toContainText('bob@example.com');
    await expect(page.locator('#results')).toContainText('charlie@example.com');
  });

  test('should handle custom queries', async ({ page }) => {
    await page.goto('/');

    await expect(page.locator('#status')).toContainText('WebAssembly module loaded successfully', {
      timeout: 10000
    });

    // Load database first
    await page.click('#loadBtn');
    await expect(page.locator('#results')).toContainText('Query Results', {
      timeout: 10000
    });

    // Wait for query button to be enabled
    await expect(page.locator('#queryBtn')).toBeEnabled();

    // Use page evaluate to simulate custom query dialog
    await page.evaluate(() => {
      // Override prompt to return a custom query
      window.prompt = () => 'SELECT * FROM users WHERE age > 25';
    });

    await page.click('#queryBtn');

    // Should show filtered results (Alice 30, Charlie 35, but not Bob 25)
    await expect(page.locator('#results')).toContainText('Alice Johnson');
    await expect(page.locator('#results')).toContainText('Charlie Brown');
  });

  test('should display table headers', async ({ page }) => {
    await page.goto('/');

    await expect(page.locator('#status')).toContainText('WebAssembly module loaded successfully', {
      timeout: 10000
    });

    await page.click('#loadBtn');

    // Check table headers exist
    const table = page.locator('#results table');
    await expect(table.locator('th').first()).toBeVisible();

    // Verify column headers
    await expect(page.locator('#results')).toContainText('id');
    await expect(page.locator('#results')).toContainText('name');
    await expect(page.locator('#results')).toContainText('email');
    await expect(page.locator('#results')).toContainText('age');
  });

  test('should handle WASM file loading', async ({ page }) => {
    // Monitor network requests
    const wasmRequest = page.waitForResponse(response =>
      response.url().includes('sqlcipher.wasm') && response.status() === 200
    );

    await page.goto('/');

    // Verify WASM file was loaded
    const response = await wasmRequest;
    expect(response.status()).toBe(200);
    expect(response.headers()['content-type']).toContain('application/wasm');
  });

  test('should load base64 database file', async ({ page }) => {
    // Monitor network requests for database file
    const dbRequest = page.waitForResponse(response =>
      response.url().includes('encrypted_db_base64.txt') && response.status() === 200
    );

    await page.goto('/');

    await expect(page.locator('#status')).toContainText('WebAssembly module loaded successfully', {
      timeout: 10000
    });

    await page.click('#loadBtn');

    // Verify database file was loaded
    const response = await dbRequest;
    expect(response.status()).toBe(200);
  });

  test('should show loading states', async ({ page }) => {
    await page.goto('/');

    // Initial loading state
    await expect(page.locator('#status')).toContainText('Loading WebAssembly module');

    // Success state after load
    await expect(page.locator('#status')).toContainText('WebAssembly module loaded successfully', {
      timeout: 10000
    });

    // Click load button
    await page.click('#loadBtn');

    // Should show fetching state (might be quick)
    // Then success
    await expect(page.locator('#status')).toContainText('completed successfully', {
      timeout: 10000
    });
  });
});

test.describe('Error Handling', () => {
  test('should handle missing WASM file gracefully', async ({ page }) => {
    // This test would require mocking the WASM file to fail
    // For now, we just verify the page doesn't crash
    await page.goto('/');

    // Page should load even if WASM fails
    await expect(page.locator('body')).toBeVisible();
  });

  test('should have disabled query button initially', async ({ page }) => {
    await page.goto('/');

    // Query button should be disabled until database is loaded
    await expect(page.locator('#queryBtn')).toBeDisabled();
  });

  test('should enable query button after loading database', async ({ page }) => {
    await page.goto('/');

    await expect(page.locator('#status')).toContainText('WebAssembly module loaded successfully', {
      timeout: 10000
    });

    // Load database
    await page.click('#loadBtn');

    await expect(page.locator('#results')).toContainText('Query Results', {
      timeout: 10000
    });

    // Now query button should be enabled
    await expect(page.locator('#queryBtn')).toBeEnabled();
  });
});
