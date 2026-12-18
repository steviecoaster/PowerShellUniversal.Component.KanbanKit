const { test, expect } = require('@playwright/test');
const fs = require('node:fs');
const path = require('node:path');
const { parse } = require('@babel/parser');

const root = path.join(__dirname, '..');
const board = () => ({ root: { children: ['todo', 'done'] },
    todo: { title: 'To do', children: ['first', 'second'], totalChildrenCount: 2, totalItemsCount: 2 },
    done: { title: 'Done', children: [], totalChildrenCount: 0, totalItemsCount: 0 },
    first: { title: 'First task', content: { priority: 'high' } }, second: { title: 'Second task' } });
const mount = async (page, overrides = {}) => {
    await page.evaluate(overrides => window.renderBoard(overrides), { data: board(), ...overrides });
    await expect(page.getByText('First task', { exact: true })).toBeVisible();
};

test.beforeEach(async ({ page }) => { await page.goto('/'); });

test('every installed BoardProps property has an explicit supported mapping', () => {
    const typeSource = fs.readFileSync(path.join(root, 'node_modules/react-kanban-kit/dist/components/types.d.ts'), 'utf8');
    const typeAst = parse(typeSource, { sourceType: 'module', plugins: ['typescript'] });
    const declaration = typeAst.program.body.find(node => node.declaration?.id?.name === 'BoardProps').declaration;
    const expected = declaration.body.body.map(member => member.key.name).sort();
    const wrapper = parse(fs.readFileSync(path.join(root, 'Components/KanbanKit.jsx'), 'utf8'), { sourceType: 'module', plugins: ['jsx'] });
    const optionDeclaration = wrapper.program.body.find(node => node.declaration?.declarations?.[0]?.id?.name === 'libraryOptionNames');
    const supported = optionDeclaration.declaration.declarations[0].init.elements.map(element => element.value).sort();
    expect(supported).toEqual(expected);
});

test('inline card/column edits save and cancel without changing caller data', async ({ page }) => {
    await mount(page);
    await page.getByRole('button', { name: 'Edit First task', exact: true }).click();
    await page.getByRole('textbox', { name: 'Card title', exact: true }).fill('Edited task');
    await page.getByRole('textbox', { name: 'Card description', exact: true }).fill('Updated description');
    await page.getByRole('combobox', { name: 'Card priority', exact: true }).selectOption('urgent');
    await page.getByRole('textbox', { name: 'Card assignee', exact: true }).fill('Test User');
    await page.getByLabel('Card due date', { exact: true }).fill('2026-12-31');
    await page.getByRole('textbox', { name: 'Card category', exact: true }).fill('Engineering');
    await page.getByRole('button', { name: 'Save', exact: true }).click();
    await expect(page.getByText('Edited task', { exact: true })).toBeVisible();
    await expect(page.getByText('Updated description', { exact: true })).toBeVisible();
    await expect(page.getByText('urgent', { exact: true })).toBeVisible();
    await page.getByRole('button', { name: 'Edit To do', exact: true }).click();
    await page.getByRole('textbox', { name: 'Column title', exact: true }).fill('Not saved');
    await page.getByRole('textbox', { name: 'Column title', exact: true }).press('Escape');
    await expect(page.locator('.ukk-column-title').first()).toHaveText('To do');
    expect(await page.evaluate(() => changes.at(-1).data.first.title)).toBe('Edited task');
});

test('top and bottom card creation and column creation update all counts', async ({ page }) => {
    await mount(page);
    await page.getByRole('button', { name: 'Add card at top of To do' }).click();
    await page.getByRole('textbox', { name: 'Card title', exact: true }).fill('Top task');
    await page.getByRole('textbox', { name: 'Card description', exact: true }).fill('Top task description');
    await page.getByRole('combobox', { name: 'Card priority', exact: true }).selectOption('high');
    await page.getByRole('textbox', { name: 'Card assignee', exact: true }).fill('Top User');
    await page.getByRole('button', { name: 'Save', exact: true }).click();
    await expect(page.locator('.ukk-card-title').first()).toHaveText('Top task');
    await page.getByRole('button', { name: 'Add card', exact: true }).nth(1).click();
    await page.getByRole('textbox', { name: 'Card title', exact: true }).fill('Bottom task');
    await page.getByRole('textbox', { name: 'Card category', exact: true }).fill('Engineering');
    await page.getByRole('button', { name: 'Save', exact: true }).click();
    await page.getByRole('button', { name: 'Add column', exact: true }).click();
    await page.getByRole('textbox', { name: 'New column title' }).fill('Review');
    await page.getByRole('button', { name: 'Save', exact: true }).click();
    await expect(page.locator('.ukk-column-title')).toHaveText(['To do', 'Done', 'Review']);
    await expect(page.getByText('Top task description', { exact: true })).toBeVisible();
    await expect(page.getByText('Engineering', { exact: true })).toBeVisible();
    const data = await page.evaluate(() => changes.at(-1).data);
    expect(data.todo.totalChildrenCount).toBe(3);
    expect(data.todo.totalItemsCount).toBe(3);
    expect(data.done.totalChildrenCount).toBe(1);
    expect(data.root.children).toHaveLength(3);
});

