function Set-KanbanColumn {
    <#
    .SYNOPSIS
    Updates a column on a Kanban board.

    .DESCRIPTION
    Updates the supplied column fields, saves the board, and returns the updated column.
    When Content is supplied, it replaces the column's existing content hashtable.

    .PARAMETER BoardId
    ID of the board containing the column.

    .PARAMETER Id
    ID of the column to update.

    .PARAMETER Title
    New column title. The existing title is kept when this value is omitted or empty.

    .PARAMETER Content
    Replacement column content. Omit it to keep the existing content.

    .PARAMETER Vault
    PSU vault that stores the Kanban Kit settings secret. When omitted, the current settings secret is used.

    .EXAMPLE
    Set-KanbanColumn -BoardId $board.Id -Id 'todo' -Title 'To do'

    Updates the column title and returns the updated column.
    #>
    [CmdletBinding()]
    param(
        [Parameter(Mandatory)]
        [string]$BoardId,

        [Parameter(Mandatory)]
        [string]$Id,

        [Parameter()]
        [string]$Title,

        [Parameter()]
        [hashtable]$Content,

        [Parameter()]
        [string]$Vault
    )

    $board = Get-KanbanBoard -Id $BoardId -Vault $Vault
    if (-not $board) {
        throw "Kanban board '$BoardId' was not found."
    }
    if (-not $board.Data.Contains($Id)) {
        throw "Kanban column '$Id' was not found."
    }

    $column = $board.Data[$Id]
    if ($Title) {
        $column.title = $Title
    }
    if ($null -ne $Content) {
        $column.content = $Content
    }
    $board.Data[$Id] = $column
    $boardParameters = @{
        Id = $BoardId
        Data = $board.Data
        Vault = $Vault
    }

    Set-KanbanBoard @boardParameters
    $board.Data[$Id]
}
