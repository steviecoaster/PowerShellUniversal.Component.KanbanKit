function New-UDKanbanKit {
    <#
    .SYNOPSIS
    Displays an interactive Kanban board in a PowerShell Universal app.

    .DESCRIPTION
    Renders a board from the supplied data. Users can edit, add, move, or collapse items
    according to the enabled options. Changes stay in the component until your app handles
    an event and saves them; this command does not persist board changes by itself.

    .PARAMETER Id
    Stable, unique component ID. A GUID is generated when this parameter is omitted.

    .PARAMETER Preset
    Local visual preset: Trello, ClickUp, or InfiniteScroll. These presets do not connect
    to Trello or ClickUp services.

    .PARAMETER Data
    Board data keyed by item ID. The root item must have a children array listing column IDs.

    .PARAMETER ViewOnly
    Disables board editing, item creation, and dragging. Scrolling and click callbacks remain available.

    .PARAMETER AllowInlineEdit
    Allows users to edit card fields and column titles. Defaults to true.

    .PARAMETER AllowAddCard
    Allows users to add cards. Defaults to true.

    .PARAMETER AllowColumnAdder
    Shows the control for adding columns. Defaults to true.

    .PARAMETER AllowColumnDrag
    Allows users to reorder columns. Defaults to true.

    .PARAMETER Virtualization
    Virtualizes card lists to reduce rendering work on large boards. Defaults to true.

    .PARAMETER PageSize
    Number of cards requested by each lazy-load request. Must be between 1 and 1000.

    .PARAMETER Height
    CSS height for the board. Defaults to 650px.

    .PARAMETER CardsGap
    Space between cards in pixels. Must be between 0 and 100.

    .PARAMETER Options
    Static options supported by the underlying React Kanban library, such as styles,
    class names, or card type configuration.

    .PARAMETER ClientScript
    Trusted JavaScript function body that returns library options needing JavaScript functions.
    It runs in the app's origin and must not contain untrusted input.

    .PARAMETER OnChange
    PSU endpoint called after a user edits, adds, moves, or collapses a board item.
    The event JSON includes the updated board data.

    .PARAMETER OnLoadMore
    PSU endpoint called when more cards are needed. Return pages by calling Set-UDElement
    with a matching loadResult payload.

    .PARAMETER OnCardClick
    PSU endpoint called when a card is clicked.

    .PARAMETER OnColumnClick
    PSU endpoint called when a column is clicked.

    .PARAMETER OnCardMove
    PSU endpoint called after a card is moved.

    .PARAMETER OnColumnMove
    PSU endpoint called after a column is reordered.

    .PARAMETER OnCardDndStateChange
    PSU endpoint called when a card drag operation changes state.

    .PARAMETER OnColumnDndStateChange
    PSU endpoint called when a column drag operation changes state.

    .PARAMETER OnScroll
    PSU endpoint called when a column's card list is scrolled. This can be a high-frequency event.

    .PARAMETER Style
    Inline CSS styles for the board root element, using camelCase property names.

    .EXAMPLE
    $boardParameters = @{
        Id = 'engineering-board'
        Data = $board
        Preset = 'Trello'
        Height = '700px'
    }
    New-UDKanbanKit @boardParameters

    Displays the board in $board using the Trello-style visual preset.

    .EXAMPLE
    $boardParameters = @{
        Id = 'engineering-board'
        Data = $board
        ViewOnly = $true
    }
    New-UDKanbanKit @boardParameters

    Displays the same board without editing or drag-and-drop controls.
    #>
    [CmdletBinding()]
    param(
        [Parameter()]
        [string]
        $Id = (New-Guid).ToString(),

        [Parameter()]
        [string]
        [ValidateSet('Trello', 'ClickUp', 'InfiniteScroll')]
        $Preset = 'Trello',

        [Parameter(Mandatory)]
        [Alias('DataSource')]
        [System.Collections.IDictionary]$Data,

        [Parameter()]
        [switch]$ViewOnly,

        [Parameter()]
        [bool]$AllowInlineEdit = $true,

        [Parameter()]
        [bool]$AllowAddCard = $true,

        [Parameter()]
        [bool]$AllowColumnAdder = $true,

        [Parameter()]
        [bool]$AllowColumnDrag = $true,

        [Parameter()]
        [bool]$Virtualization = $true,

        [Parameter()]
        [ValidateRange(1, 1000)]
        [int]$PageSize = 20,

        [Parameter()]
        [string]$Height = '650px',

        [Parameter()]
        [ValidateRange(0, 100)]
        [int]$CardsGap = 10,

        [Parameter()]
        [hashtable]$Options = @{},

        [Parameter()]
        [string]$ClientScript,

        [Parameter()]
        [Endpoint]$OnChange,

        [Parameter()]
        [Endpoint]$OnLoadMore,

        [Parameter()]
        [Endpoint]$OnCardClick,

        [Parameter()]
        [Endpoint]$OnColumnClick,

        [Parameter()]
        [Endpoint]$OnCardMove,

        [Parameter()]
        [Endpoint]$OnColumnMove,

        [Parameter()]
        [Endpoint]$OnCardDndStateChange,

        [Parameter()]
        [Endpoint]$OnColumnDndStateChange,

        [Parameter()]
        [Endpoint]$OnScroll,

        [Parameter()]
        [hashtable]
        $Style = @{}
    )

    if (-not $Script:AssetId) {
        throw 'Component JavaScript bundle is not registered. Run npm install and npm run build, then import the module in PowerShell Universal.'
    }

    if (-not $Data.Contains('root')) {
        throw 'Data must contain a root item whose children array contains the column IDs.'
    }

    $component = @{
        assetId = $Script:AssetId
        isPlugin = $true
        type = 'ud-kanbankit'
        id = $Id
        data = $Data
        preset = $Preset
        viewOnly = $ViewOnly.IsPresent
        allowInlineEdit = $AllowInlineEdit
        allowAddCard = $AllowAddCard
        allowColumnAdder = $AllowColumnAdder
        allowColumnDrag = $AllowColumnDrag
        virtualization = $Virtualization
        pageSize = $PageSize
        height = $Height
        cardsGap = $CardsGap
        options = $Options
        clientScript = $ClientScript
        style = $Style
    }
    foreach ($eventName in 'OnChange', 'OnLoadMore', 'OnCardClick', 'OnColumnClick', 'OnCardMove', 'OnColumnMove', 'OnCardDndStateChange', 'OnColumnDndStateChange', 'OnScroll') {
        $endpoint = Get-Variable -Name $eventName -ValueOnly
        if ($endpoint) {
            $endpoint.Register("${Id}_${eventName}", $PSCmdlet)
            $propertyName = $eventName.Substring(0, 1).ToLowerInvariant() + $eventName.Substring(1)
            $component[$propertyName] = $endpoint
        }
    }
    $component
}

