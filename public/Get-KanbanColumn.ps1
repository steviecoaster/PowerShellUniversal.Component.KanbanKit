function Get-KanbanColumn {
    <#
    .SYNOPSIS
    Gets one or more columns from a Kanban board.

    .DESCRIPTION
    Returns the column with the requested ID, or all columns on the board when ID is omitted.

    .PARAMETER BoardId
    ID of the board to search.

    .PARAMETER Id
    Column ID. Omit this parameter to retrieve every column on the board.

    .PARAMETER Vault
    PSU vault that stores the Kanban Kit settings secret. When omitted, the current settings secret is used.

    .EXAMPLE
    Get-KanbanColumn -BoardId $board.Id

    Returns all columns on the board.
    #>
    [CmdletBinding()]
    param(
        [Parameter(Mandatory)]
        [string]$BoardId,

        [Parameter()]
        [string]$Id,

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

    foreach ($columnId in @($board.Data.root.children)) {
        $board.Data[$columnId]
    }
}