test('ClickUp columns collapse and expand', async ({ page }) => {
    await mount(page, { preset: 'ClickUp' });
    await page.getByRole('button', { name: 'Collapse To do', exact: true }).click();
    await expect(page.locator('.ukk-collapsed')).toHaveCount(1);
    await expect(page.getByText('First task', { exact: true })).toBeHidden();
    await page.getByRole('button', { name: 'Expand To do', exact: true }).click();
    await expect(page.getByText('First task', { exact: true })).toBeVisible();
});

test('Trello and infinite-scroll card fields match demo data names', async ({ page }) => {
    const data = board();
    data.first.content = { coverImage: '/react.js', labels: [{ name: 'Demo label', color: '#bdf2cc' }],
        members: ['Alex Morgan', 'Sam Lee'], category: 'Design', categoryColor: '#16834b', assignee: 'AB', avatarColor: '#cde9ef' };
    await mount(page, { data });
    await expect(page.getByText('Demo label', { exact: true })).toBeVisible();
    await expect(page.getByTitle('Alex Morgan', { exact: true })).toHaveText('AM');
    await expect(page.locator('.ukk-cover')).toHaveAttribute('src', '/react.js');
    await expect(page.getByText('Design', { exact: true })).toBeVisible();
});

test('native card moves update parent and both count fields and emit dedicated events', async ({ page }) => {
    await mount(page, { onCardMove: { endpoint: true, name: 'cardMove' } });
    await page.locator('.rkk-card-inner').first().dragTo(page.locator('.rkk-column-content-list').nth(1), { targetPosition: { x: 100, y: 120 } });
    await expect.poll(() => page.evaluate(() => changes.filter(event => event.action === 'moveCard').length)).toBe(1);
    const data = await page.evaluate(() => changes.at(-1).data);
    expect(data.first.parentId).toBe('done');
    expect(data.todo.totalItemsCount).toBe(1);
    expect(data.done.totalChildrenCount).toBe(1);
    expect(await page.evaluate(() => events.some(event => event.name === 'cardMove'))).toBe(true);
});

test('native column reordering emits the dedicated callback', async ({ page }) => {
    await mount(page, { onColumnMove: { endpoint: true, name: 'columnMove' } });
    await page.locator('.rkk-column-wrapper > [draggable=true]').first().dragTo(page.locator('.rkk-column-outer').nth(1), { targetPosition: { x: 270, y: 30 } });
    await expect.poll(() => page.evaluate(() => events.some(event => event.name === 'columnMove'))).toBe(true);
    await expect(page.locator('.ukk-column-title')).toHaveText(['Done', 'To do']);
});

test('read-only hides mutation controls and prevents native card moves', async ({ page }) => {
    await mount(page, { viewOnly: true });
    await expect(page.locator('.ukk-edit,.ukk-add,[title="Edit column"]')).toHaveCount(0);
    await page.locator('.rkk-card-inner').first().dragTo(page.locator('.rkk-column-content-list').nth(1), { targetPosition: { x: 100, y: 120 } });
    expect(await page.evaluate(() => changes.length)).toBe(0);
});

