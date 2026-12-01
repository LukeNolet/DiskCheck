Set-StrictMode -Version 2.0
$VerbosePreference = 'SilentlyContinue'

function Invoke-SafeOnlineChkdskScan {
    param([string]$DriveLetter = $env:SystemDrive)
    $dl = $DriveLetter.Trim().TrimEnd('\')
    if ($dl -match '^[A-Za-z]$') { $dl = $dl + ':' }
    if ($dl -notmatch '^[A-Za-z]:$') {
        return [PSCustomObject]@{
            Skipped       = $true
            FileSystem    = 'InvalidDrive'
            ExitCode      = 0
            StatusMeaning = 'Invalid drive specifier'
        }
    }

    # Microsoft Learn: chkdsk /scan is NTFS-only (fails on ReFS/FAT32)
    $fsType = 'Unknown'
    try {
        $vol = Get-CimInstance -ClassName Win32_Volume -Filter ("DriveLetter='" + $dl + "'") -ErrorAction Stop
        $fsType = [string](Get-SafeProp $vol 'FileSystem' 'Unknown')
    } catch {
        try {
            $di = New-Object System.IO.DriveInfo($dl)
            if ($di.IsReady) { $fsType = [string]$di.DriveFormat }
        } catch {}
    }

    if ($fsType -ne 'NTFS') {
        return [PSCustomObject]@{
            Skipped       = $true
            FileSystem    = $fsType
            ExitCode      = 0
            StatusMeaning = 'Skipped (non-NTFS volume)'
        }
    }

    # Guard native 2>&1 call against ErrorActionPreference=Stop terminating on stderr
    $chkOut  = @()
    $chkRc   = 3
    $prevEap = $ErrorActionPreference
    try {
        $ErrorActionPreference = 'Continue'
        $chkOut = @(& "$env:SystemRoot\System32\chkdsk.exe" $dl /scan 2>&1)
        $chkRc  = $LASTEXITCODE
    } finally {
        $ErrorActionPreference = $prevEap
    }

    if (Get-Command -Name 'Write-ToolkitDebug' -ErrorAction SilentlyContinue) {
        foreach ($cl in $chkOut) { Write-ToolkitDebug -Level 'DEBUG' ('[chkdsk /scan] ' + [string]$cl) }
    }

    # Official Microsoft Learn chkdsk exit code definitions
    $meaning = switch ($chkRc) {
        0 { 'No errors were found' }
        1 { 'Errors were found and fixed (or online spot-fix queued)' }
        2 { 'Disk cleanup performed or needed (/f not specified)' }
        3 { 'Could not check disk or errors could not be fixed without /f' }
        default { 'Unexpected chkdsk return code' }
    }

    return [PSCustomObject]@{
        Skipped       = $false
        FileSystem    = $fsType
        ExitCode      = $chkRc
        StatusMeaning = $meaning
    }
}