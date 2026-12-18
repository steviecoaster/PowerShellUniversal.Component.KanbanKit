function Remove-KanbanBoard {
    <#
    .SYNOPSIS
    Removes a board from the configured Kanban Kit data store.

    .DESCRIPTION
    Deletes the stored board with the specified ID. The board data, including its columns
    and cards, is stored as part of that board record.

    .PARAMETER Id
    ID of the board to remove.

    .PARAMETER Vault
    PSU vault that stores the Kanban Kit settings secret. When omitted, the current settings secret is used.

    .EXAMPLE
    Remove-KanbanBoard -Id 'engineering'

    Removes the board with ID engineering.
    #>
    [CmdletBinding()]
    param(
        [Parameter(Mandatory)]
        [string]$Id,

        [Parameter()]
        [string]$Vault
    )

    $settings = Resolve-KanbanKitSettings -Vault $Vault
    Initialize-KanbanKitDatabase -Settings $settings
    $queryParameters = @{
        Settings = $settings
        Query = 'DELETE FROM KanbanBoards WHERE Id = @Id'
        Parameters = @{ Id = $Id }
    }

    Invoke-KanbanKitDatabaseQuery @queryParameters
}
