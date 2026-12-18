function Set-KanbanKitSettings {
    <#
    .SYNOPSIS
    Selects and saves the Kanban Kit data-store provider settings.

    .DESCRIPTION
    Stores the provider settings as a PSU secret variable named KanbanKit.Settings. The secret
    is created in the selected PSU vault. The default vault is Database.

    .PARAMETER Provider
    Data-store provider to use: SQLite, SQLServer, or Postgres.

    .PARAMETER DatabasePath
    SQLite database file path. If omitted for SQLite, the module's default path is used.

    .PARAMETER SqlServer
    SQL Server settings. Supported keys include Server, Database, User, Password,
    IntegratedSecurity, Encrypt, and TrustServerCertificate.

    .PARAMETER Postgres
    Postgres settings. Supported keys include Host, Port, Database, User, Password, and SSLMode.

    .PARAMETER Vault
    PSU vault in which to store the settings secret. Defaults to Database.

    .EXAMPLE
    Set-KanbanKitSettings -Provider 'SQLite' -DatabasePath 'C:\ProgramData\KanbanKit\boards.db'

    Selects SQLite and stores its database path.

    .EXAMPLE
    $sqlServerSettings = @{
        Server = 'sql01'
        Database = 'Kanban'
        IntegratedSecurity = $true
    }
    Set-KanbanKitSettings -Provider 'SQLServer' -SqlServer $sqlServerSettings

    Selects SQL Server with integrated security.
    #>
    [CmdletBinding()]
    param(
        [Parameter(Mandatory)]
        [ValidateSet('SQLite', 'SQLServer', 'Postgres')]
        [string]$Provider,

        [Parameter()]
        [string]$DatabasePath,

        [Parameter()]
        [hashtable]$SqlServer = @{},

        [Parameter()]
        [hashtable]$Postgres = @{},

        [Parameter()]
        [string]$Vault = 'Database'
    )

    $settings = @{
        Provider = $Provider
    }
    if ($Provider -eq 'SQLite') {
        if ($DatabasePath) {
            $settings.DatabasePath = $DatabasePath
        }
        else {
            $settings.DatabasePath = Get-KanbanKitDefaultDatabasePath
        }
    }
    elseif ($Provider -eq 'SQLServer') {
        if ($null -ne $SqlServer.Encrypt) {
            $encrypt = [bool]$SqlServer.Encrypt
        }
        else {
            $encrypt = $true
        }
        $settings.SqlServer = [ordered]@{
            Server = [string]$SqlServer.Server
            Database = [string]$SqlServer.Database
            User = [string]$SqlServer.User
            Password = [string]$SqlServer.Password
            IntegratedSecurity = [bool]$SqlServer.IntegratedSecurity
            Encrypt = $encrypt
            TrustServerCertificate = [bool]$SqlServer.TrustServerCertificate
        }
    }
    else {
        if ($Postgres.Port) {
            $port = [int]$Postgres.Port
        }
        else {
            $port = 5432
        }
        if ($Postgres.SSLMode) {
            $sslMode = [string]$Postgres.SSLMode
        }
        else {
            $sslMode = 'Prefer'
        }
        $settings.Postgres = [ordered]@{
            Host = [string]$Postgres.Host
            Port = $port
            Database = [string]$Postgres.Database
            User = [string]$Postgres.User
            Password = [string]$Postgres.Password
            SSLMode = $sslMode
        }
    }

    $settingsJson = ConvertTo-Json -InputObject $settings -Depth 10 -Compress
    $storedVariable = Get-PSUVariable -Name $Script:KanbanKitSettingsName
    if ($storedVariable) {
        if (-not $storedVariable.Secret) {
            throw "PSU variable '$($Script:KanbanKitSettingsName)' exists but is not a secret variable. Rename or remove it before saving Kanban Kit settings."
        }
        if ($storedVariable.Vault -ne $Vault) {
            throw "Kanban Kit settings already exist in PSU vault '$($storedVariable.Vault)'. Pass that vault with -Vault to update them."
        }

        $setVariableParameters = @{
            Variable = $storedVariable
            Value = $settingsJson
        }

        Set-PSUVariable @setVariableParameters | Out-Null
    }
    else {
        $newVariableParameters = @{
            Name = $Script:KanbanKitSettingsName
            Vault = $Vault
            Value = $settingsJson
            Description = 'Kanban Kit database provider settings.'
        }

        New-PSUVariable @newVariableParameters | Out-Null
    }

    Get-KanbanKitSettings -Vault $Vault
}
