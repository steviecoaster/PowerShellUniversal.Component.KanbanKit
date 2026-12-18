Import-Module PowerShellUniversal.Component.KanbanKit

$appParameters = @{
    Title = 'Custom Kanban'
    Content = {
        $board = @{
            root = @{
                id = 'root'
                title = 'Custom release board'
                parentId = $null
                children = @('queued', 'complete')
                totalChildrenCount = 2
            }
            queued = @{
                id = 'queued'
                title = 'Queued'
                parentId = 'root'
                children = @('task-1')
                totalChildrenCount = 1
                content = @{ color = '#087f8c' }
            }
            complete = @{
                id = 'complete'
                title = 'Complete'
                parentId = 'root'
                children = @()
                totalChildrenCount = 0
                content = @{ color = '#21834d' }
            }
            'task-1' = @{
                id = 'task-1'
                title = 'Custom card'
                parentId = 'queued'
                children = @()
                totalChildrenCount = 0
                type = 'task'
                content = @{
                    description = 'This card uses custom rendering.'
                    owner = 'Alex Morgan'
                }
            }
        }

        $boardParameters = @{
            Id = 'custom-board'
            Data = $board
            Preset = 'Trello'
            Height = '650px'
            CardsGap = 12
            Options = @{
                rootStyle = @{ backgroundColor = '#f7f9fa' }
                columnStyle = @{ border = '1px solid #d5dce1' }
                columnWrapperStyle = @{ width = '340px' }
                cardsGap = 12
            }
            ClientScript = @'
return {
    renderColumnFooter: column => React.createElement('small', null, `${column.children.length} loaded`),
    configMap: {
        card: {
            isDraggable: true,
            render: props => React.createElement('div', { className: 'release-task' },
                defaults.renderCard(props),
                React.createElement('small', null, `Task ID: ${props.data.id}`))
        },
        task: {
            isDraggable: true,
            render: props => React.createElement('article', {
                className: 'ukk-card',
                style: { borderLeft: '4px solid #087f8c' }
            },
                React.createElement('strong', null, props.data.title),
                React.createElement('p', null, props.data.content?.description || ''),
                React.createElement('small', null, `Owner: ${props.data.content?.owner || 'Unassigned'}`))
        }
    }
};
'@
            OnChange = {
                $change = $EventData | ConvertFrom-Json
                Show-UDToast -Message "Custom board action: $($change.action)" -Duration 1500
            }
        }

        New-UDKanbanKit @boardParameters
    }
}

New-UDApp @appParameters
