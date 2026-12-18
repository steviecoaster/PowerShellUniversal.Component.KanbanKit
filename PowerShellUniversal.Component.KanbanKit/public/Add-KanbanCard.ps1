function Add-KanbanCard {
    <#
    .SYNOPSIS
    Adds a card to a column on a Kanban board.

    .DESCRIPTION
    Creates a card, inserts its ID at the requested position in the column, saves the board,
    and returns the new card. The board and column must already exist.

    .PARAMETER BoardId
    ID of the board that contains the column.

    .PARAMETER ColumnId
    ID of the column that will contain the card.

    .PARAMETER Id
    Card ID. A card-prefixed GUID is created when this parameter is omitted.

    .PARAMETER Title
    Card title.

    .PARAMETER Content
    Optional card fields, such as description, priority, assignee, or due date.

    .PARAMETER Position
    Insert the card at the top or bottom of the column. The default is bottom.

    .PARAMETER Vault
    PSU vault that stores the Kanban Kit settings secret. When omitted, the current settings secret is used.

    .EXAMPLE
    Add-KanbanCard -BoardId $board.Id -ColumnId 'todo' -Title 'Review the release'

    Adds a card to the bottom of the todo column and returns it.
    #>
    [CmdletBinding()]
    param(
        [Parameter(Mandatory)]
        [string]$BoardId,

        [Parameter(Mandatory)]
        [string]$ColumnId,

        [Parameter()]
        [string]$Id = "card-$(New-Guid)",

        [Parameter(Mandatory)]
        [string]$Title,

        [Parameter()]
        [hashtable]$Content = @{},

        [Parameter()]
        [ValidateSet('top', 'bottom')]
        [string]$Position = 'bottom',

        [Parameter()]
        [string]$Vault
    )

    $board = Get-KanbanBoard -Id $BoardId -Vault $Vault
    if (-not $board) {
        throw "Kanban board '$BoardId' was not found."
    }
    if (-not $board.Data.Contains($ColumnId)) {
        throw "Kanban column '$ColumnId' was not found."
    }

    $card = @{
        id = $Id
        title = $Title
        parentId = $ColumnId
        children = @()
        totalChildrenCount = 0
        type = 'card'
        content = $Content
    }
    $board.Data[$Id] = $card
    $children = [System.Collections.Generic.List[string]]::new()
    foreach ($cardId in @($board.Data[$ColumnId].children)) {
        $children.Add([string]$cardId)
    }
    if ($Position -eq 'top') {
        $children.Insert(0, $Id)
    }
    else {
        $children.Add($Id)
    }
    $board.Data[$ColumnId].children = @($children.ToArray())
    $board.Data[$ColumnId].totalChildrenCount = $children.Count
    $board.Data[$ColumnId].totalItemsCount = $children.Count
    $boardParameters = @{
        Id = $BoardId
        Data = $board.Data
        Vault = $Vault
    }

    Set-KanbanBoard @boardParameters
    $board.Data[$Id]
}
