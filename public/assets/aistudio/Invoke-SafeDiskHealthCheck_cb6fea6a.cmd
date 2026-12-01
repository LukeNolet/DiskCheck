@echo off
setlocal EnableExtensions DisableDelayedExpansion
:: Version: 2.3.81
set "SCRIPT_PATH=%~f0"
set "SCRIPT_DIR=%~dp0"
set "SYS_DIR=%SystemRoot%\System32"
if defined PROCESSOR_ARCHITEW6432 set "SYS_DIR=%SystemRoot%\Sysnative"
set "PS5_EXE=%SYS_DIR%\WindowsPowerShell\v1.0\powershell.exe"
set "PS_EXE=%PS5_EXE%"
set "FORCE_PS5=0"
set "TOOLKIT_NONINTERACTIVE=0"
set "TOOLKIT_SKIP_WT_PROMPT=0"
set "TOOLKIT_NO_LOG=0"
set "TOOLKIT_ALLOW_SCROLL=0"
set "TOOLKIT_PAUSED_FLAG=%TEMP%\tk_paused_%RANDOM%_%RANDOM%.tmp"
if exist "%TOOLKIT_PAUSED_FLAG%" del /f /q "%TOOLKIT_PAUSED_FLAG%" >nul 2>&1
set "WRAP_ARGS="

:PARSE_ARGS
if "%~1"=="" goto ARGS_DONE
if /I "%~1"=="/ForcePS5" (set "FORCE_PS5=1" & shift & goto PARSE_ARGS)
if /I "%~1"=="-ForcePS5" (set "FORCE_PS5=1" & shift & goto PARSE_ARGS)
if /I "%~1"=="/NonInteractive" (set "TOOLKIT_NONINTERACTIVE=1" & shift & goto PARSE_ARGS)
if /I "%~1"=="-NonInteractive" (set "TOOLKIT_NONINTERACTIVE=1" & shift & goto PARSE_ARGS)
if /I "%~1"=="/NoWT" (set "TOOLKIT_SKIP_WT_PROMPT=1" & shift & goto PARSE_ARGS)
if /I "%~1"=="-NoWT" (set "TOOLKIT_SKIP_WT_PROMPT=1" & shift & goto PARSE_ARGS)
if /I "%~1"=="/NoLog" (set "TOOLKIT_NO_LOG=1" & shift & goto PARSE_ARGS)
if /I "%~1"=="-NoLog" (set "TOOLKIT_NO_LOG=1" & shift & goto PARSE_ARGS)
if /I "%~1"=="/AllowScroll" (set "TOOLKIT_ALLOW_SCROLL=1" & shift & goto PARSE_ARGS)
if /I "%~1"=="-AllowScroll" (set "TOOLKIT_ALLOW_SCROLL=1" & shift & goto PARSE_ARGS)
set "WRAP_ARGS=%WRAP_ARGS% %1"
shift
goto PARSE_ARGS
:ARGS_DONE

if "%FORCE_PS5%"=="0" (
    if exist "%ProgramFiles%\PowerShell\7\pwsh.exe" set "PS_EXE=%ProgramFiles%\PowerShell\7\pwsh.exe"
)
if not exist "%PS_EXE%" set "PS_EXE=%PS5_EXE%"

set "PATH=%SYS_DIR%;%SystemRoot%\System32;%SystemRoot%;%SystemRoot%\System32\Wbem;%SystemRoot%\System32\WindowsPowerShell\v1.0"
cd /d "%SystemRoot%\System32" >nul 2>&1

set "IS_ADMIN=0"
"%SYS_DIR%\fltmc.exe" >nul 2>&1
if "%ERRORLEVEL%"=="0" set "IS_ADMIN=1"
if "%IS_ADMIN%"=="1" goto ADMIN_OK

"%SYS_DIR%\whoami.exe" /groups 2>nul | "%SYS_DIR%\findstr.exe" /C:"S-1-5-16-12288" >nul 2>&1
if "%ERRORLEVEL%"=="0" set "IS_ADMIN=1"
if "%IS_ADMIN%"=="1" goto ADMIN_OK

