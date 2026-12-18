<#
.SYNOPSIS
Registers optional Kanban Kit HTTP routes in PowerShell Universal.

.DESCRIPTION
This file is not loaded by the module. Merge it into your PSU repository's
.universal/endpoints.ps1 file to register the routes. Add authorization checks
that fit your app before making these routes available to multiple users.
#>

Import-Module -Name PowerShellUniversal.Component.KanbanKit

$EndpointParameters = @{
    Url = '/api/kanban/settings'
    Method = 'GET'
    Authentication = $true
    Description = 'Get Kanban datastore settings.'
    Endpoint = {
        Get-KanbanKitSettings
    }
}

New-PSUEndpoint @EndpointParameters

$EndpointParameters = @{
    Url = '/api/kanban/settings'
    Method = 'PUT'
    Authentication = $true
    Description = 'Update Kanban datastore settings.'
    Endpoint = {
        $BodyData = $Body | ConvertFrom-Json

        $SettingsParameters = @{
            Provider = [string]$BodyData.provider
            DatabasePath = [string]$BodyData.databasePath
            SqlServer = [ordered]@{
                Server = [string]$BodyData.sqlServer.server
                Database = [string]$BodyData.sqlServer.database
                User = [string]$BodyData.sqlServer.user
                Password = [string]$BodyData.sqlServer.password
                IntegratedSecurity = [bool]$BodyData.sqlServer.integratedSecurity
                Encrypt = [bool]$BodyData.sqlServer.encrypt
                TrustServerCertificate = [bool]$BodyData.sqlServer.trustServerCertificate
            }
            Postgres = [ordered]@{
                Host = [string]$BodyData.postgres.host
                Port = [int]$BodyData.postgres.port
                Database = [string]$BodyData.postgres.database
                User = [string]$BodyData.postgres.user
                Password = [string]$BodyData.postgres.password
                SSLMode = [string]$BodyData.postgres.sslMode
            }
        }

        Set-KanbanKitSettings @SettingsParameters
    }
}

New-PSUEndpoint @EndpointParameters

$EndpointParameters = @{
    Url = '/api/kanban/settings/test'
    Method = 'POST'
    Authentication = $true
    Description = 'Test the configured Kanban datastore.'
    Endpoint = {
        Test-KanbanKitConnection
    }
}

New-PSUEndpoint @EndpointParameters

$EndpointParameters = @{
    Url = '/api/kanban/boards'
    Method = 'GET'
    Authentication = $true
    Description = 'List Kanban boards.'
    Endpoint = {
        Get-KanbanBoard
    }
}

New-PSUEndpoint @EndpointParameters

$EndpointParameters = @{
    Url = '/api/kanban/boards/:id'
    Method = 'GET'
    Authentication = $true
    Description = 'Get a Kanban board.'
    Endpoint = {
        Get-KanbanBoard -Id $Id
    }
}

New-PSUEndpoint @EndpointParameters

$EndpointParameters = @{
    Url = '/api/kanban/boards'
    Method = 'POST'
    Authentication = $true
    Description = 'Create a Kanban board.'
    Endpoint = {
        $BodyData = $Body | ConvertFrom-Json -AsHashtable
        $BoardParameters = @{
            Name = [string]$BodyData.name
            Id = [string]$BodyData.id
            Data = [System.Collections.IDictionary]$BodyData.data
            OwnerId = [string]$BodyData.ownerId
        }

        Add-KanbanBoard @BoardParameters
    }
}

New-PSUEndpoint @EndpointParameters

$EndpointParameters = @{
    Url = '/api/kanban/boards/:id'
    Method = 'PUT'
    Authentication = $true
    Description = 'Update a Kanban board.'
    Endpoint = {
        $BodyData = $Body | ConvertFrom-Json -AsHashtable
        $BoardParameters = @{
            Id = $Id
            Name = [string]$BodyData.name
            Data = [System.Collections.IDictionary]$BodyData.data
            OwnerId = [string]$BodyData.ownerId
        }

        Set-KanbanBoard @BoardParameters
    }
}

