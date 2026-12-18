function Get-KanbanBoard {
    <#
    .SYNOPSIS
    Gets one or all Kanban boards.

    .DESCRIPTION
    Returns the board with the requested ID. If no ID is supplied, returns all boards
    ordered by name.

    .PARAMETER Id
    ID of the board to retrieve. Omit this parameter to retrieve every board.

    .PARAMETER Vault
    PSU vault that stores the Kanban Kit settings secret. When omitted, the current settings secret is used.

    .EXAMPLE
    Get-KanbanBoard

    Returns all boards ordered by name.

    .EXAMPLE
    Get-KanbanBoard -Id 'engineering'

    Returns the board with ID engineering, if it exists.
    #>
    [CmdletBinding()]
    param(
        [Parameter()]
        [string]$Id,

        [Parameter()]
        [string]$Vault
    )

    $settings = Resolve-KanbanKitSettings -Vault $Vault
    Initialize-KanbanKitDatabase -Settings $settings
    if ($Id) {
        $queryParameters = @{
            Settings = $settings
            Query = 'SELECT Id, Name, Data, OwnerId FROM KanbanBoards WHERE Id = @Id'
            Parameters = @{ Id = $Id }
        }

        $stored = Invoke-KanbanKitDatabaseQuery @queryParameters
        if ($stored) {
            ConvertTo-KanbanBoard -Row $stored[0]
        }
    }
    else {
        $queryParameters = @{
            Settings = $settings
            Query = 'SELECT Id, Name, Data, OwnerId FROM KanbanBoards ORDER BY Name'
        }

        $rows = Invoke-KanbanKitDatabaseQuery @queryParameters
        foreach ($row in $rows) {
            ConvertTo-KanbanBoard -Row $row
        }
    }
}