echo [WARNING] This script was NOT launched as Administrator.
echo           Administrator privileges are required to query physical disk SMART/reliability
echo           counters, NTFS dirty bits, Event Viewer storage logs, and run chkdsk /scan.
echo.
if /I "%TOOLKIT_NONINTERACTIVE%"=="1" (
    echo [ABORTED] Non-interactive session lacks Administrator privileges.
    exit /b 1
)
"%SYS_DIR%\choice.exe" /C YN /T 60 /D Y /N /M "Elevate to Administrator via User Account Control (UAC) now? [Y/N] (Defaults to Yes in 60s): "
if not "%ERRORLEVEL%"=="1" (
    echo.
    echo [ABORTED] Elevation declined or timed out. Right-click the script and
    echo           select "Run as administrator" ^(or launch from an elevated prompt^).
    pause
    exit /b 1
)
"%PS_EXE%" -NoProfile -ExecutionPolicy Bypass -Command "$tmpElev = Join-Path $env:TEMP ('elev_' + [Guid]::NewGuid().ToString('N') + '.ps1'); $lines = @('Set-StrictMode -Version 2.0', '$a = @()'); if ($env:FORCE_PS5 -eq '1') { $lines += '$a += ''/ForcePS5''' }; if ($env:TOOLKIT_NO_LOG -eq '1') { $lines += '$a += ''/NoLog''' }; if ($env:TOOLKIT_SKIP_WT_PROMPT -eq '1') { $lines += '$a += ''/NoWT''' }; if ($env:TOOLKIT_ALLOW_SCROLL -eq '1') { $lines += '$a += ''/AllowScroll''' }; $lines += '$cmdExe = Join-Path ([Environment]::SystemDirectory) ''cmd.exe'''; $lines += '$argStr = ''/c call '' + [char]34 + $env:SCRIPT_PATH + [char]34'; $lines += 'if ($a.Count -gt 0) { $argStr += '' '' + ($a -join '' '') }'; $lines += 'Start-Process -FilePath $cmdExe -ArgumentList $argStr -WorkingDirectory ([Environment]::SystemDirectory) -Verb RunAs'; try { [System.IO.File]::WriteAllLines($tmpElev, $lines, [System.Text.Encoding]::ASCII); & $tmpElev } finally { Remove-Item -LiteralPath $tmpElev -Force -ErrorAction SilentlyContinue }"
if not "%ERRORLEVEL%"=="0" (
    echo [ERROR] UAC elevation was cancelled, unavailable, or failed.
    pause
    exit /b 1
)
exit /b 0

:ADMIN_OK

:: 2. AUTO WINDOWS TERMINAL HANDOFF ($env:WT_SESSION, MAINTAINS ELEVATION)
:: ----------------------------------------------------------------------------
if defined WT_SESSION goto WT_CHECK_DONE
if /I "%TOOLKIT_SKIP_WT_PROMPT%"=="1" goto WT_CHECK_DONE
if /I "%TOOLKIT_NONINTERACTIVE%"=="1" goto WT_CHECK_DONE

set "WT_EXE="
if exist "%LOCALAPPDATA%\Microsoft\WindowsApps\wt.exe" set "WT_EXE=%LOCALAPPDATA%\Microsoft\WindowsApps\wt.exe"
if not defined WT_EXE if exist "%ProgramFiles%\Windows Terminal\wt.exe" set "WT_EXE=%ProgramFiles%\Windows Terminal\wt.exe"
if not defined WT_EXE goto WT_CHECK_DONE

:: Auto-switch to Windows Terminal while preserving Administrator elevation (opt-out via /NoWT)

set "WT_EXTRA=/NoWT"
if "%FORCE_PS5%"=="1" set "WT_EXTRA=%WT_EXTRA% /ForcePS5"
if "%TOOLKIT_NO_LOG%"=="1" set "WT_EXTRA=%WT_EXTRA% /NoLog"
if "%TOOLKIT_ALLOW_SCROLL%"=="1" set "WT_EXTRA=%WT_EXTRA% /AllowScroll"
set "WT_TITLE=Windows 11 Safe Disk Health Check"
"%SYS_DIR%\cmd.exe" /c start "" "%WT_EXE%" -w new new-tab --title "%WT_TITLE%" "%SYS_DIR%\cmd.exe" /c call "%SCRIPT_PATH%" %WT_EXTRA% >nul 2>&1
if "%ERRORLEVEL%"=="0" exit /b 0
echo [INFO] Unable to launch Windows Terminal; continuing in current console host.

:WT_CHECK_DONE

