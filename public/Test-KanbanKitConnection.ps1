function Test-KanbanKitConnection {
    <#
    .SYNOPSIS
    Checks whether the configured Kanban Kit data store can be initialized and queried.

    .DESCRIPTION
    Uses the active provider settings to initialize the data store. Returns the provider,
    database path when applicable, and a Connected value when the check succeeds.

    .PARAMETER Vault
    PSU vault that stores the Kanban Kit settings secret. When omitted, the current settings secret is used.

    .EXAMPLE
    Test-KanbanKitConnection

    Tests the active data-store configuration.
    #>
    [CmdletBinding()]
    param(
        [Parameter()]
        [string]$Vault
    )

    $settings = Resolve-KanbanKitSettings -Vault $Vault
    Initialize-KanbanKitDatabase -Settings $settings
    [pscustomobject]@{
        Provider = $settings.Provider
        DatabasePath = $settings.DatabasePath
        Connected = $true
    }
}
