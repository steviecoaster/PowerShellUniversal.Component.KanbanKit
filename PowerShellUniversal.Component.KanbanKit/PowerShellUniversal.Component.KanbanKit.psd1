@{
    RootModule        = 'PowerShellUniversal.Component.KanbanKit.psm1'
    ModuleVersion     = '1.0.0'
    GUID              = 'a8998981-0db7-4184-8dcf-a268624bfda8'
    Author            = 'Stephen Valdinger'
    CompanyName       = 'Unknown'
    Copyright         = '(c) 2026 Stephen Valdinger. All rights reserved.'
    Description       = 'React Kanban Kit boards with styling presets, inline editing, card creation, and lazy loading for PowerShell Universal.'
    PowerShellVersion = '5.1'
    FunctionsToExport = @(
        'New-UDKanbanKit',
        'Get-KanbanKitSettings', 'Set-KanbanKitSettings', 'Test-KanbanKitConnection',
        'Get-KanbanBoard', 'Set-KanbanBoard', 'Add-KanbanBoard', 'Remove-KanbanBoard',
        'Get-KanbanColumn', 'Set-KanbanColumn', 'Add-KanbanColumn', 'Remove-KanbanColumn',
        'Get-KanbanCard', 'Set-KanbanCard', 'Add-KanbanCard', 'Remove-KanbanCard'
    )
    CmdletsToExport   = @()
    VariablesToExport = @()
    AliasesToExport   = @()
    PrivateData       = @{
        PSData = @{
            Tags = @('PowerShellUniversal', 'Component')
        }
    }
}

