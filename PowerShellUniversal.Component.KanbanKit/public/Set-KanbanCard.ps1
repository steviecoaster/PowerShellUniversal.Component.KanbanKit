function Set-KanbanCard {
    <#
    .SYNOPSIS
    Updates a card on a Kanban board.

    .DESCRIPTION
    Updates the supplied card fields, optionally moves the card to another column, saves
    the board, and returns the updated card. When Content is supplied, it replaces the
    card's existing content hashtable.

    .PARAMETER BoardId
    ID of the board containing the card.

    .PARAMETER Id
    ID of the card to update.

    .PARAMETER Title
    New card title. The existing title is kept when this value is omitted or empty.

    .PARAMETER Content
    Replacement card content. Omit it to keep the existing content.

    .PARAMETER ColumnId
    Optional destination column ID. If the card is in another column, it is appended to this one.

    .PARAMETER Vault
    PSU vault that stores the Kanban Kit settings secret. When omitted, the current settings secret is used.

    .EXAMPLE
    Set-KanbanCard -BoardId $board.Id -Id 'task-42' -Title 'Review release notes'

    Updates the card title and returns the updated card.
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
        [string]$ColumnId,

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

    $card = $board.Data[$Id]
    if ($Title) {
        $card.title = $Title
    }
    if ($null -ne $Content) {
        $card.content = $Content
    }
    if ($ColumnId -and $card.parentId -ne $ColumnId) {
        foreach ($columnKey in @($board.Data.root.children)) {
            $board.Data[$columnKey].children = @(
                $board.Data[$columnKey].children | Where-Object { $_ -ne $Id }
            )
        }
        $card.parentId = $ColumnId
        $board.Data[$ColumnId].children = @($board.Data[$ColumnId].children) + $Id
    }
    $board.Data[$Id] = $card
    $boardParameters = @{
        Id = $BoardId
        Data = $board.Data
        Vault = $Vault
    }

    Set-KanbanBoard @boardParameters
    $board.Data[$Id]
}
