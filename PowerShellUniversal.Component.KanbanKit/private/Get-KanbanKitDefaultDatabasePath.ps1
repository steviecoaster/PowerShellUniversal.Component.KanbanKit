$Script:KanbanKitSettingsName = 'KanbanKit.Settings'

function Get-KanbanKitDefaultDatabasePath {
    [CmdletBinding()]
    param()

    if ($env:ProgramData) {
        $root = Join-Path $env:ProgramData 'PowerShellUniversal/KanbanKit'
    }
    elseif ($env:XDG_DATA_HOME) {
        $root = Join-Path $env:XDG_DATA_HOME 'PowerShellUniversal/KanbanKit'
    }
    else {
        $root = Join-Path $HOME '.local/share/PowerShellUniversal/KanbanKit'
    }

    [System.IO.Directory]::CreateDirectory($root) | Out-Null
    Join-Path $root 'kanban.db'
}
