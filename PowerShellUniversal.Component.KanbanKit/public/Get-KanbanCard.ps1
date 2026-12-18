function Get-KanbanCard {
    <#
    .SYNOPSIS
    Gets one or more cards from a Kanban board.

    .DESCRIPTION
    Returns the card with the requested ID, cards from one column, or all cards on the board.

    .PARAMETER BoardId
    ID of the board to search.

    .PARAMETER Id
    Card ID. When supplied, returns only that card.

    .PARAMETER ColumnId
    Column ID to limit the results to. Ignored when Id is supplied.

    .PARAMETER Vault
    PSU vault that stores the Kanban Kit settings secret. When omitted, the current settings secret is used.

    .EXAMPLE
    Get-KanbanCard -BoardId $board.Id

    Returns every card on the board.

    .EXAMPLE
    Get-KanbanCard -BoardId $board.Id -ColumnId 'todo'

    Returns cards in the todo column.
    #>
    [CmdletBinding()]
    param(
        [Parameter(Mandatory)]
        [string]$BoardId,

        [Parameter()]
        [string]$Id,

        [Parameter()]
        [string]$ColumnId,

        [Parameter()]
        [string]$Vault
    )

    $board = Get-KanbanBoard -Id $BoardId -Vault $Vault
    if (-not $board) {
        throw "Kanban board '$BoardId' was not found."
    }
    if ($Id) {
        return $board.Data[$Id]
    }

    if ($ColumnId) {
        $columnIds = @($ColumnId)
    }
    else {
        $columnIds = @($board.Data.root.children)
    }
    foreach ($columnKey in $columnIds) {
        foreach ($cardId in @($board.Data[$columnKey].children)) {
            $board.Data[$cardId]
        }
    }
}
