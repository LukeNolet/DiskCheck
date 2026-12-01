Set-StrictMode -Version 2.0
$VerbosePreference = 'SilentlyContinue'

function Get-PhysicalDiskSummary {
    [object[]]$physDisks = @()
    try {
        # Sort numerically on DeviceId (string property) so Disk 2 precedes Disk 10
        $physDisks = @(Get-PhysicalDisk -ErrorAction Stop | Sort-Object -Property @{
            Expression = {
                $num = 0
                if ([int]::TryParse([string]$_.DeviceId, [ref]$num)) { $num } else { [int]::MaxValue }
            }
        }, DeviceId)
    } catch {
        if (Get-Command -Name 'Write-ToolkitDebug' -ErrorAction SilentlyContinue) {
            Write-ToolkitDebug -Level 'WARN' ('Get-PhysicalDisk failed: ' + $_.Exception.Message)
        }
    }
    return $physDisks
}