New-PSUEndpoint @EndpointParameters

$EndpointParameters = @{
    Url = '/api/kanban/boards/:id'
    Method = 'DELETE'
    Authentication = $true
    Description = 'Remove a Kanban board.'
    Endpoint = {
        Remove-KanbanBoard -Id $Id
    }
}

New-PSUEndpoint @EndpointParameters

$EndpointParameters = @{
    Url = '/api/kanban/boards/:boardId/columns'
    Method = 'GET'
    Authentication = $true
    Description = 'List board columns.'
    Endpoint = {
        Get-KanbanColumn -BoardId $BoardId
    }
}

New-PSUEndpoint @EndpointParameters

$EndpointParameters = @{
    Url = '/api/kanban/boards/:boardId/columns'
    Method = 'POST'
    Authentication = $true
    Description = 'Create a board column.'
    Endpoint = {
        $BodyData = $Body | ConvertFrom-Json -AsHashtable
        $ColumnParameters = @{
            BoardId = $BoardId
            Id = [string]$BodyData.id
            Title = [string]$BodyData.title
            Position = [int]$BodyData.position
            Content = [hashtable]$BodyData.content
        }

        Add-KanbanColumn @ColumnParameters
    }
}

New-PSUEndpoint @EndpointParameters

$EndpointParameters = @{
    Url = '/api/kanban/boards/:boardId/columns/:id'
    Method = 'PUT'
    Authentication = $true
    Description = 'Update a board column.'
    Endpoint = {
        $BodyData = $Body | ConvertFrom-Json -AsHashtable
        $ColumnParameters = @{
            BoardId = $BoardId
            Id = $Id
            Title = [string]$BodyData.title
            Content = [hashtable]$BodyData.content
        }

        Set-KanbanColumn @ColumnParameters
    }
}

New-PSUEndpoint @EndpointParameters

$EndpointParameters = @{
    Url = '/api/kanban/boards/:boardId/columns/:id'
    Method = 'DELETE'
    Authentication = $true
    Description = 'Remove a board column.'
    Endpoint = {
        Remove-KanbanColumn -BoardId $BoardId -Id $Id
    }
}

New-PSUEndpoint @EndpointParameters

$EndpointParameters = @{
    Url = '/api/kanban/boards/:boardId/cards'
    Method = 'GET'
    Authentication = $true
    Description = 'List board cards.'
    Endpoint = {
        Get-KanbanCard -BoardId $BoardId
    }
}

New-PSUEndpoint @EndpointParameters

$EndpointParameters = @{
    Url = '/api/kanban/boards/:boardId/cards'
    Method = 'POST'
    Authentication = $true
    Description = 'Create a board card.'
    Endpoint = {
        $BodyData = $Body | ConvertFrom-Json -AsHashtable
        $CardParameters = @{
            BoardId = $BoardId
            ColumnId = [string]$BodyData.columnId
            Id = [string]$BodyData.id
            Title = [string]$BodyData.title
            Content = [hashtable]$BodyData.content
            Position = [string]$BodyData.position
        }

        Add-KanbanCard @CardParameters
    }
}

New-PSUEndpoint @EndpointParameters

$EndpointParameters = @{
    Url = '/api/kanban/boards/:boardId/cards/:id'
    Method = 'PUT'
    Authentication = $true
    Description = 'Update a board card.'
    Endpoint = {
        $BodyData = $Body | ConvertFrom-Json -AsHashtable
        $CardParameters = @{
            BoardId = $BoardId
            Id = $Id
            Title = [string]$BodyData.title
            Content = [hashtable]$BodyData.content
            ColumnId = [string]$BodyData.columnId
        }

        Set-KanbanCard @CardParameters
    }
}

New-PSUEndpoint @EndpointParameters

$EndpointParameters = @{
    Url = '/api/kanban/boards/:boardId/cards/:id'
    Method = 'DELETE'
    Authentication = $true
    Description = 'Remove a board card.'
    Endpoint = {
        Remove-KanbanCard -BoardId $BoardId -Id $Id
    }
}

New-PSUEndpoint @EndpointParameters