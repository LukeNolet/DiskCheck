# ============================================================================
# Component : Check-VolumesDirtyBit
# Version   : 3.5.0
# Requires  : Windows PowerShell 5.1 or PowerShell 7.x, Set-StrictMode 2.0 safe
# Depends on: components/shared/Toolkit-SafeHelpers.ps1, Toolkit-Log.ps1
# Purpose   : Fixed volumes with a drive letter: file system, free space and the
#             dirty bit (Win32_Volume.DirtyBitSet; when WMI does not report it,
#             FSCTL_IS_VOLUME_DIRTY, which reads the same in every language, and
#             "fsutil dirty query" text on English Windows last). Read-only.
# ============================================================================
Set-StrictMode -Version 2.0

function Get-DcVolumeDirtyBitNative {
    # Asks the file system directly with FSCTL_IS_VOLUME_DIRTY (DeviceIoControl on the
    # volume handle \\.\C:). The answer is a flag, not text, so it is the same in every
    # display language. Needs Administrator to open the volume. Returns $true, $false,
    # or $null when the volume cannot be opened or the call fails.
    param([string]$DriveLetter)
    $dl = ([string]$DriveLetter).Trim().TrimEnd('\')
    if ($dl -notmatch '^[A-Za-z]:$') { return $null }
    try {
        if (-not ('DiskCheck.VolumeDirtyNative' -as [type])) {
            Add-Type -ErrorAction Stop -TypeDefinition @'
using System;
using System.Runtime.InteropServices;
namespace DiskCheck {
    public static class VolumeDirtyNative {
        [DllImport("kernel32.dll", CharSet = CharSet.Unicode, SetLastError = true)]
        private static extern IntPtr CreateFileW(string name, uint access, uint share, IntPtr sa, uint disposition, uint flags, IntPtr template);
        [DllImport("kernel32.dll", SetLastError = true)]
        private static extern bool DeviceIoControl(IntPtr h, uint code, IntPtr inBuf, uint inSize, out uint outBuf, uint outSize, out uint returned, IntPtr overlapped);
        [DllImport("kernel32.dll", SetLastError = true)]
        private static extern bool CloseHandle(IntPtr h);
        // Returns 1 dirty, 0 clean, -1 when the volume could not be opened or queried.
        public static int Query(string volumePath) {
            const uint GENERIC_READ = 0x80000000, SHARE_RW = 0x3, OPEN_EXISTING = 3;
            const uint FSCTL_IS_VOLUME_DIRTY = 0x00090078, VOLUME_IS_DIRTY = 0x1;
            IntPtr h = CreateFileW(volumePath, GENERIC_READ, SHARE_RW, IntPtr.Zero, OPEN_EXISTING, 0, IntPtr.Zero);
            if (h == IntPtr.Zero || h == new IntPtr(-1)) { return -1; }
            try {
                uint flags, got;
                if (!DeviceIoControl(h, FSCTL_IS_VOLUME_DIRTY, IntPtr.Zero, 0, out flags, 4, out got, IntPtr.Zero) || got < 4) { return -1; }
                return ((flags & VOLUME_IS_DIRTY) != 0) ? 1 : 0;
            } finally { CloseHandle(h); }
        }
    }
}
'@
        }
        $r = [DiskCheck.VolumeDirtyNative]::Query('\\.\' + $dl.ToUpperInvariant())
    } catch {
        Write-ToolkitDebugOnly ('[DEBUG] FSCTL_IS_VOLUME_DIRTY ' + $dl + ' failed: ' + $_.Exception.Message)
        return $null
    }
    Write-ToolkitDebugOnly ('[DEBUG] FSCTL_IS_VOLUME_DIRTY ' + $dl + ' => ' + $r)
    if ($r -eq 1) { return $true }
    if ($r -eq 0) { return $false }
    return $null
}

function Get-DcFsutilDirtyState {
    # Last resort, after Win32_Volume and FSCTL_IS_VOLUME_DIRTY. fsutil prints
    # "Volume - C: is Dirty" or "Volume - C: is NOT Dirty" on English Windows. Other
    # languages are not parsed and return $null (unverified).
    param([string]$DriveLetter)
    $res = Invoke-ToolkitNativeCommand -FilePath (Join-Path ([Environment]::SystemDirectory) 'fsutil.exe') -Arguments @('dirty', 'query', $DriveLetter)
    $out = ($res.Output -join ' ')
    Write-ToolkitDebugOnly ('[DEBUG] fsutil dirty query ' + $DriveLetter + ' (rc=' + $res.ExitCode + ') => ' + $out)
    if ($out -match '\bis NOT Dirty\b') { return $false }
    if ($out -match '\bis Dirty\b') { return $true }
    return $null
}

function Get-DcFixedVolumeDirtySummary {
    $results = [System.Collections.Generic.List[object]]::new()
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
            $dirty = Get-DcVolumeDirtyBitNative -DriveLetter $dl
            $source = 'FSCTL'
        }
        if ($null -eq $dirty) {
            $dirty = Get-DcFsutilDirtyState -DriveLetter $dl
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

function Get-DcVolumeHealthLevel {
    # Dirty bit set or less than 10 percent free is critical. Less than 15 percent free,
    # a dirty bit that could not be read, or free space that could not be read is a warning.
    param([Parameter(Mandatory = $true)]$Volume)
    if ($Volume.DirtyBitSet -eq $true) { return 'Critical' }
    if ($null -ne $Volume.FreePct -and $Volume.FreePct -lt 10) { return 'Critical' }
    if ($null -eq $Volume.FreePct -or $Volume.FreePct -lt 15 -or $null -eq $Volume.DirtyBitSet) { return 'Warning' }
    return 'OK'
}
