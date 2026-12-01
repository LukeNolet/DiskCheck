Set-StrictMode -Version 2.0
$VerbosePreference = 'SilentlyContinue'

function Invoke-SafeOnlineChkdskScan {
    param([string]$DriveLetter = $env:SystemDrive)
    # Microsoft Learn: chkdsk /scan is NTFS-only (fails on ReFS/FAT32)
    $fsType = 'Unknown'
    try {
        $vol = Get-CimInstance -ClassName Win32_Volume -Filter ("DriveLetter='" + $DriveLetter + "'") -ErrorAction SilentlyContinue
        $fsType = [string](Get-ToolkitSafeProperty -InputObject $vol -PropertyName 'FileSystem' -DefaultValue 'Unknown')
    } catch {}
    if ($fsType -ne 'NTFS') {
        return [PSCustomObject]@{ Skipped = $true; FileSystem = $fsType; ExitCode = 0 }
    }
    # Invoke-ToolkitNativeCommand: stderr cannot throw NativeCommandError under ErrorActionPreference=Stop
    $chkRes = Invoke-ToolkitNativeCommand -FilePath "$env:SystemRoot\System32\chkdsk.exe" -Arguments @($DriveLetter, '/scan')
    $chkRc  = $chkRes.ExitCode
    foreach ($cl in $chkRes.Output) { Write-ToolkitDebugOnly ('[DEBUG] [chkdsk /scan] ' + [string]$cl) }
    return [PSCustomObject]@{ Skipped = $false; FileSystem = $fsType; ExitCode = $chkRc }
}
