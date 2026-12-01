Set-StrictMode -Version 2.0
$VerbosePreference = 'SilentlyContinue'

function Get-DiskReliabilitySummary {
    param([Parameter(Mandatory)]$PhysicalDisk)
    try {
        $rel     = Get-StorageReliabilityCounter -PhysicalDisk $PhysicalDisk -ErrorAction Stop
        $temp    = Get-SafeProp $rel 'Temperature' 'N/A'
        $tempMax = Get-SafeProp $rel 'TemperatureMax' 'N/A'
        $wear    = Get-SafeProp $rel 'Wear' 'N/A'
        $rErr    = Get-SafeProp $rel 'ReadErrorsUncorrected' 'N/A'
        $wErr    = Get-SafeProp $rel 'WriteErrorsUncorrected' 'N/A'
        $poh     = Get-SafeProp $rel 'PowerOnHours' 'N/A'
        return [PSCustomObject]@{
            Supported      = $true
            Temperature    = $temp
            TemperatureMax = $tempMax
            Wear           = $wear
            ReadErrors     = $rErr
            WriteErrors    = $wErr
            PowerOnHours   = $poh
        }
    } catch {
        $devId = [string](Get-SafeProp $PhysicalDisk 'DeviceId' '?')
        if (Get-Command -Name 'Write-ToolkitDebug' -ErrorAction SilentlyContinue) {
            Write-ToolkitDebug -Level 'DEBUG' ('Get-StorageReliabilityCounter skipped on Disk ' + $devId + ': ' + $_.Exception.Message)
        }
        return [PSCustomObject]@{
            Supported      = $false
            Temperature    = 'N/A'
            TemperatureMax = 'N/A'
            Wear           = 'N/A'
            ReadErrors     = 'N/A'
            WriteErrors    = 'N/A'
            PowerOnHours   = 'N/A'
        }
    }
}