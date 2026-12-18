[CmdletBinding()]
param()

$ErrorActionPreference = 'Stop'
$projectRoot = Split-Path -Path $PSScriptRoot -Parent
$modulePath = Join-Path -Path $projectRoot -ChildPath 'PowerShellUniversal.Component.KanbanKit.psd1'
Import-Module -Name $modulePath -Force

$global:KanbanKitTestVariables = @{}

function global:Get-PSUVariable {
    [CmdletBinding()]
    param(
        [Parameter(Mandatory)]
        [string]$Name,

        [Parameter()]
        [switch]$ValueOnly
    )

    $variable = $global:KanbanKitTestVariables[$Name]
    if (-not $variable) {
        return
    }
    if ($ValueOnly) {
        return $variable.Value
    }

    $variable
}

function global:New-PSUVariable {
    [CmdletBinding()]
    param(
        [Parameter(Mandatory)]
        [string]$Name,

        [Parameter(Mandatory)]
        [string]$Vault,

        [Parameter(Mandatory)]
        [string]$Value,

        [Parameter()]
        [string]$Description
    )

    $variable = [pscustomobject]@{
        Name = $Name
        Secret = $true
        Vault = $Vault
        Value = $Value
    }
    $global:KanbanKitTestVariables[$Name] = $variable
    $variable
}

function global:Set-PSUVariable {
    [CmdletBinding()]
    param(
        [Parameter(Mandatory)]
        [psobject]$Variable,

        [Parameter(Mandatory)]
        [string]$Value
    )

    $Variable.Value = $Value
    $global:KanbanKitTestVariables[$Variable.Name] = $Variable
    $Variable
}

$testRoot = Join-Path -Path ([System.IO.Path]::GetTempPath()) -ChildPath "KanbanKit-Data-Test-$([guid]::NewGuid().ToString('N'))"
$originalProgramData = $env:ProgramData
try {
    $env:ProgramData = $testRoot
    $settingsParameters = @{
        Provider = 'SQLite'
        DatabasePath = Join-Path -Path $testRoot -ChildPath 'boards.db'
        Vault = 'KanbanKitTestVault'
    }
    Set-KanbanKitSettings @settingsParameters | Out-Null
    Set-KanbanKitSettings @settingsParameters | Out-Null
    $storedSettingsVariable = Get-PSUVariable -Name 'KanbanKit.Settings'
    if (-not $storedSettingsVariable.Secret -or $storedSettingsVariable.Vault -ne 'KanbanKitTestVault') {
        throw 'Provider settings were not saved as a PSU secret variable in the selected vault.'
    }
    $storedSettings = ConvertFrom-Json -InputObject $storedSettingsVariable.Value -AsHashtable
    if ($storedSettings.DatabasePath -ne $settingsParameters.DatabasePath) {
        throw 'Updating the PSU secret variable did not preserve the provider settings.'
    }

    $boardId = 'data-test-board'
    $board = @{
        root = @{
            id = 'root'
            title = 'Test board'
            parentId = $null
            children = @('todo')
            totalChildrenCount = 1
        }
        todo = @{
            id = 'todo'
            title = 'To do'
            parentId = 'root'
            children = @()
            totalChildrenCount = 0
            totalItemsCount = 0
        }
    }

    Add-KanbanBoard -Id $boardId -Name 'Test board' -Data $board | Out-Null
    Add-KanbanColumn -BoardId $boardId -Id 'done' -Title 'Done' -Position 1 | Out-Null
    $cardContent = @{
        priority = 'high'
        assignee = 'Test User'
    }
    $cardParameters = @{
        BoardId = $boardId
        ColumnId = 'todo'
        Id = 'card-1'
        Title = 'Test card'
        Content = $cardContent
    }

    Add-KanbanCard @cardParameters | Out-Null

    $loaded = Get-KanbanBoard -Id $boardId
    if ($loaded.Data.root.children.Count -ne 2) {
        throw 'Column CRUD did not preserve column count.'
    }
    if ($loaded.Data.todo.children.Count -ne 1 -or $loaded.Data['card-1'].title -ne 'Test card') {
        throw 'Card CRUD did not preserve card data.'
    }

    $updatedCardContent = @{
        priority = 'urgent'
        assignee = 'Updated User'
    }
    $updateCardParameters = @{
        BoardId = $boardId
        Id = 'card-1'
        Title = 'Updated card'
        Content = $updatedCardContent
        ColumnId = 'done'
    }

    Set-KanbanCard @updateCardParameters | Out-Null
    $loaded = Get-KanbanBoard -Id $boardId
    if ($loaded.Data['card-1'].title -ne 'Updated card' -or $loaded.Data.done.children -notcontains 'card-1') {
        throw 'Card update or column move failed.'
    }

    Remove-KanbanCard -BoardId $boardId -Id 'card-1'
    Remove-KanbanColumn -BoardId $boardId -Id 'done'
    Remove-KanbanBoard -Id $boardId

    $connection = Test-KanbanKitConnection
    if (-not $connection.Connected -or $connection.Provider -ne 'SQLite') {
        throw 'SQLite connection test failed.'
    }

    Write-Host 'Kanban data layer passed: board, column, card, SQLite connection, update, move, and removal.'
}
finally {
    $env:ProgramData = $originalProgramData
    if (Test-Path -Path $testRoot) {
        Remove-Item -Path $testRoot -Recurse -Force
    }
    Remove-Item -Path Function:\Get-PSUVariable, Function:\New-PSUVariable, Function:\Set-PSUVariable -ErrorAction SilentlyContinue
    Remove-Variable -Name KanbanKitTestVariables -Scope Global -Force -ErrorAction SilentlyContinue
}
