Set-StrictMode -Version 2.0
$VerbosePreference = 'SilentlyContinue'

function Get-DiskReliabilitySummary {
    param([Parameter(Mandatory)]$PhysicalDisk)
    try {
        $rel = Get-StorageReliabilityCounter -PhysicalDisk $PhysicalDisk -ErrorAction Stop
        $temp = Get-SafeProp $rel 'Temperature' 'N/A'
        $wear = Get-SafeProp $rel 'Wear' 'N/A'
        $rErr = Get-SafeProp $rel 'ReadErrorsUncorrected' 0
        $wErr = Get-SafeProp $rel 'WriteErrorsUncorrected' 0
        $poh  = Get-SafeProp $rel 'PowerOnHours' 'N/A'
        return [PSCustomObject]@{
            Supported    = $true
            Temperature  = $temp
            Wear         = $wear
            ReadErrors   = $rErr
            WriteErrors  = $wErr
            PowerOnHours = $poh
        }
    } catch {
        if (Get-Command -Name 'Write-ToolkitDebug' -ErrorAction SilentlyContinue) {
            Write-ToolkitDebug -Level 'DEBUG' ('Get-StorageReliabilityCounter skipped on Disk ' + $PhysicalDisk.DeviceId + ': ' + $_.Exception.Message)
        }
        return [PSCustomObject]@{ Supported = $false; Temperature = 'N/A'; Wear = 'N/A'; ReadErrors = 0; WriteErrors = 0; PowerOnHours = 'N/A' }
    }
}
