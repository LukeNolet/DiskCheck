# ============================================================================
# Component : Check-VolumesDirtyBit
# Version   : 3.2.0
# Requires  : Windows PowerShell 5.1 or PowerShell 7.x, Set-StrictMode 2.0 safe
# Depends on: components/shared/Toolkit-SafeHelpers.ps1, Toolkit-Log.ps1
# Purpose   : Fixed volumes with a drive letter: file system, free space and the
#             dirty bit (Win32_Volume.DirtyBitSet, with "fsutil dirty query" as
#             a fallback when WMI does not report it). Read-only.
# ============================================================================
Set-StrictMode -Version 2.0

function Get-FsutilDirtyState {
    # fsutil prints "Volume - C: is Dirty" or "Volume - C: is NOT Dirty" on English
    # Windows. Other languages are not parsed and return $null (unverified).
    param([string]$DriveLetter)
    $res = Invoke-ToolkitNativeCommand -FilePath (Join-Path ([Environment]::SystemDirectory) 'fsutil.exe') -Arguments @('dirty', 'query', $DriveLetter)
    $out = ($res.Output -join ' ')
    Write-ToolkitDebugOnly ('[DEBUG] fsutil dirty query ' + $DriveLetter + ' (rc=' + $res.ExitCode + ') => ' + $out)
    if ($out -match '\bis NOT Dirty\b') { return $false }
    if ($out -match '\bis Dirty\b') { return $true }
    return $null
}

function Get-FixedVolumeDirtySummary {
    $results = New-Object System.Collections.Generic.List[object]
    [object[]]$vols = @(Get-CimInstance -ClassName Win32_Volume -Filter 'DriveType=3' -ErrorAction SilentlyContinue |
        Where-Object { -not [string]::IsNullOrWhiteSpace($_.DriveLetter) } | Sort-Object DriveLetter)
    foreach ($v in $vols) {
        $dl     = [string]$v.DriveLetter
        $cap    = [double](Get-ToolkitSafeProperty -InputObject $v -PropertyName 'Capacity' -DefaultValue 0)
        $free   = [double](Get-ToolkitSafeProperty -InputObject $v -PropertyName 'FreeSpace' -DefaultValue 0)
        # A locked BitLocker data volume or an unformatted volume reports no capacity:
        # FreePct is then $null (not readable), not 0 percent free.
        $pct    = if ($cap -gt 0) { [math]::Round((($free / $cap) * 100), 1) } else { $null }
        $dirty  = Get-ToolkitSafeProperty -InputObject $v -PropertyName 'DirtyBitSet' -DefaultValue $null
        $source = 'Win32_Volume'
        if ($null -eq $dirty) {
            $dirty = Get-FsutilDirtyState -DriveLetter $dl
            $source = 'fsutil'
        }
        $results.Add([PSCustomObject]@{
            DriveLetter = $dl
            FileSystem  = [string](Get-ToolkitSafeProperty -InputObject $v -PropertyName 'FileSystem' -DefaultValue 'Unknown')
            CapacityGB  = [math]::Round(($cap / 1GB), 1)
            FreeGB      = [math]::Round(($free / 1GB), 1)
            FreePct     = $pct
            DirtyBitSet = $dirty
            DirtySource = $source
        })
    }
    return @($results)
}

function Get-VolumeHealthLevel {
    # Dirty bit set or less than 10 percent free is critical. Less than 15 percent free,
    # a dirty bit that could not be read, or free space that could not be read is a warning.
    param([Parameter(Mandatory = $true)]$Volume)
    if ($Volume.DirtyBitSet -eq $true) { return 'Critical' }
    if ($null -ne $Volume.FreePct -and $Volume.FreePct -lt 10) { return 'Critical' }
    if ($null -eq $Volume.FreePct -or $Volume.FreePct -lt 15 -or $null -eq $Volume.DirtyBitSet) { return 'Warning' }
    return 'OK'
}
