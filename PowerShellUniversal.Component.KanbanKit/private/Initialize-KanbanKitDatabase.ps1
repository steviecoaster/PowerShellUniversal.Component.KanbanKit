function Initialize-KanbanKitDatabase {
    [CmdletBinding()]
    param(
        [Parameter(Mandatory)]
        [psobject]$Settings
    )

    if ($Settings.Provider -eq 'SQLite') {
        $parent = Split-Path -Parent $Settings.DatabasePath
        if ($parent) {
            [System.IO.Directory]::CreateDirectory($parent) | Out-Null
        }

        $queryParameters = @{
            Settings = $Settings
            Query = "CREATE TABLE IF NOT EXISTS KanbanBoards (Id TEXT PRIMARY KEY, Name TEXT NOT NULL, Data TEXT NOT NULL, OwnerId TEXT NULL, CreatedAt TEXT NOT NULL, UpdatedAt TEXT NOT NULL)"
        }

        Invoke-KanbanKitDatabaseQuery @queryParameters
        return
    }

    if ($Settings.Provider -eq 'SQLServer') {
        $queryParameters = @{
            Settings = $Settings
            Query = "IF OBJECT_ID(N'dbo.KanbanBoards', N'U') IS NULL CREATE TABLE dbo.KanbanBoards (Id nvarchar(128) NOT NULL PRIMARY KEY, Name nvarchar(256) NOT NULL, Data nvarchar(max) NOT NULL, OwnerId nvarchar(128) NULL, CreatedAt datetime2 NOT NULL, UpdatedAt datetime2 NOT NULL)"
        }

        Invoke-KanbanKitDatabaseQuery @queryParameters
        return
    }

    $queryParameters = @{
        Settings = $Settings
        Query = "CREATE TABLE IF NOT EXISTS KanbanBoards (Id text PRIMARY KEY, Name text NOT NULL, Data text NOT NULL, OwnerId text NULL, CreatedAt timestamptz NOT NULL, UpdatedAt timestamptz NOT NULL)"
    }

    Invoke-KanbanKitDatabaseQuery @queryParameters
}
