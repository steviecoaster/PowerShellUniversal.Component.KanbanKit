$Script:AssetId = $null
$assetServiceType = 'UniversalDashboard.Services.AssetService' -as [type]

if ($assetServiceType) {
    $publicPath = Join-Path $PSScriptRoot 'public'
    if (Test-Path $publicPath) {
        Get-ChildItem -LiteralPath $publicPath -Filter '*.js' -File | ForEach-Object {
            $asset = [UniversalDashboard.Services.AssetService]::Instance.RegisterAsset($_.FullName)
            if ($_.Name -match '^index\..*\.bundle\.js$') {
                $Script:AssetId = $asset
            }
        }
    }
}

$Public = @(Get-ChildItem -Path (Join-Path $PSScriptRoot 'public' '*.ps1') -ErrorAction SilentlyContinue)
$Private = @(Get-ChildItem -Path (Join-Path $PSScriptRoot 'private' '*.ps1') -ErrorAction SilentlyContinue)

foreach ($import in @($Public + $Private)) {
    try {
        . $import.FullName
    }
    catch {
        Write-Error -Message "Failed to import function $($import.FullName): $($_.Exception.Message)"
    }
}

