function Remove-KanbanColumn {
    <#
    .SYNOPSIS
    Removes a column and its cards from a Kanban board.

    .DESCRIPTION
    Deletes the column, its cards, and their IDs from the board data, then saves and returns
    the updated board.

    .PARAMETER BoardId
    ID of the board containing the column.

    .PARAMETER Id
    ID of the column to remove.

    .PARAMETER Vault
    PSU vault that stores the Kanban Kit settings secret. When omitted, the current settings secret is used.

    .EXAMPLE
    Remove-KanbanColumn -BoardId $board.Id -Id 'done'

    Removes the done column and its cards, then returns the updated board.
    #>
    [CmdletBinding()]
    param(
        [Parameter(Mandatory)]
        [string]$BoardId,

        [Parameter(Mandatory)]
        [string]$Id,

        [Parameter()]
        [string]$Vault
    )

    $board = Get-KanbanBoard -Id $BoardId -Vault $Vault
    if (-not $board) {
        throw "Kanban board '$BoardId' was not found."
    }
    $column = $board.Data[$Id]
    if (-not $column) {
        throw "Kanban column '$Id' was not found."
    }
    foreach ($cardId in @($column.children)) {
        $board.Data.Remove([string]$cardId)
    }
    $board.Data.Remove($Id)
    $board.Data.root.children = @($board.Data.root.children | Where-Object { $_ -ne $Id })
    $board.Data.root.totalChildrenCount = @($board.Data.root.children).Count
    $boardParameters = @{
        Id = $BoardId
        Data = $board.Data
        Vault = $Vault
    }

    Set-KanbanBoard @boardParameters
}
