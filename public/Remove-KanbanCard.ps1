function Remove-KanbanCard {
    <#
    .SYNOPSIS
    Removes a card from a Kanban board.

    .DESCRIPTION
    Removes the card from the board data and from its column, saves the board, and returns
    the updated board.

    .PARAMETER BoardId
    ID of the board containing the card.

    .PARAMETER Id
    ID of the card to remove.

    .PARAMETER Vault
    PSU vault that stores the Kanban Kit settings secret. When omitted, the current settings secret is used.

    .EXAMPLE
    Remove-KanbanCard -BoardId $board.Id -Id 'task-42'

    Removes card task-42 and returns the updated board.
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
    if (-not $board.Data.Contains($Id)) {
        throw "Kanban card '$Id' was not found."
    }

    foreach ($columnKey in @($board.Data.root.children)) {
        $board.Data[$columnKey].children = @($board.Data[$columnKey].children | Where-Object { $_ -ne $Id })
        $board.Data[$columnKey].totalChildrenCount = @($board.Data[$columnKey].children).Count
        $board.Data[$columnKey].totalItemsCount = $board.Data[$columnKey].totalChildrenCount
    }
    $board.Data.Remove($Id)
    $boardParameters = @{
        Id = $BoardId
        Data = $board.Data
        Vault = $Vault
    }

    Set-KanbanBoard @boardParameters
}
