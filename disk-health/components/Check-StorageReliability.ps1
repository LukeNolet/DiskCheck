Set-StrictMode -Version 2.0
$VerbosePreference = 'SilentlyContinue'

function Get-DiskReliabilitySummary {
    param([Parameter(Mandatory)]$PhysicalDisk)
    try {
        $rel = Get-StorageReliabilityCounter -PhysicalDisk $PhysicalDisk -ErrorAction Stop
        $temp = Get-ToolkitSafeProperty -InputObject $rel -PropertyName 'Temperature' -DefaultValue 'N/A'
        $wear = Get-ToolkitSafeProperty -InputObject $rel -PropertyName 'Wear' -DefaultValue 'N/A'
        $rErr = Get-ToolkitSafeProperty -InputObject $rel -PropertyName 'ReadErrorsUncorrected' -DefaultValue 0
        $wErr = Get-ToolkitSafeProperty -InputObject $rel -PropertyName 'WriteErrorsUncorrected' -DefaultValue 0
        $poh  = Get-ToolkitSafeProperty -InputObject $rel -PropertyName 'PowerOnHours' -DefaultValue 'N/A'
        return [PSCustomObject]@{
            Supported    = $true
            Temperature  = $temp
            Wear         = $wear
            ReadErrors   = $rErr
            WriteErrors  = $wErr
            PowerOnHours = $poh
        }
    } catch {
        Write-ToolkitDebugOnly ('[DEBUG] Get-StorageReliabilityCounter skipped on Disk ' + $PhysicalDisk.DeviceId + ': ' + $_.Exception.Message)
        return [PSCustomObject]@{ Supported = $false; Temperature = 'N/A'; Wear = 'N/A'; ReadErrors = 0; WriteErrors = 0; PowerOnHours = 'N/A' }
    }
}
