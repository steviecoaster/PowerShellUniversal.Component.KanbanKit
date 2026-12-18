# PowerShellUniversal.Component.KanbanKit

PowerShell Universal (PSU) lets you build web apps with PowerShell. This module gives you a Kanban board to place inside one of those apps, plus PowerShell commands for storing and managing board data.

This is a set of tools, not a finished task-management app. You provide the app around the board, decide who can use it, and choose how changes are saved. The board does not save edits automatically.

![Three-column Kanban board with sample cards, priorities, and assignees](assets/kanban-board.png)

## What Goes Where

| If you want to... | Use... |
| --- | --- |
| Show a board in your PSU app | `New-UDKanbanKit` |
| Save or retrieve board, column, and card data | The module's PowerShell commands listed in [Save Boards And Cards](#save-boards-and-cards) |
| Start from a complete working app script | A file in `app-examples/` in the source repository |
| Start from ready-made HTTP routes | `optional-api/KanbanKit.Api.endpoints.ps1` in the source repository |

The two folders serve different purposes:

- `app-examples/` contains complete demo apps. These files stay in the source repository and are not included in the installed module.
- `optional-api/` contains a template for HTTP routes. It stays in the source repository and is not included in the installed module.

## Install

Choose one of these methods to install the published module. The PSU server must provide React 18 or newer for the component to render.

### From The PSU Web Interface

1. In PSU, open **Manage > Modules > Discover**.
2. Search for `PowerShellUniversal.Component.KanbanKit`.
3. Select **Install** or **Install for All Users**, as appropriate for your PSU setup.

Discover searches the curated PowerShell Universal Gallery and configured repositories. If the module does not appear, check **Manage > Modules > Sources** and confirm a source is configured and reachable.

![PowerShell Universal Modules Discover page showing the Kanban Kit Gallery result](assets/psu-gallery-discover.png)

![Kanban Kit Gallery result showing the Install and Install for All Users options](assets/psu-gallery-result.png)

### From PowerShell Gallery

Run one of these commands on the PSU server, using an account and install scope whose module path is visible to the PSU environment. `CurrentUser` installs only for the account running the command; use `AllUsers` from an elevated session if that is how your PSU server is configured. Choose either `Install-Module` or `Install-PSResource`, not both.

With PowerShellGet:

```powershell
$installParameters = @{
    Name = 'PowerShellUniversal.Component.KanbanKit'
    Repository = 'PSGallery'
    Scope = 'CurrentUser'
}

Install-Module @installParameters
```

With PSResourceGet:

```powershell
$installParameters = @{
    Name = 'PowerShellUniversal.Component.KanbanKit'
    Repository = 'PSGallery'
    Scope = 'CurrentUser'
}

Install-PSResource @installParameters
```

`Install-PSResource` is available when PSResourceGet is installed. If you run either command from your workstation, it installs the module there, not on the PSU server.

### Build From Source

Use this method to build the module yourself. You need Node.js LTS and PowerShell 7. Node.js is not needed on the PSU server after the build.

1. From the repository folder, run:

```powershell
.\component.build.ps1
```

2. Copy the generated `output/PowerShellUniversal.Component.KanbanKit` folder to a module folder that the PSU server searches. Ask your PSU administrator if you do not know that folder.

The build creates the module files; it does not copy them to the PSU server or create an app.

## After Installation

Import the module in your PSU app script:

```powershell
Import-Module -Name PowerShellUniversal.Component.KanbanKit
```

After installing or updating the module, restart the affected PSU app and refresh its browser page.

## Show A Board

This is a complete, minimal PSU app script. It displays one board with one empty column:

```powershell
Import-Module -Name PowerShellUniversal.Component.KanbanKit

$appParameters = @{
    Title = 'My Kanban Board'
    Content = {
        $boardData = @{
            root = @{
                id = 'root'
                title = 'My board'
                parentId = $null
                children = @('todo')
                totalChildrenCount = 1
            }
            todo = @{
                id = 'todo'
                title = 'To do'
                parentId = 'root'
                children = @()
                totalChildrenCount = 0
            }
        }

        $kanbanParameters = @{
            Id = 'my-kanban-board'
            Data = $boardData
        }

        New-UDKanbanKit @kanbanParameters
    }
}

New-UDApp @appParameters
```

Add this script to PSU as an app, then open that app in PSU. The exact place to save or register app scripts depends on how your PSU server is set up; ask your PSU administrator if you are unsure. The `app-examples/` folder contains larger examples for different board styles and features.

