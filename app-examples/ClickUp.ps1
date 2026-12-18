Import-Module PowerShellUniversal.Component.KanbanKit

$appParameters = @{
    Title = 'ClickUp-style Kanban'
    Content = {
        $board = @{
            root = @{
                id = 'root'
                title = 'Engineering sprint'
                parentId = $null
                children = @('todo', 'doing', 'done')
                totalChildrenCount = 3
            }
            todo = @{
                id = 'todo'
                title = 'To do'
                parentId = 'root'
                children = @('task-1', 'task-2')
                totalChildrenCount = 2
                content = @{ color = '#087f8c' }
            }
            doing = @{
                id = 'doing'
                title = 'In progress'
                parentId = 'root'
                children = @('task-3')
                totalChildrenCount = 1
                content = @{ color = '#d49b0b' }
            }
            done = @{
                id = 'done'
                title = 'Done'
                parentId = 'root'
                children = @()
                totalChildrenCount = 0
                content = @{ color = '#21834d' }
            }
            'task-1' = @{
                id = 'task-1'
                title = 'Add audit logging'
                parentId = 'todo'
                children = @()
                totalChildrenCount = 0
                type = 'card'
                content = @{
                    description = 'Record administrative actions.'
                    priority = 'high'
                    assignee = 'Alex Morgan'
                    dueDate = '2026-12-22'
                    category = 'Security'
                    avatarColor = '#d3eaf9'
                }
            }
            'task-2' = @{
                id = 'task-2'
                title = 'Update API tests'
                parentId = 'todo'
                children = @()
                totalChildrenCount = 0
                type = 'card'
                content = @{
                    description = 'Cover pagination and validation.'
                    priority = 'medium'
                    assignee = 'Jordan Lee'
                    dueDate = '2026-12-24'
                    category = 'Testing'
                    avatarColor = '#d3f1df'
                }
            }
            'task-3' = @{
                id = 'task-3'
                title = 'Review deployment plan'
                parentId = 'doing'
                children = @()
                totalChildrenCount = 0
                type = 'card'
                content = @{
                    description = 'Confirm rollback and monitoring.'
                    priority = 'urgent'
                    assignee = 'Sam Rivera'
                    dueDate = '2026-12-20'
                    category = 'Operations'
                    avatarColor = '#fff0c2'
                }
            }
        }

        $settingsEndpoint = New-UDEndpoint -Endpoint {
            Hide-UDModal -All
            $settings = Get-KanbanKitSettings
            $Cache:KanbanKitSqliteDraft = @{
                DatabasePath = [string]$settings.DatabasePath
            }
            $Cache:KanbanKitSqlServerDraft = @{
                Server = [string]$settings.SqlServer.Server
                Database = [string]$settings.SqlServer.Database
                User = [string]$settings.SqlServer.User
                Password = [string]$settings.SqlServer.Password
                IntegratedSecurity = [bool]$settings.SqlServer.IntegratedSecurity
                Encrypt = [bool]$settings.SqlServer.Encrypt
                TrustServerCertificate = [bool]$settings.SqlServer.TrustServerCertificate
            }
            $Cache:KanbanKitPostgresDraft = @{
                Host = [string]$settings.Postgres.Host
                Port = [int]$settings.Postgres.Port
                Database = [string]$settings.Postgres.Database
                User = [string]$settings.Postgres.User
                Password = [string]$settings.Postgres.Password
                SSLMode = [string]$settings.Postgres.SSLMode
            }

            $makeFieldEndpoint = {
                param(
                    [Parameter(Mandatory)]
                    [string]$Draft,

                    [Parameter(Mandatory)]
                    [string]$Property,

                    [Parameter()]
                    [bool]$Boolean
                )

                $script = @"
                `$value = [string]`$EventData
                try {
                    `$payload = `$EventData | ConvertFrom-Json -AsHashtable -ErrorAction Stop
                    if (`$payload.Contains('value')) {
                        `$value = [string]`$payload.value
                    }
                    elseif (`$payload.Contains('checked')) {
                        `$value = [bool]`$payload.checked
                    }
                }
                catch {
                }

                if (`$Boolean) {
                    `$value = [bool]`$value
                }
                if ('$Draft' -eq 'SQLite') {
                    `$Cache:KanbanKitSqliteDraft['$Property'] = `$value
                    try {
                        `$settingsParameters = @{
                            Provider = 'SQLite'
                            DatabasePath = [string]`$Cache:KanbanKitSqliteDraft.DatabasePath
                        }

                        Set-KanbanKitSettings @settingsParameters
                    }
                    catch {
                    }
                }
                elseif ('$Draft' -eq 'SQLServer') {
                    `$Cache:KanbanKitSqlServerDraft['$Property'] = `$value
                    try {
                        `$settingsParameters = @{
                            Provider = 'SQLServer'
                            SqlServer = @{
                                Server = [string]`$Cache:KanbanKitSqlServerDraft.Server
                                Database = [string]`$Cache:KanbanKitSqlServerDraft.Database
                                User = [string]`$Cache:KanbanKitSqlServerDraft.User
                                Password = [string]`$Cache:KanbanKitSqlServerDraft.Password
                                IntegratedSecurity = [bool]`$Cache:KanbanKitSqlServerDraft.IntegratedSecurity
                                Encrypt = [bool]`$Cache:KanbanKitSqlServerDraft.Encrypt
                                TrustServerCertificate = [bool]`$Cache:KanbanKitSqlServerDraft.TrustServerCertificate
                            }
                        }

                        Set-KanbanKitSettings @settingsParameters
                    }
                    catch {
                    }
                }
                else {
                    `$Cache:KanbanKitPostgresDraft['$Property'] = `$value
                    try {
                        `$settingsParameters = @{
                            Provider = 'Postgres'
                            Postgres = @{
                                Host = [string]`$Cache:KanbanKitPostgresDraft.Host
                                Port = [int]`$Cache:KanbanKitPostgresDraft.Port
                                Database = [string]`$Cache:KanbanKitPostgresDraft.Database
                                User = [string]`$Cache:KanbanKitPostgresDraft.User
                                Password = [string]`$Cache:KanbanKitPostgresDraft.Password
                                SSLMode = [string]`$Cache:KanbanKitPostgresDraft.SSLMode
                            }
                        }

                        Set-KanbanKitSettings @settingsParameters
                    }
                    catch {
                    }
                }
"@
                New-UDEndpoint -Endpoint ([scriptblock]::Create($script))
            }

            $sqliteDatabaseEndpoint = & $makeFieldEndpoint 'SQLite' 'DatabasePath' $false
            $sqlServerEndpoint = @{}
            foreach ($field in 'Server', 'Database', 'User', 'Password') {
                $sqlServerEndpoint[$field] = & $makeFieldEndpoint 'SQLServer' $field $false
            }
            $sqlServerEndpoint.IntegratedSecurity = & $makeFieldEndpoint 'SQLServer' 'IntegratedSecurity' $true
            $sqlServerEndpoint.Encrypt = & $makeFieldEndpoint 'SQLServer' 'Encrypt' $true
            $sqlServerEndpoint.TrustServerCertificate = & $makeFieldEndpoint 'SQLServer' 'TrustServerCertificate' $true
            $postgresEndpoint = @{}
            foreach ($field in 'Host', 'Port', 'Database', 'User', 'Password', 'SSLMode') {
                $postgresEndpoint[$field] = & $makeFieldEndpoint 'Postgres' $field $false
            }

            $selectedTabIndex = switch ([string]$settings.Provider) {
                'SQLServer' { 1 }
                'Postgres' { 2 }
                default { 0 }
            }
            $modalParameters = @{
                Header = {
                    New-UDStack -Direction 'row' -Spacing 2 -AlignItems 'center' -JustifyContent 'space-between' -FullWidth -Children {
                        New-UDStack -Direction 'column' -Spacing 0 -Children {
                            New-UDHeading -Text 'Datastore settings' -Size 5
                            New-UDTypography -Text 'Choose storage and connection details.' -Variant 'body2'
                        }
                    }
                }
                HeaderStyle = @{
                    padding = '20px 24px 16px'
                    borderBottom = '1px solid #e5e7eb'
                }
                ContentStyle = @{ padding = '16px 24px 20px' }
                Footer = {
                    New-UDStack -Direction 'row' -Spacing 2 -AlignItems 'center' -JustifyContent 'space-between' -FullWidth -Children {
                        New-UDTypography -Text 'Changes save automatically.' -Variant 'body2'
                    }
                }
                FooterStyle = @{
                    padding = '12px 24px'
                    borderTop = '1px solid #e5e7eb'
                }
                Style = @{
                    borderRadius = '8px'
                    overflow = 'hidden'
                }
                FullWidth = $true
                MaxWidth = 'md'
                Content = {
                    New-UDTabs -Id 'kanban-provider-tabs' -SelectedTabIndex $selectedTabIndex -Variant 'scrollable' -Tabs {
                        New-UDTab -Text 'SQLite' -Content {
                            New-UDHeading -Text 'Local database' -Size 6
                            New-UDTypography -Text 'Use one SQLite file for boards and cards.' -Variant 'body2'
                            $fieldParameters = @{
                                Id = 'databasePath'
                                Label = 'Database file'
                                Value = [string]$settings.DatabasePath
                                FullWidth = $true
                                Placeholder = 'C:\ProgramData\KanbanKit\kanban.db'
                                OnChange = $sqliteDatabaseEndpoint
                            }

                            New-UDTextbox @fieldParameters
                        }
                        New-UDTab -Text 'SQL Server' -Content {
                            New-UDHeading -Text 'SQL Server connection' -Size 6
                            New-UDTypography -Text 'Configure the server and authentication used by the workspace.' -Variant 'body2'
                            $fieldParameters = @{
                                Id = 'sqlServer'
                                Label = 'Server'
                                Value = [string]$settings.SqlServer.Server
                                FullWidth = $true
                                OnChange = $sqlServerEndpoint.Server
                            }

                            New-UDTextbox @fieldParameters
                            $fieldParameters = @{
                                Id = 'sqlDatabase'
                                Label = 'Database'
                                Value = [string]$settings.SqlServer.Database
                                FullWidth = $true
                                OnChange = $sqlServerEndpoint.Database
                            }

                            New-UDTextbox @fieldParameters
                            $fieldParameters = @{
                                Id = 'sqlUser'
                                Label = 'User'
                                Value = [string]$settings.SqlServer.User
                                FullWidth = $true
                                OnChange = $sqlServerEndpoint.User
                            }

                            New-UDTextbox @fieldParameters
                            $fieldParameters = @{
                                Id = 'sqlPassword'
                                Label = 'Password'
                                Type = 'password'
                                Value = [string]$settings.SqlServer.Password
                                FullWidth = $true
                                Attributes = @{ autocomplete = 'new-password' }
                                OnChange = $sqlServerEndpoint.Password
                            }

                            New-UDTextbox @fieldParameters
                            $fieldParameters = @{
                                Id = 'sqlIntegratedSecurity'
                                Label = 'Use integrated security'
                                Checked = [bool]$settings.SqlServer.IntegratedSecurity
                                OnChange = $sqlServerEndpoint.IntegratedSecurity
                            }

                            New-UDCheckBox @fieldParameters
                            $fieldParameters = @{
                                Id = 'sqlEncrypt'
                                Label = 'Encrypt connection'
                                Checked = [bool]$settings.SqlServer.Encrypt
                                OnChange = $sqlServerEndpoint.Encrypt
                            }

                            New-UDCheckBox @fieldParameters
                            $fieldParameters = @{
                                Id = 'sqlTrustServerCertificate'
                                Label = 'Trust server certificate'
                                Checked = [bool]$settings.SqlServer.TrustServerCertificate
                                OnChange = $sqlServerEndpoint.TrustServerCertificate
                            }

                            New-UDCheckBox @fieldParameters
                        }
                        New-UDTab -Text 'Postgres' -Content {
                            New-UDHeading -Text 'Postgres connection' -Size 6
                            New-UDTypography -Text 'Configure host, database, credentials, and TLS behavior.' -Variant 'body2'
                            $fieldParameters = @{
                                Id = 'postgresHost'
                                Label = 'Host'
                                Value = [string]$settings.Postgres.Host
                                FullWidth = $true
                                OnChange = $postgresEndpoint.Host
                            }

                            New-UDTextbox @fieldParameters
                            $fieldParameters = @{
                                Id = 'postgresPort'
                                Label = 'Port'
                                Value = [string]$settings.Postgres.Port
                                FullWidth = $true
                                OnChange = $postgresEndpoint.Port
                            }

                            New-UDTextbox @fieldParameters
                            $fieldParameters = @{
                                Id = 'postgresDatabase'
                                Label = 'Database'
                                Value = [string]$settings.Postgres.Database
                                FullWidth = $true
                                OnChange = $postgresEndpoint.Database
                            }

                            New-UDTextbox @fieldParameters
                            $fieldParameters = @{
                                Id = 'postgresUser'
                                Label = 'User'
                                Value = [string]$settings.Postgres.User
                                FullWidth = $true
                                OnChange = $postgresEndpoint.User
                            }

                            New-UDTextbox @fieldParameters
                            $fieldParameters = @{
                                Id = 'postgresPassword'
                                Label = 'Password'
                                Type = 'password'
                                Value = [string]$settings.Postgres.Password
                                FullWidth = $true
                                Attributes = @{ autocomplete = 'new-password' }
                                OnChange = $postgresEndpoint.Password
                            }

                            New-UDTextbox @fieldParameters
                            $fieldParameters = @{
                                Id = 'postgresSSLMode'
                                Label = 'SSL mode'
                                DefaultValue = [string]$settings.Postgres.SSLMode
                                FullWidth = $true
                                OnChange = $postgresEndpoint.SSLMode
                                Option = {
                                    New-UDSelectOption -Name 'Disable' -Value 'Disable'
                                    New-UDSelectOption -Name 'Prefer' -Value 'Prefer'
                                    New-UDSelectOption -Name 'Require' -Value 'Require'
                                    New-UDSelectOption -Name 'VerifyFull' -Value 'VerifyFull'
                                }
                            }

                            New-UDSelect @fieldParameters
                        }
                    }
                }
            }

            Show-UDModal @modalParameters
        }

        $appBarParameters = @{
            Id = 'clickup-app-bar'
            DisableThemeToggle = $true
            Children = {
                New-UDStack -Direction 'row' -AlignItems 'center' -Spacing 2 -FullWidth -Children {
                    New-UDHeading -Text 'Engineering sprint' -Size 4
                    New-UDStack -Direction 'row' -AlignItems 'center' -Spacing 1 -Children {
                        New-UDSelect -Id 'board-selector' -Label 'Board' -DefaultValue 'engineering-sprint' -Option {
                            New-UDSelectOption -Name 'Engineering sprint' -Value 'engineering-sprint'
                        }
                        New-UDIconButton -Icon (New-UDIcon -Icon 'Cog') -OnClick $settingsEndpoint
                    }
                }
            }
        }

        New-UDAppBar @appBarParameters

        $boardParameters = @{
            Id = 'clickup-board'
            Data = $board
            Preset = 'ClickUp'
            Height = 'calc(100vh - 64px)'
            Virtualization = $true
            CardsGap = 6
        }

        New-UDKanbanKit @boardParameters
    }
}

New-UDApp @appParameters
