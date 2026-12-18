function Add-KanbanColumn {
    <#
    .SYNOPSIS
    Adds a column to a Kanban board.

    .DESCRIPTION
    Creates a column, inserts it into the board's root column list, saves the board,
    and returns the new column. The board must already exist.

    .PARAMETER BoardId
    ID of the board that will contain the column.

    .PARAMETER Id
    Column ID. A column-prefixed GUID is created when this parameter is omitted.

    .PARAMETER Title
    Column title.

    .PARAMETER Position
    Zero-based position in the board's column list. A negative value or a value beyond
    the last position adds the column at the end.

    .PARAMETER Content
    Optional column fields, such as its color.

    .PARAMETER Vault
    PSU vault that stores the Kanban Kit settings secret. When omitted, the current settings secret is used.

    .EXAMPLE
    Add-KanbanColumn -BoardId $board.Id -Title 'In progress'

    Adds a column at the end of the board and returns it.
    #>
    [CmdletBinding()]
    param(
        [Parameter(Mandatory)]
        [string]$BoardId,

        [Parameter()]
        [string]$Id = "column-$(New-Guid)",

        [Parameter(Mandatory)]
        [string]$Title,

        [Parameter()]
        [int]$Position = -1,

        [Parameter()]
        [hashtable]$Content = @{},

        [Parameter()]
        [string]$Vault
    )

    $board = Get-KanbanBoard -Id $BoardId -Vault $Vault
    if (-not $board) {
        throw "Kanban board '$BoardId' was not found."
    }

    $column = @{
        id = $Id
        title = $Title
        parentId = 'root'
        children = @()
        totalChildrenCount = 0
        totalItemsCount = 0
        content = $Content
    }
    $board.Data[$Id] = $column
    $children = [System.Collections.Generic.List[string]]::new()
    foreach ($columnId in @($board.Data.root.children)) {
        $children.Add([string]$columnId)
    }

    if ($Position -lt 0 -or $Position -gt $children.Count) {
        $insertAt = $children.Count
    }
    else {
        $insertAt = $Position
    }
    $children.Insert($insertAt, $Id)
    $board.Data.root.children = @($children.ToArray())
    $board.Data.root.totalChildrenCount = $children.Count
    $boardParameters = @{
        Id = $BoardId
        Data = $board.Data
        Vault = $Vault
    }

    Set-KanbanBoard @boardParameters
    $board.Data[$Id]
}
