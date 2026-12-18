function Add-KanbanBoard {
    <#
    .SYNOPSIS
    Adds a board to the configured Kanban Kit data store.

    .DESCRIPTION
    Saves the board data with a name and optional owner ID, then returns the saved board.
    The board data must use the Kanban Kit board structure.

    .PARAMETER Id
    Board ID. A GUID-based ID is created when this parameter is omitted.

    .PARAMETER Name
    Name shown for the board.

    .PARAMETER Data
    Board data containing the root item, columns, and cards.

    .PARAMETER OwnerId
    Optional owner ID to store with the board. This value does not enforce access control.

    .PARAMETER Vault
    PSU vault that stores the Kanban Kit settings secret. When omitted, the current settings secret is used.

    .EXAMPLE
    Add-KanbanBoard -Name 'Engineering' -Data $board

    Adds the board data in $board and returns the saved board.
    #>
    [CmdletBinding()]
    param(
        [Parameter()]
        [string]$Id = (New-Guid).ToString(),

        [Parameter(Mandatory)]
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
    $json = ConvertTo-Json -InputObject $Data -Depth 100 -Compress
    $now = [DateTime]::UtcNow.ToString('o')
    $queryParameters = @{
        Settings = $settings
        Query = 'INSERT INTO KanbanBoards (Id, Name, Data, OwnerId, CreatedAt, UpdatedAt) VALUES (@Id, @Name, @Data, @OwnerId, @Now, @Now)'
        Parameters = @{
            Id = $Id
            Name = $Name
            Data = $json
            OwnerId = $OwnerId
            Now = $now
        }
    }

    Invoke-KanbanKitDatabaseQuery @queryParameters
    Get-KanbanBoard -Id $Id -Vault $Vault
}
