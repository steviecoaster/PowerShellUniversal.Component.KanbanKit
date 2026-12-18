Import-Module PowerShellUniversal.Component.KanbanKit

$appParameters = @{
    Title = 'Trello-style Kanban'
    Content = {
        $board = @{
            root = @{
                id = 'root'
                title = 'Product launch'
                parentId = $null
                children = @('backlog', 'active', 'done')
                totalChildrenCount = 3
            }
            backlog = @{
                id = 'backlog'
                title = 'Backlog'
                parentId = 'root'
                children = @('backlog-1', 'backlog-2')
                totalChildrenCount = 2
                content = @{ color = '#0c66e4' }
            }
            active = @{
                id = 'active'
                title = 'In progress'
                parentId = 'root'
                children = @('active-1')
                totalChildrenCount = 1
                content = @{ color = '#cc9100' }
            }
            done = @{
                id = 'done'
                title = 'Done'
                parentId = 'root'
                children = @()
                totalChildrenCount = 0
                content = @{ color = '#21834d' }
            }
            'backlog-1' = @{
                id = 'backlog-1'
                title = 'Prepare launch brief'
                parentId = 'backlog'
                children = @()
                totalChildrenCount = 0
                type = 'card'
                content = @{
                    description = 'Collect positioning, audience, and acceptance criteria.'
                    labels = @(
                        @{
                            name = 'Planning'
                            color = '#ccebdc'
                        }
                    )
                    members = @('Alex Morgan', 'Jordan Lee')
                    coverImage = 'https://images.unsplash.com/photo-1497366754035-f200968a6e76?w=640&auto=format&fit=crop&q=80'
                    coverAlt = 'Planning workspace'
                }
            }
            'backlog-2' = @{
                id = 'backlog-2'
                title = 'Review release assets'
                parentId = 'backlog'
                children = @()
                totalChildrenCount = 0
                type = 'card'
                content = @{
                    description = 'Verify screenshots, copy, and release notes.'
                    labels = @('Launch')
                }
            }
            'active-1' = @{
                id = 'active-1'
                title = 'Accessibility review'
                parentId = 'active'
                children = @()
                totalChildrenCount = 0
                type = 'card'
                content = @{
                    description = 'Complete keyboard and screen-reader checks.'
                    priority = 'high'
                    dueDate = (Get-Date).AddDays(3).ToString('yyyy-MM-dd')
                }
            }
        }

        $boardParameters = @{
            Id = 'trello-board'
            Data = $board
            Preset = 'Trello'
            Height = '650px'
            AllowInlineEdit = $true
            AllowAddCard = $true
            AllowColumnAdder = $true
        }

        New-UDKanbanKit @boardParameters
    }
}

New-UDApp @appParameters