test('initial skeleton viewport loads without needing a scroll and ignores stale pages', async ({ page }) => {
    const data = board(); data.todo.totalChildrenCount = 80;
    await mount(page, { data, preset: 'InfiniteScroll' });
    await expect.poll(() => page.evaluate(() => requests.length)).toBeGreaterThan(0);
    await expect.poll(() => page.evaluate(() => document.querySelectorAll('.ukk-card-title').length)).toBeGreaterThan(2);
    await page.evaluate(() => receiveUpdate('preview', { loadResult: { requestId: 'stale', columnId: 'todo', cards: [{ id: 'bad', title: 'Stale card' }] } }));
    await expect(page.getByText('Stale card', { exact: true })).toHaveCount(0);
});

test('all style/class hooks and custom headers, footers, wrappers, and card types render', async ({ page }) => {
    const clientScript = `return {
        rootClassName:'custom-root',rootStyle:{backgroundColor:'rgb(11, 22, 33)'},cardsGap:6,
        columnWrapperStyle:()=>({width:320}),columnWrapperClassName:()=> 'custom-wrapper',
        columnHeaderStyle:()=>({color:'rgb(1, 2, 3)'}),columnHeaderClassName:()=> 'custom-header',
        columnStyle:()=>({border:'2px solid red'}),columnClassName:()=> 'custom-column',
        columnListContentStyle:()=>({padding:3}),columnListContentClassName:()=> 'custom-list',
        cardWrapperStyle:()=>({padding:2}),cardWrapperClassName:'custom-card-wrapper',
        renderColumnHeader:column=>React.createElement('strong',null,column.title),
        renderColumnFooter:column=>React.createElement('small',null,'Footer '+column.title),
        renderColumnWrapper:(column,wrapper)=>React.createElement('div',{...wrapper,'data-column-wrapper':column.id},wrapper.children),
        renderListFooter:column=>React.createElement('div',null,'List footer '+column.title),
        allowListFooter:column=>column.id==='todo',
        renderColumnAdder:()=>React.createElement('button',null,'Custom column adder'),
        configMap:{card:{isDraggable:false,render:({data})=>React.createElement('div',{'data-custom-card':data.id},data.title)}}
    };`;
    await mount(page, { clientScript });
    await expect(page.locator('.custom-root')).toHaveCSS('background-color', 'rgb(11, 22, 33)');
    await expect(page.locator('.custom-header').first()).toHaveCSS('color', 'rgb(1, 2, 3)');
    await expect(page.locator('[data-column-wrapper=todo]')).toHaveClass(/custom-wrapper/);
    await expect(page.getByText('Footer To do', { exact: true })).toBeVisible();
    await expect(page.getByText('List footer To do', { exact: true })).toBeVisible();
    await expect(page.getByText('List footer Done', { exact: true })).toHaveCount(0);
    await expect(page.getByRole('button', { name: 'Custom column adder' })).toBeVisible();
    await expect(page.locator('[data-custom-card]')).toHaveCount(2);
});

test('client loadMore and skeleton renderer work without PSU endpoints', async ({ page }) => {
    const data = board(); data.todo.totalChildrenCount = 3;
    await mount(page, { data, onLoadMore: null, clientScript: `return {
        renderSkeletonCard:()=>React.createElement('div',null,'Custom skeleton'),
        loadMore:async columnId=>({cards:[{id:'client-card',title:'Client-loaded card'}],totalChildrenCount:3})
    };` });
    await expect(page.getByText('Client-loaded card', { exact: true })).toBeVisible();
});

test('mobile layout keeps horizontal overflow inside the board', async ({ page }) => {
    await page.setViewportSize({ width: 390, height: 844 });
    await mount(page);
    expect(await page.evaluate(() => document.documentElement.scrollWidth <= innerWidth)).toBe(true);
    const dimensions = await page.locator('.ukk-board').evaluate(element => ({ width: element.clientWidth, scroll: element.scrollWidth }));
    expect(dimensions.scroll).toBeGreaterThan(dimensions.width);
    await page.screenshot({ path: test.info().outputPath('mobile.png') });
});