By default, people can edit cards, add cards and columns, and move items. To save those changes, connect the component's `OnChange` event to code that writes the updated board using `Set-KanbanBoard` or your own storage. Without that save code, changes are temporary and will be lost when the page reloads.

![Inline card editor with title, description, priority, assignee, due date, and category fields](assets/card-editing.png)

## Board Options

The rest of this README is reference material. Most users only need one installation method, the quick start, and the saving section above.

## Parameters

| Parameter | Default | Purpose |
| --- | --- | --- |
| `Data` / `DataSource` | Required | Board dictionary, using the structure above. |
| `Id` | Generated GUID | Use a stable, unique ID for server updates. |
| `Preset` | `Trello` | `Trello`, `ClickUp`, or `InfiniteScroll`. |
| `ViewOnly` | Off | Disables drag, editing, and creation; scrolling and click callbacks remain available. |
| `AllowInlineEdit` | `$true` | Edit card fields and column titles. |
| `AllowAddCard` | `$true` | Show inline card creation. |
| `AllowColumnAdder` | `$true` | Show inline column creation. |
| `AllowColumnDrag` | `$true` | Reorder columns. |
| `Virtualization` | `$true` | Virtualize card lists. |
| `PageSize` | `20` | Requested lazy-loading batch size (1-1000). |
| `Height` | `650px` | CSS height; use an explicit height to create scroll viewports. |
| `Style` | `@{}` | Root React inline styles, with camelCase property names. |
| `CardsGap` | `10` | Card spacing in pixels. |
| `Options` | `@{}` | Serializable native library options, including styles, class names, and card-type configuration. |
| `ClientScript` | None | Trusted JavaScript function body returning native library props/functions. See below. |
| `OnChange` | None | Receives edits, additions, and card/column moves. |
| `OnLoadMore` | None | Supplies pages when unloaded placeholders become visible. |
| `OnCardClick` | None | Receives `{ componentId, card }`. |
| `OnColumnClick` | None | Receives `{ componentId, column }`. |
| `OnCardMove` | None | Receives `{ componentId, move, data }` after a card move. |
| `OnColumnMove` | None | Receives `{ componentId, move, data }` after column reordering. |
| `OnCardDndStateChange` | None | Receives `{ componentId, state, card, column }`. |
| `OnColumnDndStateChange` | None | Receives `{ componentId, state, card, column }`. |
| `OnScroll` | None | Receives `{ componentId, column, scrollTop, scrollHeight, clientHeight }`. |

Each `On...` option is optional PowerShell code that PSU runs after an action, such as a card edit or move. For example, `OnChange` runs after someone changes the board. The event details are sent as JSON in `$EventData`; read them with `$EventData | ConvertFrom-Json`. The board still works without callbacks, but your app must handle a callback or use another method if you want to save changes. New cards and columns get IDs in the browser; save those IDs with the board data. Scroll and drag-state callbacks can run often, so only add them if your app needs them.

## Save Boards And Cards

`New-UDKanbanKit` displays a board. It does not save edits to a database by itself. The commands below let your PSU app save and retrieve board data. Call them from PowerShell code running in PSU, such as an `OnChange` handler that runs after someone edits the board.

The module can store data in SQLite, SQL Server, or Postgres. SQLite is the default. The other providers need connection details. The module exports these commands:

- `Get-KanbanBoard`, `Add-KanbanBoard`, `Set-KanbanBoard`, `Remove-KanbanBoard`
- `Get-KanbanColumn`, `Add-KanbanColumn`, `Set-KanbanColumn`, `Remove-KanbanColumn`
- `Get-KanbanCard`, `Add-KanbanCard`, `Set-KanbanCard`, `Remove-KanbanCard`
- `Get-KanbanKitSettings`, `Set-KanbanKitSettings`, `Test-KanbanKitConnection`

SQLite uses `sqlite3.exe -batch -json`; direct `System.Data.SQLite` can be used as a fallback. SQL Server uses `System.Data.SqlClient`. Postgres requires `private/Postgres/Npgsql.dll` in the module folder.

Provider settings are stored in a PSU secret variable named `KanbanKit.Settings`, not in the board-data database. `Set-KanbanKitSettings` stores the secret in PSU's `Database` vault by default; pass `-Vault` to select another configured PSU vault. PSU and the selected vault control how the secret is protected and who may access it. The caller needs permission to create or update the secret and to read it later.

Use `Get-KanbanKitSettings` and `Set-KanbanKitSettings` from PowerShell code running in PSU to read or change provider settings. This module does not add a settings screen or board selector; you decide how those work and who may use them. Do not put credentials in the board's `Data`, `Options`, or `ClientScript`.

