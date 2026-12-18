function Invoke-KanbanKitDatabaseQuery {
    [CmdletBinding()]
    param(
        [Parameter(Mandatory)]
        [psobject]$Settings,

        [Parameter(Mandatory)]
        [string]$Query,

        [Parameter()]
        [hashtable]$Parameters = @{},

        [Parameter()]
        [switch]$Scalar
    )

    if ($Settings.Provider -eq 'SQLite') {
        $sqlite = Get-Command sqlite3 -ErrorAction SilentlyContinue
        if (-not $sqlite) {
            throw 'SQLite support requires sqlite3.exe.'
        }

        foreach ($parameter in $Parameters.GetEnumerator()) {
            if ($null -eq $parameter.Value) {
                $literal = 'NULL'
            }
            elseif ($parameter.Value -is [bool]) {
                if ($parameter.Value) {
                    $literal = '1'
                }
                else {
                    $literal = '0'
                }
            }
            elseif ($parameter.Value -is [int] -or $parameter.Value -is [long] -or $parameter.Value -is [decimal] -or $parameter.Value -is [double]) {
                $literal = [Convert]::ToString($parameter.Value, [CultureInfo]::InvariantCulture)
            }
            else {
                $literal = "'" + ([string]$parameter.Value).Replace("'", "''") + "'"
            }
            $Query = $Query.Replace("@$($parameter.Key)", $literal)
        }

        $output = & $sqlite.Source -batch -json $Settings.DatabasePath $Query 2>&1
        if ($LASTEXITCODE -ne 0) {
            throw "sqlite3 failed: $($output -join [Environment]::NewLine)"
        }
        $text = ($output -join [Environment]::NewLine).Trim()
        if (-not $text) {
            return
        }
        $rows = ConvertFrom-Json -InputObject $text
        if ($Scalar) {
            $row = @($rows)[0]
            if ($null -ne $row) {
                $property = $row.PSObject.Properties | Select-Object -First 1
                return $property.Value
            }
            return $null
        }
        foreach ($row in @($rows)) {
            $row
        }
        return
    }

    if ($Settings.Provider -eq 'SQLServer') {
        if (-not $Settings.ConnectionString) {
            throw 'SQL Server connection string is not configured.'
        }
        $connection = [System.Data.SqlClient.SqlConnection]::new($Settings.ConnectionString)
        $connection.Open()
        try {
            $command = $connection.CreateCommand()
            $command.CommandText = $Query
            foreach ($parameter in $Parameters.GetEnumerator()) {
                [void]$command.Parameters.AddWithValue("@$($parameter.Key)", $parameter.Value)
            }
            if ($Scalar) {
                return $command.ExecuteScalar()
            }
            $reader = $command.ExecuteReader()
            $table = [System.Data.DataTable]::new()
            $table.Load($reader)
            foreach ($row in $table.Rows) {
                $row | Select-Object $table.Columns.ColumnName
            }
        }
        finally {
            $connection.Dispose()
        }
        return
    }

    throw 'PostgreSQL support requires the Npgsql provider DLL.'
}
