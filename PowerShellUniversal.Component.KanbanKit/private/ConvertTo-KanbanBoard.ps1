function ConvertTo-KanbanBoard {
    [CmdletBinding()]
    param(
        [Parameter(Mandatory)]
        $Row
    )

    $data = ConvertFrom-Json -InputObject ([string]$Row.Data) -AsHashtable
    [pscustomobject]@{
        Id = [string]$Row.Id
        Name = [string]$Row.Name
        OwnerId = [string]$Row.OwnerId
        Data = $data
    }
}