```powershell
$settingsParameters = @{
    Provider = 'SQLite'
    DatabasePath = 'C:\ProgramData\KanbanKit\boards.db'
}

Set-KanbanKitSettings @settingsParameters

$boardData = @{
    root = @{
        id = 'root'
        title = 'Engineering'
        parentId = $null
        children = @('todo')
        totalChildrenCount = 1
    }
    todo = @{
        id = 'todo'
        title = 'To do'
        parentId = 'root'
        children = @()
        totalChildrenCount = 0
    }
}

$boardParameters = @{
    Name = 'Engineering'
    Data = $boardData
}

$board = Add-KanbanBoard @boardParameters

$cardParameters = @{
    BoardId = $board.Id
    ColumnId = 'todo'
    Title = 'Review database migration'
    Content = @{
        priority = 'high'
        assignee = 'Alex Morgan'
    }
}

Add-KanbanCard @cardParameters
```

The provider credentials are stored in the PSU vault selected for `KanbanKit.Settings`. Never serialize passwords into component `Data`, `Options`, or `ClientScript`.

## Optional API Template (Source Only)

An API is a set of URLs that another app or a browser can call. Installing or importing this module does not create any URLs. You can use the PowerShell commands above from your own app code, write your own API, or start with the included template.

The template is `optional-api/KanbanKit.Api.endpoints.ps1` in this source repository. It is not part of the installed module and does not create routes by itself. To use it, copy or merge it into your PSU repository's `.universal/endpoints.ps1`. A PSU repository is the folder where your PSU app files are stored. If `.universal/endpoints.ps1` does not exist, create it. The template adds URLs that start with `/api/kanban`.

The template requires callers to be signed in. Signing in does not decide which boards a person may use. As written, any signed-in person who can reach these URLs can read, change, or delete any board and can read or change data-store settings. Add checks in the URL handlers to limit access. Hiding a button or protecting a screen does not replace those checks. You can change or remove any URL in the template, or ignore it and build your own.

The template includes URLs for settings, connection tests, and adding, viewing, changing, or deleting boards, columns, and cards. Using it is optional.

### Read-Only Board Example

```powershell
$readOnlyParameters = @{
    Id = 'audit-board'
    Data = $board
    Preset = 'ClickUp'
    ViewOnly = $true
    Height = '500px'
}
New-UDKanbanKit @readOnlyParameters
```

## Board Data And Events (Reference)

`Data` is keyed by unique string IDs. `root.children` contains column IDs; each column's `children` contains loaded card IDs. Every referenced item must exist. Use arrays even for zero or one child. Omitted `id`, `type`, `parentId`, and `totalChildrenCount` are normalized by the client; explicit values are recommended for interoperability. Unknown card types use the standard renderer.

