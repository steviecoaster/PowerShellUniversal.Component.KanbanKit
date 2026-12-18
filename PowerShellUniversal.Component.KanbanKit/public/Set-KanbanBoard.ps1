function Set-KanbanBoard {
    <#
    .SYNOPSIS
    Updates a stored Kanban board.

    .DESCRIPTION
    Replaces the board data and updates the optional name and owner ID. When Name or OwnerId
    is omitted or empty, the existing value is retained. Returns the saved board.

    .PARAMETER Id
    ID of the board to update.

    .PARAMETER Name
    New board name. The existing name is kept when this value is omitted or empty.

    .PARAMETER Data
    Replacement board data containing the root item, columns, and cards.

    .PARAMETER OwnerId
    New owner ID. The existing value is kept when this value is omitted or empty.
    This value does not enforce access control.

    .PARAMETER Vault
    PSU vault that stores the Kanban Kit settings secret. When omitted, the current settings secret is used.

    .EXAMPLE
    Set-KanbanBoard -Id $board.Id -Data $updatedData

    Replaces the board data and returns the saved board.
    #>
    [CmdletBinding()]
    param(
        [Parameter(Mandatory)]
        [string]$Id,

        [Parameter()]
        [string]$Name,

        [Parameter(Mandatory)]
        [System.Collections.IDictionary]$Data,

        [Parameter()]
        [string]$OwnerId,

        [Parameter()]
        [string]$Vault
    )

    $settings = Resolve-KanbanKitSettings -Vault $Vault
    Initialize-KanbanKitDatabase -Settings $settings
    $existing = Get-KanbanBoard -Id $Id -Vault $Vault
    if (-not $existing) {
        throw "Kanban board '$Id' was not found."
    }
    if ($Name) {
        $boardName = $Name
    }
    else {
        $boardName = $existing.Name
    }
    if ($OwnerId) {
        $boardOwner = $OwnerId
    }
    else {
        $boardOwner = $existing.OwnerId
    }
    $json = ConvertTo-Json -InputObject $Data -Depth 100 -Compress
    $now = [DateTime]::UtcNow.ToString('o')
    $queryParameters = @{
        Settings = $settings
        Query = 'UPDATE KanbanBoards SET Name = @Name, Data = @Data, OwnerId = @OwnerId, UpdatedAt = @Now WHERE Id = @Id'
        Parameters = @{
            Id = $Id
            Name = $boardName
            Data = $json
            OwnerId = $boardOwner
            Now = $now
        }
    }

    Invoke-KanbanKitDatabaseQuery @queryParameters
    Get-KanbanBoard -Id $Id -Vault $Vault
}
