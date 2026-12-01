Set-StrictMode -Version 2.0
$VerbosePreference = 'SilentlyContinue'

function Get-SystemDriveBitLockerSummary {
    param([string]$MountPoint = $env:SystemDrive)
    try {
        $bdeLines = @((Invoke-ToolkitNativeCommand -FilePath "$env:SystemRoot\System32\manage-bde.exe" -Arguments @('-status', $MountPoint)).Output)
        $prot = ($bdeLines | Where-Object { $_ -match 'Protection Status:' } | Select-Object -First 1)
        $pctE = ($bdeLines | Where-Object { $_ -match 'Percentage Encrypted:' } | Select-Object -First 1)
        $pStr = if ($prot) { $prot.Trim() } else { 'Status unavailable' }
        $eStr = if ($pctE) { ' | ' + $pctE.Trim() } else { '' }
        return ($MountPoint + ' ' + $pStr + $eStr)
    } catch {
        return 'manage-bde.exe unavailable.'
    }
}