Card `content` supports `description`, `priority`, `assignee`, `dueDate` (display text), `labels` (strings, `{ text, color }`, or the demo's `{ name, color }` objects), `coverImage`, `coverAlt`, `members` (name strings), `category`, `categoryColor`, and `avatarColor`. Column `content.color` sets the header accent. `content.collapsed` sets its collapsed state; the demo's `content.isExpanded` collapse flag is also recognized for compatibility. Other custom data is preserved in change payloads. Built-in card editing updates title, description, priority, assignee, dueDate, and category; use `Options` or `ClientScript` for additional custom fields.

`OnChange` includes `componentId`, `action`, and the updated `data` dictionary, plus:

| Action | Additional fields |
| --- | --- |
| `edit` | `itemId`, `title`, `previousTitle`, and `content` for card edits |
| `addCard` | `columnId`, `card` |
| `addColumn` | `column` |
| `toggleColumn` | `columnId`, `collapsed` |
| `moveCard` | `move`: `cardId`, `fromColumnId`, `toColumnId`, `taskAbove`, `taskBelow`, `position` |
| `moveColumn` | `move`: `columnId`, `fromIndex`, `toIndex` |

Changes are optimistic, not server-authorized transactions. Validate permissions, IDs, field values, and transitions in your endpoint; never trust the submitted board as authorization. Serialize persistence as appropriate for multiuser boards. Events contain the whole loaded board, so size server request limits and persistence strategy accordingly. Lazy-loaded pages are not emitted as user changes.

To replace a board from PowerShell, call `Set-UDElement` with `Properties = @{ data = $replacementBoard }`; this resets local edits and pending page requests. The current client board is also exposed as the component's `board` state after changes/page loads.

## Infinite Scrolling

Set a column's `totalChildrenCount` to its actual server-side total, larger than its loaded `children` count, and provide `OnLoadMore`. Skeletons represent unloaded cards. The library requests more when they enter the list viewport. Virtualization and incremental loading are separate features; the preset alone does not invent a server data source.

Requests include `componentId`, `requestId`, `columnId`, `offset` (loaded count), `pageSize`, and `loadedIds`. Only one request per column is active. Return pages using `Set-UDElement -Properties @{ loadResult = ... }`, as in the sample, with the same request/column IDs, a `cards` array, and the current `totalChildrenCount`. Endpoint pipeline output is not a data response in PSU.

Use stable IDs and an authoritative ordering/filter (or `loadedIds`) when local edits can change offsets. Duplicate IDs are ignored, including cards already moved elsewhere in the loaded board. Stale responses are ignored. Errors, empty nonterminal pages, and 30-second timeouts show an error with a retry button. Return `error` in the matching result on provider failure. Loading continues in read-only mode.

## Advanced: Customize The Board

The upstream library takes React functions for renderers and context-dependent styles. These cannot be serialized as PowerShell scriptblocks into the browser. `Options` handles plain values; `ClientScript` supplies the actual JavaScript functions. It is a function body, not JSX, and returns an object using the library's original camelCase prop names.

`ClientScript` receives `React`, `render` (PSU's component renderer), `defaults` (the built-in `renderCard`, `renderColumnHeader`, `renderListFooter`, and `renderColumnAdder`), and `api`. The factory runs during rendering; do not perform side effects there. Returned event handlers may call `api.getData()`, `api.setData(board)`, `api.addCard(columnId, title, 'top'|'bottom')`, `api.addColumn(title)`, `api.editItem(itemId, title)`, `api.toggleColumn(columnId)`, or `api.loadMore(columnId)`. `api.dropHandler` and `api.dropColumnHandler` expose the upstream utilities. Mutations made through the built-in actions emit `OnChange`; `api.setData` replaces state without emitting a user action.

Only use `ClientScript` authored by a trusted app developer. It executes in the app's origin using `Function`, requires a CSP that permits `unsafe-eval`, and must never contain untrusted user input. It is optional; the presets, static styling, PSU card components, and all PowerShell endpoints work without it.

For example, after creating `$board` in your app content:

```powershell
$customParameters = @{
    Id = 'custom-board'
    Data = $board
    Preset = 'ClickUp'
    Options = @{
        rootClassName = 'release-board'
        rootStyle = @{ backgroundColor = '#f7f9fa' }
        columnStyle = @{ border = '1px solid #d5dce1' }
        columnListContentClassName = 'release-card-list'
        cardWrapperClassName = 'release-card-wrapper'
        cardsGap = 12
    }
    ClientScript = @'
return {
    columnWrapperStyle: column => ({ width: 340 }),
    columnHeaderStyle: column => ({ borderBottom: `3px solid ${column.content?.color || '#8795a1'}` }),
    renderColumnFooter: column => React.createElement('small', null, `${column.children.length} loaded`),
    renderCardDragPreview: card => React.createElement('strong', null, card.title),
    renderCardDragIndicator: (card, info) => React.createElement('div', {
        style: { height: info.height, border: '2px dashed #087f8c' }
    }),
    configMap: {
        card: {
            isDraggable: true,
            render: props => React.createElement('div', { className: 'release-task' },
                defaults.renderCard(props),
                React.createElement('small', null, `Task ID: ${props.data.id}`))
        },
        divider: {
            isDraggable: false,
            render: ({ data }) => React.createElement('strong', null, data.title)
        }
    }
};
'@
}
New-UDKanbanKit @customParameters
```

Any number of card types can be supplied through `configMap`. `Options.configMap` can also contain `{ isDraggable = $false; component = $psuComponentDescription }` entries to render static PSU components without JavaScript. An item's `content.component` overrides that type's component description. Use the `render` function inside `ClientScript` for dynamic PSU descriptions. Partial configs without a renderer retain the default card renderer.

### Advanced Option Mapping

This table lists every property in the installed library's `BoardProps` interface. The regression suite checks that the implementation's explicit prop list matches that interface exactly.

| Native props | PSU mapping |
| --- | --- |
| `dataSource` | `Data`/`DataSource`; current state is managed by the wrapper. Replace with `Set-UDElement` or `api.setData`, not an `Options.dataSource` snapshot. |
| `configMap` | `Options.configMap` or `ClientScript.configMap`; multiple card types and per-type/per-item drag rules. |
| `viewOnly`, `virtualization`, `cardsGap`, `allowColumnDrag`, `allowColumnAdder` | Named parameters or same-named options; read-only always takes precedence over mutation controls. |
| `loadMore` | `OnLoadMore` with `Set-UDElement`, or client function `(columnId, request) => Promise<{ cards, totalChildrenCount }>`; a returned card array is also accepted. |
| `renderSkeletonCard` | `ClientScript`; receives `{ column, index }`. The wrapper observes its viewport to start loading, including empty columns. |
| `renderColumnHeader`, `renderColumnFooter`, `renderColumnWrapper`, `renderColumnAdder` | `ClientScript`; native arguments and React return values. Custom wrappers must forward the supplied `ref`, `className`, `style`, and `children`. |
| `renderListFooter`, `allowListFooter` | `ClientScript`; per-column footer renderer/predicate. A static boolean is also accepted in `Options.allowListFooter`. `AllowAddCard = $false` suppresses list footers. |
| `renderCardDragPreview`, `renderCardDragIndicator`, `renderColumnDragPreview`, `renderColumnDragIndicator` | `ClientScript`; native card/column and geometry arguments. |
| `rootStyle`, `rootClassName`, `cardWrapperClassName` | `Options` or `ClientScript`. |
| `columnWrapperStyle`, `columnHeaderStyle`, `columnStyle`, `columnListContentStyle`, `cardWrapperStyle` | Static style objects in `Options`, or native functions in `ClientScript`. |
| `columnWrapperClassName`, `columnHeaderClassName`, `columnClassName`, `columnListContentClassName` | Static strings in `Options`, or native functions in `ClientScript`. |
| `onCardMove`, `onColumnMove`, `onCardClick`, `onColumnClick`, `onScroll`, `onCardDndStateChange`, `onColumnDndStateChange` | Corresponding `On...` PSU endpoints, client functions with native arguments, or both. Local moves are applied before notifications. |

Named creation/drag flags remain upper bounds: options cannot enable a capability disabled by its named parameter. The library itself supplies virtualization, drag sensors, auto-scroll, previews, indicators, and default skeleton behavior; the wrapper does not replace the board engine.

## License

This module's original code is licensed under Apache-2.0. See `LICENSE` and `NOTICE`. Third-party licenses for the built JavaScript bundle are included in the generated `public/index.*.bundle.js.LICENSE.txt` file.

## Tests (For Module Contributors)

From this directory:

```powershell
npm run build
npx playwright install chromium
npm test
```

The regression suite covers API mapping, inline edit/add/cancel, top/bottom insertion, column creation/collapse, preset card fields, native card/column moves, count updates, read-only mode, normal/virtualized lists, styling hooks, custom card types, drag previews/indicators, events, initial lazy loading, stale pages, retries, invalid-data recovery, and mobile overflow. Screenshots are saved under the ignored `test-results` directory.

The opt-in live test needs an existing PSU app that imports this module and exposes `OnChange`/`OnLoadMore` endpoints:

```powershell
$env:PSU_TEST_URL = 'https://localhost/kanban'
npm test
```

The live test mounts the rebuilt bundle in a temporary browser-only board and does not deploy modules, modify app scripts, or restart PSU. The test browser ignores local certificate errors. Without `PSU_TEST_URL`, this live test is skipped.

PSU ignores duplicate component-type registrations. Reinjecting a new bundle into an existing page does not replace the registered component. Deploy the new package, restart the affected app, and reload the page to use it normally.

## Browser Preview (For Module Contributors)

```powershell
npm install --legacy-peer-deps
npm run build
npm run preview
```

Open the URL printed by the server (normally `http://127.0.0.1:5173`). The preview has preset and read-only controls and a generated lazy-loading provider. It runs the production bundle through a simulated PSU event bridge, not a live PSU endpoint. Test the README app inside your target PSU version before deployment. The preview server binds only to loopback and selects a free port if 5173 is occupied.

## Development (For Module Contributors)

Edit `Components/KanbanKit.jsx`, `Components/KanbanKit.css`, or `public/New-UDKanbanKit.ps1`, then rebuild. `npm run dev` watches JavaScript changes; `component.build.ps1` produces the complete deployable module. React and ReactDOM are supplied by PSU; the `universal-dashboard` helper is bundled. Do not deploy `node_modules` or the preview server.

Importing the module in a plain terminal does not provide PSU's asset service. Calling the component there is not an end-to-end rendering test.

The current upstream Kanban package includes development-tool dependencies in its runtime dependency list. At implementation time, `npm audit` reports 15 advisories (12 moderate, 3 high), including transitive build-tool packages. The deployable module contains the webpack bundle, not `node_modules`. Review the audit for your environment; a successful build does not imply a clean dependency audit. No forced or breaking dependency upgrades are applied by the build script.