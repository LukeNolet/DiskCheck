# ============================================================================
# Component : Invoke-OnlineChkdsk
# Version   : 3.5.0
# Requires  : Windows PowerShell 5.1 or PowerShell 7.x, Set-StrictMode 2.0 safe
# Depends on: components/shared/Toolkit-SafeHelpers.ps1, Toolkit-Activity.ps1
#             (Invoke-ToolkitProcessWithActivity)
# Purpose   : Online "chkdsk <drive> /scan" on an NTFS volume. The volume stays
#             online; nothing is repaired offline and no restart is scheduled.
#             The running indicator follows chkdsk's own percent output.
# Exit text : chkdsk 0 no errors found, 1 errors found and fixed, 2 disk cleanup
#             done or not done because /f was not given, 3 could not check the
#             disk or errors not fixed because /f was not given.
# ============================================================================
Set-StrictMode -Version 2.0

function Invoke-DcOnlineChkdskScan {
    param([string]$DriveLetter = $env:SystemDrive)
    $fsType = 'Unknown'
    try {
        $vol = Get-CimInstance -ClassName Win32_Volume -Filter ("DriveLetter='" + $DriveLetter + "'") -ErrorAction SilentlyContinue
        $fsType = [string](Get-ToolkitSafeProperty -InputObject $vol -PropertyName 'FileSystem' -DefaultValue 'Unknown')
    } catch { if (Get-Command Write-ToolkitDebugOnly -ErrorAction Ignore) { Write-ToolkitDebugOnly ('[DEBUG] Invoke-DcOnlineChkdskScan: ' + $_.Exception.Message) } }
    if ($fsType -ne 'NTFS') {
        return [PSCustomObject]@{ Skipped = $true; FileSystem = $fsType; ExitCode = 0; Level = 'OK'; Meaning = 'skipped' }
    }
    $exe = Join-Path ([Environment]::SystemDirectory) 'chkdsk.exe'
    $r = Invoke-ToolkitProcessWithActivity -FilePath $exe -ArgumentList @($DriveLetter, '/scan') -Label ('chkdsk ' + $DriveLetter + ' /scan') -Quiet
    foreach ($cl in @($r.Output)) { Write-ToolkitDebugOnly ('[DEBUG] [chkdsk /scan] ' + [string]$cl) }
    $code = [int]$r.ExitCode
    $meaning = switch ($code) {
        0 { 'no errors found' }
        1 { 'errors found and fixed' }
        2 { 'disk cleanup is pending' }
        3 { 'errors found that need an offline repair, or the disk could not be checked' }
        default { 'unexpected exit code' }
    }
    $level = switch ($code) { 0 { 'OK' } 1 { 'Warning' } 2 { 'Warning' } default { 'Critical' } }
    return [PSCustomObject]@{ Skipped = $false; FileSystem = $fsType; ExitCode = $code; Level = $level; Meaning = $meaning; Duration = $r.DurationText }
}
