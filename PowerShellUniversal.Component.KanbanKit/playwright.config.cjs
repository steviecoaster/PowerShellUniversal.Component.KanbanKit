const { defineConfig } = require('@playwright/test');

module.exports = defineConfig({
    testDir: './tests',
    fullyParallel: false,
    workers: 1,
    use: { baseURL: 'http://127.0.0.1:5187', viewport: { width: 1280, height: 800 }, headless: true },
    webServer: { command: 'node preview.cjs', url: 'http://127.0.0.1:5187', env: { PORT: '5187' }, reuseExistingServer: false }
});