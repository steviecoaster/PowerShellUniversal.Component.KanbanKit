Import-Module PowerShellUniversal.Component.KanbanKit

$appParameters = @{
    Title = 'Infinite scroll Kanban'
    Content = {
        $board = @{
            root = @{
                id = 'root'
                title = 'Large backlog'
                parentId = $null
                children = @('backlog', 'review')
                totalChildrenCount = 2
            }
        }
        foreach ($column in @(
            @{
                id = 'backlog'
                title = 'Backlog'
                color = '#0c66e4'
            },
            @{
                id = 'review'
                title = 'Review'
                color = '#d34b69'
            }
        )) {
            $children = @(1..8 | ForEach-Object { "$($column.id)-$_" })
            $board[$column.id] = @{
                id = $column.id
                title = $column.title
                parentId = 'root'
                children = $children
                totalChildrenCount = 80
                totalItemsCount = 80
                content = @{ color = $column.color }
            }
            foreach ($number in 1..8) {
                $cardId = "$($column.id)-$number"
                $board[$cardId] = @{
                    id = $cardId
                    title = "$($column.title) task $number"
                    parentId = $column.id
                    children = @()
                    totalChildrenCount = 0
                    type = 'card'
                    content = @{
                        description = 'Loaded from the initial board data.'
                        category = $column.title
                        priority = 'medium'
                        assignee = 'Alex Morgan'
                    }
                }
            }
        }

        $boardParameters = @{
            Id = 'infinite-board'
            Data = $board
            Preset = 'InfiniteScroll'
            Height = '650px'
            PageSize = 20
            Virtualization = $true
            OnLoadMore = {
                $request = $EventData | ConvertFrom-Json -AsHashtable
                $cards = for ($number = 1; $number -le 80; $number++) {
                    $cardId = "$($request.columnId)-$number"
                    if ($cardId -notin @($request.loadedIds)) {
                        @{
                            id = $cardId
                            title = "$($request.columnId) loaded task $number"
                            parentId = $request.columnId
                            children = @()
                            totalChildrenCount = 0
                            type = 'card'
                            content = @{
                                description = 'Returned by OnLoadMore.'
                                category = $request.columnId
                                priority = 'low'
                                assignee = 'Jordan Lee'
                            }
                        }
                    }
                }
                $result = @{
                    requestId = $request.requestId
                    columnId = $request.columnId
                    cards = @($cards | Select-Object -First $request.pageSize)
                    totalChildrenCount = 80
                }
                Set-UDElement -Id $request.componentId -Properties @{ loadResult = $result }
            }
        }

        New-UDKanbanKit @boardParameters
    }
}

New-UDApp @appParameters
