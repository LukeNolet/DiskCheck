# ============================================================================
# Component : Check-PhysicalDisks
# Version   : 3.5.0
# Requires  : Windows PowerShell 5.1 or PowerShell 7.x, Set-StrictMode 2.0 safe
# Depends on: components/shared/Toolkit-Log.ps1 (Write-ToolkitDebugOnly)
# Purpose   : List physical disks (Get-PhysicalDisk) and classify their health.
#             Read-only.
# ============================================================================
Set-StrictMode -Version 2.0

function Get-DcPhysicalDiskSummary {
    [object[]]$physDisks = @()
    try {
        $physDisks = @(Get-PhysicalDisk -ErrorAction Stop | Sort-Object -Property DeviceId)
    } catch {
        Write-ToolkitDebugOnly ('[WARN] Get-PhysicalDisk failed: ' + $_.Exception.Message)
    }
    return $physDisks
}

function Get-DcDiskHealthLevel {
    # HealthStatus is Healthy, Warning, Unhealthy or Unknown. Only Unhealthy is
    # critical; Unknown (common on USB bridges and some RAID controllers) is a warning.
    param([string]$HealthStatus)
    switch ($HealthStatus) {
        'Healthy'   { return 'OK' }
        'Unhealthy' { return 'Critical' }
        default     { return 'Warning' }
    }
}
