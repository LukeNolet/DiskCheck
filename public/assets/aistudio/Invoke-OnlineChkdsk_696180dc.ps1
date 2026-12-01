Set-StrictMode -Version 2.0
$VerbosePreference = 'SilentlyContinue'

function Invoke-SafeOnlineChkdskScan {
    param([string]$DriveLetter = $env:SystemDrive)
    # Microsoft Learn: chkdsk /scan is NTFS-only (fails on ReFS/FAT32)
    $fsType = 'Unknown'
    try {
        $vol = Get-CimInstance -ClassName Win32_Volume -Filter ("DriveLetter='" + $DriveLetter + "'") -ErrorAction SilentlyContinue
        $fsType = [string](Get-SafeProp $vol 'FileSystem' 'Unknown')
    } catch {}
    if ($fsType -ne 'NTFS') {
        return [PSCustomObject]@{ Skipped = $true; FileSystem = $fsType; ExitCode = 0 }
    }
    $chkOut = @(& "$env:SystemRoot\System32\chkdsk.exe" $DriveLetter /scan 2>&1)
    $chkRc  = $LASTEXITCODE
    if (Get-Command -Name 'Write-ToolkitDebug' -ErrorAction SilentlyContinue) {
        foreach ($cl in $chkOut) { Write-ToolkitDebug -Level 'DEBUG' ('[chkdsk /scan] ' + [string]$cl) }
    }
    return [PSCustomObject]@{ Skipped = $false; FileSystem = $fsType; ExitCode = $chkRc }
}
