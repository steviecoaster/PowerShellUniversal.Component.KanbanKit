const { test, expect } = require('@playwright/test');
const fs = require('node:fs');
const path = require('node:path');

test.use({ ignoreHTTPSErrors: true });
test('real PSU edit and lazy-loading endpoints with a browser-only rebuilt component', async ({ page }) => {
    test.skip(!process.env.PSU_TEST_URL, 'Set PSU_TEST_URL to an existing PSU app with OnChange and OnLoadMore.');
    const errors = [];
    page.on('pageerror', error => errors.push(error.message));
    await page.goto(process.env.PSU_TEST_URL);
    await page.locator('.ukk').first().waitFor();
    const found = await page.evaluate(() => {
        const element = document.querySelector('.ukk');
        let fiber = element[Object.keys(element).find(name => name.startsWith('__reactFiber'))];
        while (fiber) {
            const props = fiber.memoizedProps;
            if (props?.data?.root && props.onChange?.endpoint && props.onLoadMore?.endpoint) {
                globalThis.parityEndpointProps = props;
                return true;
            }
            fiber = fiber.return;
        }
        return false;
    });
    expect(found, 'The live app must expose real PSU endpoints, not a simulated bridge.').toBe(true);
    const publicPath = path.join(__dirname, '../public');
    const bundle = fs.readdirSync(publicPath).find(name => /^index\..*\.bundle\.js$/.test(name));
    await page.evaluate(() => {
        globalThis.parityOriginalRegister = UniversalDashboard.register;
        UniversalDashboard.register = (type, component) => {
            if (type === 'ud-kanbankit') globalThis.parityComponent = component;
            else parityOriginalRegister(type, component);
        };
    });
    await page.addScriptTag({ path: path.join(publicPath, bundle) });
    await page.evaluate(() => {
        UniversalDashboard.register = parityOriginalRegister;
        const host = document.createElement('div'); host.id = 'parity-host';
        host.style.cssText = 'position:fixed;inset:0;z-index:1400;background:white;';
        document.body.appendChild(host);
        reactdom.createRoot(host).render(react.createElement(parityComponent, {
            ...parityEndpointProps, id: 'parity-live-test', height: '100%', preset: 'InfiniteScroll',
            data: { root: { children: ['backlog'] }, backlog: { title: 'Live test', children: ['backlog-1'], totalChildrenCount: 80 },
                'backlog-1': { title: 'Live initial task' } }
        }));
    });
    const host = page.locator('#parity-host');
    await expect(host.getByText('Loaded task 2', { exact: true })).toBeVisible({ timeout: 15000 });
    const responsePromise = page.waitForResponse(response => response.url().includes('OnChange') && response.request().method() === 'POST');
    await host.getByRole('button', { name: 'Edit Live initial task', exact: true }).click();
    await host.getByRole('textbox', { name: 'Card title', exact: true }).fill('Live endpoint verified');
    await host.getByRole('button', { name: 'Save', exact: true }).click();
    expect((await responsePromise).ok()).toBe(true);
    await expect(host.getByText('Live endpoint verified', { exact: true })).toBeVisible();
    await expect(page.getByText('Board action: edit', { exact: true })).toBeVisible();
    expect(errors).toEqual([]);
    await page.screenshot({ path: test.info().outputPath('live-psu.png') });
});