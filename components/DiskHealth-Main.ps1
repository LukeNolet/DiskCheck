# ============================================================================
# Component : DiskHealth-Main
# Version   : 3.4.0
# Requires  : Windows PowerShell 5.1 or PowerShell 7.x, Set-StrictMode 2.0 safe
# Depends on: every other component embedded in Invoke-SafeDiskHealthCheck.cmd
# Purpose   : Entry points of the read-only disk health check.
#               Invoke-DcChecks - runs the six checks, prints each finding and the
#                   verdict, and returns a result (Tool, ExitCode, Result, Critical,
#                   Warnings). No session guards, log, prompts or exit, so a host
#                   (Event Viewer, an all-in-one script) can call it in its own
#                   session. Uses Set-ToolkitActivityStep 1 to 6.
#               Invoke-DcTool - the standalone session: log, session guards,
#                   dependency check, running indicator, free-memory check, then
#                   Invoke-DcChecks; sets $global:TOOLKIT_EXIT_CODE (0 healthy or
#                   warnings, 1 error or a blocked dependency, 2 critical finding).
#             Nothing on the disk is repaired or changed.
# ============================================================================
Set-StrictMode -Version 2.0

function Write-DcLine {
    param([string]$Text, [string]$Level = 'Info')
    $color = switch ($Level) { 'OK' { 'Green' } 'Warning' { 'Yellow' } 'Critical' { 'Red' } 'Muted' { 'Gray' } default { 'White' } }
    Write-ToolkitLog $Text $color
}

