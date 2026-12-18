function Resolve-KanbanKitSettings {
    [CmdletBinding()]
    param(
        [Parameter()]
        [string]$Vault
    )

    $settings = Get-KanbanKitSettings -Vault $Vault
    $connectionString = $null

    if ($settings.Provider -eq 'SQLServer') {
        $sqlServer = $settings.SqlServer
        $builder = [System.Data.SqlClient.SqlConnectionStringBuilder]::new()
        $builder['Data Source'] = [string]$sqlServer.Server
        $builder['Initial Catalog'] = [string]$sqlServer.Database
        $builder['Integrated Security'] = [bool]$sqlServer.IntegratedSecurity
        $builder['Encrypt'] = [bool]$sqlServer.Encrypt
        $builder['Trust Server Certificate'] = [bool]$sqlServer.TrustServerCertificate
        if (-not [bool]$sqlServer.IntegratedSecurity) {
            $builder['User ID'] = [string]$sqlServer.User
            $builder['Password'] = [string]$sqlServer.Password
        }
        $connectionString = $builder.ConnectionString
    }
    elseif ($settings.Provider -eq 'Postgres') {
        $postgres = $settings.Postgres
        $connectionString = @(
            "Host=$($postgres.Host)"
            "Port=$([int]$postgres.Port)"
            "Database=$($postgres.Database)"
            "Username=$($postgres.User)"
            "Password=$($postgres.Password)"
            "SSL Mode=$([string]$postgres.SSLMode)"
        ) -join ';'
    }

    [pscustomobject]@{
        Provider = $settings.Provider
        DatabasePath = $settings.DatabasePath
        SqlServer = $settings.SqlServer
        Postgres = $settings.Postgres
        ConnectionString = $connectionString
        Vault = $Vault
    }
}
