Set-StrictMode -Version 2.0
$VerbosePreference = 'SilentlyContinue'

function Get-PhysicalDiskSummary {
    [object[]]$physDisks = @()
    try {
        $physDisks = @(Get-PhysicalDisk -ErrorAction Stop | Sort-Object -Property DeviceId)
    } catch {
        Write-ToolkitDebugOnly ('[WARN] Get-PhysicalDisk failed: ' + $_.Exception.Message)
    }
    return $physDisks
}