function Invoke-DcChecks {
    # The six read-only checks. Returns the counts and the exit code instead of exiting.
    $exitCode = 0
    $crit = 0
    $warn = 0

    # 1. Physical disks
    Set-ToolkitActivityStep -Step 1 -Label 'Physical disks (Get-PhysicalDisk)'
    [object[]]$physDisks = @(Get-DcPhysicalDiskSummary)
    if ($physDisks.Count -eq 0) {
        Write-DcLine '  [WARN] Get-PhysicalDisk returned no disks (storage provider unavailable).' 'Warning'
        $warn++
    }
    foreach ($d in $physDisks) {
        $lvl = Get-DcDiskHealthLevel -HealthStatus ([string]$d.HealthStatus)
        if ($lvl -eq 'Critical') { $crit++ } elseif ($lvl -eq 'Warning') { $warn++ }
        $szGB = [math]::Round(($d.Size / 1GB), 1)
        Write-DcLine ('  Disk ' + $d.DeviceId + ' | ' + $d.FriendlyName + ' | ' + $d.MediaType + '/' + $d.BusType + ' | ' + $szGB + ' GB | Health=' + $d.HealthStatus + ' | Status=' + (@($d.OperationalStatus) -join ',')) $lvl
    }

    # 2. Reliability counters
    Set-ToolkitActivityStep -Step 2 -Label 'Storage reliability counters'
    foreach ($d in $physDisks) {
        $rel = Get-DcDiskReliabilitySummary -PhysicalDisk $d
        if (-not $rel.Supported) {
            Write-DcLine ('  Disk ' + $d.DeviceId + ' (' + $d.FriendlyName + '): the controller does not report reliability counters.') 'Muted'
            continue
        }
        $lvl = Get-DcDiskReliabilityLevel -Reliability $rel
        if ($lvl -eq 'Critical') { $crit++ } elseif ($lvl -eq 'Warning') { $warn++ }
        Write-DcLine ('  Disk ' + $d.DeviceId + ' (' + $d.FriendlyName + '): Temperature=' + $rel.Temperature + ' C | Wear=' + $rel.Wear + '% | Uncorrected read errors=' + $rel.ReadErrors + ' | Uncorrected write errors=' + $rel.WriteErrors + ' | Power-on hours=' + $rel.PowerOnHours) $lvl
    }

    # 3. Volumes: free space and dirty bit
    Set-ToolkitActivityStep -Step 3 -Label 'Fixed volumes: free space and dirty bit'
    foreach ($v in @(Get-DcFixedVolumeDirtySummary)) {
        $lvl = Get-DcVolumeHealthLevel -Volume $v
        if ($lvl -eq 'Critical') { $crit++ } elseif ($lvl -eq 'Warning') { $warn++ }
        $dirtyText = if ($null -eq $v.DirtyBitSet) { 'not verified' } elseif ($v.DirtyBitSet) { 'SET (chkdsk will run at restart)' } else { 'clear' }
        $freeText = if ($null -eq $v.FreePct) { 'Free space not readable (locked or unformatted volume?)' } else { 'Free ' + $v.FreeGB + ' GB of ' + $v.CapacityGB + ' GB (' + $v.FreePct + '%)' }
        Write-DcLine ('  ' + $v.DriveLetter + ' [' + $v.FileSystem + '] | ' + $freeText + ' | Dirty bit ' + $dirtyText) $lvl
    }

    # 4. BitLocker
    Set-ToolkitActivityStep -Step 4 -Label 'BitLocker / device encryption'
    Write-DcLine ('  ' + (Get-DcSystemDriveBitLockerSummary -MountPoint $env:SystemDrive)) 'Info'

    # 5. Storage events
    Set-ToolkitActivityStep -Step 5 -Label 'Storage and file system events, last 14 days'
    [object[]]$ioEvs = @(Get-DcRecentStorageIoEvents -Days 14)
    if ($ioEvs.Count -eq 0) {
        Write-DcLine '  [PASS] No critical, error or warning events from disk, Ntfs, stornvme, storahci, storport or volsnap.' 'OK'
    } else {
        $warn++
        Write-DcLine ('  [WARN] ' + $ioEvs.Count + ' storage event(s) in the last 14 days (newest first per source):') 'Warning'
        foreach ($g in ($ioEvs | Group-Object ProviderName, Id | Sort-Object Count -Descending | Select-Object -First 10)) {
            $newest = ($g.Group | Sort-Object TimeCreated -Descending | Select-Object -First 1)
            Write-DcLine ('         - ' + $g.Name + ' : ' + $g.Count + 'x, last ' + $newest.TimeCreated.ToString('yyyy-MM-dd HH:mm')) 'Warning'
        }
    }

    # 6. chkdsk /scan
    Set-ToolkitActivityStep -Step 6 -Label ('Online chkdsk ' + $env:SystemDrive + ' /scan (can take several minutes)')
    $chk = Invoke-DcOnlineChkdskScan -DriveLetter $env:SystemDrive
    if ($chk.Skipped) {
        Write-DcLine ('  [INFO] chkdsk /scan skipped: ' + $env:SystemDrive + ' is ' + $chk.FileSystem + ' and /scan works on NTFS only.') 'Muted'
    } else {
        if ($chk.Level -eq 'Critical') { $crit++ } elseif ($chk.Level -eq 'Warning') { $warn++ }
        Write-DcLine ('  chkdsk ' + $env:SystemDrive + ' /scan: exit ' + $chk.ExitCode + ', ' + $chk.Meaning + ' (' + $chk.Duration + ')') $chk.Level
        if ($chk.Level -eq 'Critical') {
            Write-DcLine ('  An offline repair is needed. Back up first, then run "chkdsk ' + $env:SystemDrive + ' /f" yourself and restart.') 'Warning'
        }
    }

    Write-ToolkitLog '' 'White'
    Write-ToolkitLog '----------------------------------------------------------------------------' 'DarkCyan'
    if ($crit -gt 0) {
        Write-DcLine ('[CRITICAL] ' + $crit + ' critical finding(s) and ' + $warn + ' warning(s). Back up your data first.') 'Critical'
        $exitCode = 2
    } elseif ($warn -gt 0) {
        Write-DcLine ('[WARN] No critical findings, ' + $warn + ' warning(s).') 'Warning'
        $exitCode = 0
    } else {
        Write-DcLine '[PASS] Disks, reliability counters, volumes and chkdsk /scan look healthy.' 'OK'
        $exitCode = 0
    }
    Write-ToolkitLog '----------------------------------------------------------------------------' 'DarkCyan'
    return [PSCustomObject]@{ Tool = 'DiskCheck'; ExitCode = $exitCode; Result = 'Completed'; Critical = $crit; Warnings = $warn }
}