title Windows 11 Safe Disk Health Check
"%PS_EXE%" -NoProfile -ExecutionPolicy Bypass -Command ^
  "$p=$env:SCRIPT_PATH;$lines=[System.IO.File]::ReadAllLines($p,[System.Text.Encoding]::ASCII);$m='#'+'===PS1_START===';$idx=[Array]::IndexOf($lines,$m);if($idx -lt 0){Write-Error 'Embedded payload marker not found.';exit 99};$code=($lines[($idx+1)..($lines.Length-1)] -join [Environment]::NewLine);& ([ScriptBlock]::Create($code))"
set "PS_EXIT=%ERRORLEVEL%"
if not "%PS_EXIT%"=="0" (
    echo.
    echo [WARN] Script exited with code %PS_EXIT%.
)
if exist "%TOOLKIT_PAUSED_FLAG%" (
    del /f /q "%TOOLKIT_PAUSED_FLAG%" >nul 2>&1
) else (
    if /I not "%TOOLKIT_NONINTERACTIVE%"=="1" (
        echo.
        echo Press any key to close this window...
        pause >nul
    )
)
exit /b %PS_EXIT%
#===PS1_START===

if ($PSVersionTable.PSVersion.Major -lt 5) { Write-Host '[ERROR] PowerShell 5.1 or later is required.' -ForegroundColor Red; exit 1 }
Set-StrictMode -Version 2.0
$ErrorActionPreference = 'Stop'
$VerbosePreference = 'SilentlyContinue'
$global:ProgressPreference = 'SilentlyContinue'

