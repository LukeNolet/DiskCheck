# ============================================================================
# Component : Check-StorageReliability
# Version   : 3.5.0
# Requires  : Windows PowerShell 5.1 or PowerShell 7.x, Set-StrictMode 2.0 safe
# Depends on: components/shared/Toolkit-SafeHelpers.ps1, Toolkit-Log.ps1
# Purpose   : Read the storage reliability counters (Get-StorageReliabilityCounter)
#             for one physical disk: temperature, wear, uncorrected read and
#             write errors, power-on hours. Read-only. Many USB and RAID
#             controllers do not report these counters.
# ============================================================================
Set-StrictMode -Version 2.0

function Get-DcDiskReliabilitySummary {
    param([Parameter(Mandatory = $true)]$PhysicalDisk)
    try {
        $rel = Get-StorageReliabilityCounter -PhysicalDisk $PhysicalDisk -ErrorAction Stop
        return [PSCustomObject]@{
            Supported    = $true
            Temperature  = Get-ToolkitSafeProperty -InputObject $rel -PropertyName 'Temperature' -DefaultValue 'N/A'
            Wear         = Get-ToolkitSafeProperty -InputObject $rel -PropertyName 'Wear' -DefaultValue 'N/A'
            ReadErrors   = Get-ToolkitSafeProperty -InputObject $rel -PropertyName 'ReadErrorsUncorrected' -DefaultValue 'N/A'
            WriteErrors  = Get-ToolkitSafeProperty -InputObject $rel -PropertyName 'WriteErrorsUncorrected' -DefaultValue 'N/A'
            PowerOnHours = Get-ToolkitSafeProperty -InputObject $rel -PropertyName 'PowerOnHours' -DefaultValue 'N/A'
        }
    } catch {
        Write-ToolkitDebugOnly ('[DEBUG] Get-StorageReliabilityCounter skipped on disk ' + $PhysicalDisk.DeviceId + ': ' + $_.Exception.Message)
        return [PSCustomObject]@{ Supported = $false; Temperature = 'N/A'; Wear = 'N/A'; ReadErrors = 'N/A'; WriteErrors = 'N/A'; PowerOnHours = 'N/A' }
    }
}

function Get-DcDiskReliabilityLevel {
    # Uncorrected read/write errors are critical. Wear at 80 percent or more, or a
    # temperature of 65 C or more, is a warning. Values that are not numbers are ignored.
    param($Reliability)
    $num = { param($v) ([string]$v -match '^\d+$') }
    if ((& $num $Reliability.ReadErrors) -and [int64]$Reliability.ReadErrors -gt 0) { return 'Critical' }
    if ((& $num $Reliability.WriteErrors) -and [int64]$Reliability.WriteErrors -gt 0) { return 'Critical' }
    if ((& $num $Reliability.Wear) -and [int]$Reliability.Wear -ge 80) { return 'Warning' }
    if ((& $num $Reliability.Temperature) -and [int]$Reliability.Temperature -ge 65) { return 'Warning' }
    return 'OK'
}