function Invoke-DcTool {
    $global:ProgressPreference = 'SilentlyContinue'
    $nonInteractive = ($env:TOOLKIT_NONINTERACTIVE -eq '1')
    $exitCode = 1
    $result = 'Failed'
    $env:LOG_FILE = [string](Initialize-ToolkitLog -PreferredDir $env:SCRIPT_DIR -Prefix 'SafeDiskHealthCheck' -FallbackFolderName 'SafeDiskHealthCheck-Logs')
    try {
        [void](Enter-ToolkitSessionGuards -AllowScroll ($env:TOOLKIT_ALLOW_SCROLL -eq '1') -NonInteractive $nonInteractive)
        Write-ToolkitLog '============================================================================' 'Cyan'
        Write-ToolkitLog ('  Safe Disk Health Check v' + $env:TOOL_VERSION + ' (read-only)') 'Cyan'
        Write-ToolkitLog '  Physical disks, reliability counters, volumes, BitLocker, storage events,' 'DarkCyan'
        Write-ToolkitLog '  and an online chkdsk /scan. Nothing is repaired or changed.' 'DarkCyan'
        Write-ToolkitLog '============================================================================' 'Cyan'
        Write-ToolkitLog ('[INFO] Computer: ' + $env:COMPUTERNAME + ' | PowerShell ' + $PSVersionTable.PSVersion + ' (' + $PSVersionTable.PSEdition + ')') 'DarkCyan'
        if ($env:LOG_FILE) { Write-ToolkitLog ('[INFO] Log file: ' + $env:LOG_FILE) 'DarkGray' }

        # Dependency check first: Windows 10 or later, Administrator, CIM, chkdsk and
        # fsutil are required; the Storage cmdlets only skip their checks when missing.
        $dep = Test-ToolkitDependencies -ToolName 'Safe Disk Health Check' -MinimumBuild 10240 -RequireAdmin $true `
            -Commands @('Get-CimInstance', 'Get-WinEvent') `
            -OptionalCommands @('Get-PhysicalDisk', 'Get-StorageReliabilityCounter') `
            -Programs @('chkdsk.exe', 'fsutil.exe')
        Write-ToolkitDependencyReport -Result $dep
        if (-not $dep.Ok) {
            Write-ToolkitLog '[ERROR] The disk health check cannot run on this PC. Follow the Action lines above.' 'Red'
            $exitCode = 1
            $result = 'Failed'
            return
        }

        Start-ToolkitActivity -Name 'Disk health check' -TotalSteps 6
        $null = Test-ToolkitFreeMemory -MinimumMB 256 -RecommendedMB 512 -Purpose 'the disk health check'

        $r = Invoke-DcChecks
        $exitCode = $r.ExitCode
        $result = $r.Result
    } catch {
        Write-ToolkitLog ('[ERROR] Disk health check stopped: ' + $_.Exception.Message) 'Red'
        Write-ToolkitDebugOnly ('[ERROR] ' + $_.Exception.ToString())
        $exitCode = 1
        $result = 'Failed'
    } finally {
        Stop-ToolkitActivity -Result $result
        Stop-ToolkitLog -ExitCode $exitCode
        Exit-ToolkitSessionGuards
        if (-not $nonInteractive) {
            Wait-ToolkitExitKey -PausedFlagPath $env:TOOLKIT_PAUSED_FLAG
        }
        $global:TOOLKIT_EXIT_CODE = $exitCode
    }
}