$ScriptPath = if (-not [string]::IsNullOrWhiteSpace($env:SCRIPT_PATH)) { $env:SCRIPT_PATH } elseif ($MyInvocation.MyCommand.Path) { $MyInvocation.MyCommand.Path } else { '' }
$ScriptDir  = if (-not [string]::IsNullOrWhiteSpace($env:SCRIPT_DIR)) { $env:SCRIPT_DIR.TrimEnd('\') } elseif ($ScriptPath) { [System.IO.Path]::GetDirectoryName($ScriptPath) } else { (Get-Location).Path }
$RootDir    = [System.IO.Path]::GetDirectoryName($ScriptDir)
$CompDir    = Join-Path $ScriptDir 'components'

foreach ($sFile in @('Toolkit-Common.ps1', 'Toolkit-DebugLog.ps1', 'Toolkit-SessionGuards.ps1')) {
    $sPath = Join-Path (Join-Path $RootDir 'shared') $sFile
    if (-not (Test-Path -LiteralPath $sPath)) {
        Write-Host ('[ERROR] Missing required shared component: ' + $sPath) -ForegroundColor Red
        exit 1
    }
    . $sPath
}

foreach ($cFile in @(
    'Check-PhysicalDisks.ps1',
    'Check-StorageReliability.ps1',
    'Check-VolumesDirtyBit.ps1',
    'Check-BitLockerStatus.ps1',
    'Check-StorageEvents.ps1',
    'Invoke-OnlineChkdsk.ps1'
)) {
    $cPath = Join-Path $CompDir $cFile
    if (-not (Test-Path -LiteralPath $cPath)) {
        Write-Host ('[ERROR] Missing required disk-health component: ' + $cPath) -ForegroundColor Red
        exit 1
    }
    . $cPath
}

$exitCode = 1
try {
    Enter-RepairSessionGuards
    $env:LOG_FILE = Initialize-ToolkitDebugLog -PreferredDir $ScriptDir -Prefix 'SafeDiskHealthCheck'

    Write-ToolkitUI '============================================================================' 'Cyan'
    Write-ToolkitUI '  Windows 11 Safe Disk & Storage Health Audit (v2.3.81 | PS 5.1 & 7.x)' 'Cyan'
    Write-ToolkitUI '  (Non-Destructive SMART, Reliability, NTFS Dirty-Bit & Online chkdsk /scan)' 'DarkCyan'
    Write-ToolkitUI '============================================================================' 'Cyan'
    Write-ToolkitUI ('[INFO] Host: ' + $env:COMPUTERNAME + ' | PowerShell: ' + $PSVersionTable.PSVersion + ' (' + $PSVersionTable.PSEdition + ')') 'DarkCyan'
    Write-ToolkitUI '' 'White'

    $critFlags = 0
    $warnFlags = 0

    Update-RepairProgressBar -Stage 'Step 1/6' -Operation 'Querying physical disks & health status' -Percent 15 -ActivityPrefix 'Disk Health'
    Write-ToolkitUI '[1/6] Physical Disks (Storage Subsystem)' 'Cyan'
    [object[]]$physDisks = @(Get-PhysicalDiskSummary)
    if ($physDisks.Count -eq 0) {
        Write-ToolkitUI '  [WARN] Get-PhysicalDisk returned no disks (storage provider unavailable).' 'Yellow'
        $warnFlags++
    } else {
        foreach ($d in $physDisks) {
            $szGB = [math]::Round(($d.Size / 1GB), 1)
            $hs   = [string]$d.HealthStatus
            $os   = [string]$d.OperationalStatus
            $col  = if ($hs -eq 'Healthy') { 'Green' } elseif ($hs -eq 'Warning') { $warnFlags++; 'Yellow' } else { $critFlags++; 'Red' }
            Write-ToolkitUI ('  Disk ' + $d.DeviceId + ' | ' + $d.FriendlyName + ' | ' + $d.MediaType + '/' + $d.BusType + ' | ' + $szGB + ' GB | Health=' + $hs + ' | Op=' + $os) $col
        }
    }
    Write-ToolkitUI '' 'White'

    Update-RepairProgressBar -Stage 'Step 2/6' -Operation 'Reading SMART / Storage Reliability Counters' -Percent 35 -ActivityPrefix 'Disk Health'
    Write-ToolkitUI '[2/6] Storage Reliability Counters (SMART Telemetry)' 'Cyan'
    foreach ($d in $physDisks) {
        $rel = Get-DiskReliabilitySummary -PhysicalDisk $d
        if (-not $rel.Supported) {
            Write-ToolkitUI ('  Disk ' + $d.DeviceId + ' (' + $d.FriendlyName + '): Reliability counters unsupported by controller.') 'Gray'
        } else {
            $c = 'Green'
            if (([string]$rel.ReadErrors -match '^\d+$' -and [int]$rel.ReadErrors -gt 0) -or ([string]$rel.WriteErrors -match '^\d+$' -and [int]$rel.WriteErrors -gt 0)) {
                $critFlags++; $c = 'Red'
            } elseif ([string]$rel.Wear -match '^\d+$' -and [int]$rel.Wear -ge 80) {
                $warnFlags++; $c = 'Yellow'
            } elseif ([string]$rel.Temperature -match '^\d+$' -and [int]$rel.Temperature -ge 65) {
                $warnFlags++; $c = 'Yellow'
            }
            Write-ToolkitUI ('  Disk ' + $d.DeviceId + ' (' + $d.FriendlyName + '): Temp=' + $rel.Temperature + 'C | Wear=' + $rel.Wear + '% | ReadErr=' + $rel.ReadErrors + ' | WriteErr=' + $rel.WriteErrors + ' | PowerOnHrs=' + $rel.PowerOnHours) $c
        }
    }
    Write-ToolkitUI '' 'White'

    Update-RepairProgressBar -Stage 'Step 3/6' -Operation 'Checking fixed volume free space & NTFS dirty bits' -Percent 55 -ActivityPrefix 'Disk Health'
    Write-ToolkitUI '[3/6] Fixed Volumes & NTFS Dirty-Bit Check (Win32_Volume)' 'Cyan'
    foreach ($v in @(Get-FixedVolumeDirtySummary)) {
        $col = 'Green'
        if ($v.DirtyBitSet -eq $true) { $critFlags++; $col = 'Red' }
        elseif ($v.FreePct -lt 10) { $critFlags++; $col = 'Red' }
        elseif ($v.FreePct -lt 15) { $warnFlags++; $col = 'Yellow' }
        $dbDisp = if ($null -eq $v.DirtyBitSet) { 'Unverified' } else { $v.DirtyBitSet }
        Write-ToolkitUI ('  ' + $v.DriveLetter + ' [' + $v.FileSystem + '] | Free=' + $v.FreeGB + ' GB / ' + $v.CapacityGB + ' GB (' + $v.FreePct + '%) | DirtyBit=' + $dbDisp) $col
    }
    Write-ToolkitUI '' 'White'

    Update-RepairProgressBar -Stage 'Step 4/6' -Operation 'Checking BitLocker / Device Encryption status' -Percent 70 -ActivityPrefix 'Disk Health'
    Write-ToolkitUI '[4/6] BitLocker / Device Encryption Status' 'Cyan'
    Write-ToolkitUI ('  ' + (Get-SystemDriveBitLockerSummary -MountPoint $env:SystemDrive)) 'White'
    Write-ToolkitUI '' 'White'

    Update-RepairProgressBar -Stage 'Step 5/6' -Operation 'Scanning Event Viewer for 14-day storage I/O errors' -Percent 85 -ActivityPrefix 'Disk Health'
    Write-ToolkitUI '[5/6] Event Viewer Storage & WHEA I/O Errors (Last 14 Days)' 'Cyan'
    [object[]]$ioEvs = @(Get-RecentStorageIoEvents -Days 14)
    if ($ioEvs.Count -eq 0) {
        Write-ToolkitUI '  [PASS] 0 disk, NTFS, NVMe, AHCI, or WHEA storage errors in the last 14 days.' 'Green'
    } else {
        $warnFlags++
        Write-ToolkitUI ('  [WARN] Found ' + $ioEvs.Count + ' storage/WHEA event(s) in the last 14 days:') 'Yellow'
        foreach ($g in ($ioEvs | Group-Object ProviderName, Id | Sort-Object Count -Descending | Select-Object -First 8)) {
            Write-ToolkitUI ('         - ' + $g.Name + ' : ' + $g.Count + 'x') 'Yellow'
        }
    }
    Write-ToolkitUI '' 'White'

    Update-RepairProgressBar -Stage 'Step 6/6' -Operation 'Running non-destructive online chkdsk /scan on OS drive' -Percent 95 -ActivityPrefix 'Disk Health'
    Write-ToolkitUI ('[6/6] Online Non-Destructive NTFS Check (chkdsk ' + $env:SystemDrive + ' /scan)') 'Cyan'
    $chkRes = Invoke-SafeOnlineChkdskScan -DriveLetter $env:SystemDrive
    if ($chkRes.Skipped) {
        Write-ToolkitUI ('  [INFO] Skipped chkdsk /scan (FileSystem=' + $chkRes.FileSystem + '; /scan is NTFS-only per Microsoft Learn).') 'DarkCyan'
    } elseif ($chkRes.ExitCode -eq 0) {
        Write-ToolkitUI ('  [PASS] chkdsk ' + $env:SystemDrive + ' /scan completed with 0 errors (ExitCode=0).') 'Green'
    } else {
        $critFlags++
        Write-ToolkitUI ('  [FAIL] chkdsk ' + $env:SystemDrive + ' /scan reported filesystem issues (ExitCode=' + $chkRes.ExitCode + ').') 'Red'
        Write-ToolkitUI ('         Recommended offline repair: chkdsk ' + $env:SystemDrive + ' /f (requires reboot).') 'Yellow'
    }

    Set-RepairTaskbarProgress -State $(if ($critFlags -gt 0) { 2 } else { 1 }) -Percent 100
    Write-ToolkitUI '' 'White'
    Write-ToolkitUI '----------------------------------------------------------------------------' 'DarkCyan'
    if ($critFlags -gt 0) {
        Write-ToolkitUI ('[CRITICAL] Disk health audit found ' + $critFlags + ' critical issue(s) and ' + $warnFlags + ' warning(s).') 'Red'
        $exitCode = 2
    } elseif ($warnFlags -gt 0) {
        Write-ToolkitUI ('[WARN] Disk health audit completed with ' + $warnFlags + ' warning(s).') 'Yellow'
        $exitCode = 0
    } else {
        Write-ToolkitUI '[PASS] All physical disks, SMART counters, NTFS volumes, and online chkdsk /scan are HEALTHY.' 'Green'
        $exitCode = 0
    }
    Write-ToolkitUI '----------------------------------------------------------------------------' 'DarkCyan'
} catch {
    Set-RepairTaskbarProgress -State 2 -Percent 100
    Write-Host ('[ERROR] Unhandled disk health audit error: ' + $_.Exception.Message) -ForegroundColor Red
    if (Get-Command -Name 'Write-ToolkitDebug' -ErrorAction SilentlyContinue) {
        Write-ToolkitDebug -Level 'ERROR' ($_.Exception.ToString())
    }
    $exitCode = 1
} finally {
    Stop-ToolkitDebugLog -ExitCode $exitCode
    Wait-ToolkitExitKey
    Exit-RepairSessionGuards -ActivityPrefix 'Disk Health'
}
exit $exitCode