test('drag previews, indicators, state hooks, and click/scroll events are callable', async ({ page }) => {
    await page.evaluate(() => { window.hooks = []; });
    await mount(page, {
        onCardClick: { endpoint: true, name: 'cardClick' }, onColumnClick: { endpoint: true, name: 'columnClick' },
        onCardDndStateChange: { endpoint: true, name: 'cardState' }, onColumnDndStateChange: { endpoint: true, name: 'columnState' },
        onScroll: { endpoint: true, name: 'scroll' },
        clientScript: `return {
            renderCardDragPreview:()=>{hooks.push('cardPreview');return React.createElement('div',null,'Card preview')},
            renderCardDragIndicator:()=>{hooks.push('cardIndicator');return React.createElement('div',null,'Card indicator')},
            renderColumnDragPreview:()=>{hooks.push('columnPreview');return React.createElement('div',null,'Column preview')},
            renderColumnDragIndicator:()=>{hooks.push('columnIndicator');return React.createElement('div',null,'Column indicator')},
            onCardDndStateChange:info=>hooks.push('card:'+info.state.type),
            onColumnDndStateChange:info=>hooks.push('column:'+info.state.type)
        };`
    });
    await page.getByText('First task', { exact: true }).click();
    await page.locator('.rkk-card-inner').first().dragTo(page.locator('.rkk-column-content-list').nth(1), { targetPosition: { x: 100, y: 120 } });
    await page.locator('.rkk-column-wrapper > [draggable=true]').first().dragTo(page.locator('.rkk-column-outer').nth(1), { targetPosition: { x: 270, y: 30 } });
    const hooks = await page.evaluate(() => hooks);
    for (const name of ['cardPreview', 'cardIndicator', 'columnPreview', 'columnIndicator', 'card:is-dragging', 'column:is-dragging']) expect(hooks).toContain(name);
    const names = await page.evaluate(() => events.map(event => event.name));
    for (const name of ['cardClick', 'columnClick', 'cardState', 'columnState']) expect(names).toContain(name);
    await page.locator('.rkk-column-content-list').first().evaluate(element => element.dispatchEvent(new Event('scroll')));
    await expect.poll(() => page.evaluate(() => events.some(event => event.name === 'scroll'))).toBe(true);
    await page.screenshot({ path: test.info().outputPath('desktop.png') });
});

test('static options preserve default cards and support normal lists and disabled controls', async ({ page }) => {
    await mount(page, { allowColumnAdder: false, allowColumnDrag: false,
        options: { virtualization: false, cardsGap: 17, configMap: { card: { isDraggable: false } },
            columnStyle: { borderWidth: '3px', borderStyle: 'solid' }, columnClassName: 'normal-column',
            columnListContentClassName: 'normal-list', allowListFooter: false } });
    await expect(page.getByText('First task', { exact: true })).toBeVisible();
    await expect(page.locator('.normal-column')).toHaveCount(2);
    await expect(page.locator('.normal-list')).toHaveCount(2);
    await expect(page.locator('.rkk-card-outer').first()).toHaveCSS('margin-bottom', '17px');
    await expect(page.locator('.rkk-generic-item-list-footer,.ukk-column-adder')).toHaveCount(0);
    await page.locator('.rkk-card-inner').first().dragTo(page.locator('.rkk-column-content-list').nth(1), { targetPosition: { x: 100, y: 120 } });
    expect(await page.evaluate(() => changes.length)).toBe(0);
});

test('invalid board data stays contained and recovers after a PSU data update', async ({ page }) => {
    await page.evaluate(() => renderBoard({ data: { root: { children: ['missing-column'] } } }));
    await expect(page.getByRole('alert')).toContainText('Invalid or duplicate column');
    await mount(page);
    await expect(page.getByRole('alert')).toHaveCount(0);
});

test('provider failures have a working retry and read-only options hide all built-ins', async ({ page }) => {
    await page.evaluate(() => {
        const original = UniversalDashboard.postWithHeaders;
        let failed = false;
        UniversalDashboard.postWithHeaders = (url, payload, callback) => {
            if (url.endsWith('/load') && !failed) {
                failed = true;
                const request = JSON.parse(payload);
                queueMicrotask(() => receiveUpdate(request.componentId, { loadResult: { ...request, error: 'Provider unavailable' } }));
                callback({}); return;
            }
            original(url, payload, callback);
        };
    });
    const data = board(); data.todo.totalChildrenCount = 80;
    await mount(page, { data });
    await expect(page.getByRole('alert')).toContainText('Provider unavailable');
    await page.getByRole('button', { name: 'Retry', exact: true }).click();
    await expect(page.getByText('Loaded task 3', { exact: true })).toBeVisible();
    await mount(page, { options: { viewOnly: true } });
    await expect(page.locator('.ukk-edit,.ukk-add,[title="Edit column"]')).toHaveCount(0);
});