function Get-KanbanKitSettings {
    <#
    .SYNOPSIS
    Gets the active Kanban Kit data-store settings.

    .DESCRIPTION
    Reads the provider and connection settings from the PSU secret variable named
    KanbanKit.Settings. If that secret does not exist, returns default SQLite settings.

    .PARAMETER Vault
    Optional expected PSU vault name. If supplied, the settings secret must be stored in this vault.

    .EXAMPLE
    Get-KanbanKitSettings

    Returns the active provider and its settings.
    #>
    [CmdletBinding()]
    param(
        [Parameter()]
        [string]$Vault
    )

    $settings = @{
        Provider = 'SQLite'
        DatabasePath = Get-KanbanKitDefaultDatabasePath
        SqlServer = @{
            Server = ''
            Database = ''
            User = ''
            Password = ''
            IntegratedSecurity = $false
            Encrypt = $true
            TrustServerCertificate = $false
        }
        Postgres = @{
            Host = ''
            Port = 5432
            Database = ''
            User = ''
            Password = ''
            SSLMode = 'Prefer'
        }
    }

    $storedVariable = Get-PSUVariable -Name $Script:KanbanKitSettingsName
    if ($storedVariable) {
        if (-not $storedVariable.Secret) {
            throw "PSU variable '$($Script:KanbanKitSettingsName)' exists but is not a secret variable. Rename or remove it, then set Kanban Kit settings again."
        }
        if ($Vault -and $storedVariable.Vault -ne $Vault) {
            throw "Kanban Kit settings are stored in PSU vault '$($storedVariable.Vault)', not '$Vault'."
        }

        $settingsJson = Get-PSUVariable -Name $Script:KanbanKitSettingsName -ValueOnly
        if ($settingsJson) {
            $storedSettings = ConvertFrom-Json -InputObject $settingsJson -AsHashtable
            foreach ($property in $storedSettings.GetEnumerator()) {
                $settings[$property.Key] = $property.Value
            }
        }
    }

    [pscustomobject]$settings
}
