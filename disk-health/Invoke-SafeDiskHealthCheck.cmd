@echo off
setlocal EnableExtensions DisableDelayedExpansion
:: ============================================================================
:: Windows 11 Safe Disk Health Check (read-only disk and storage audit)
:: File    : disk-health\Invoke-SafeDiskHealthCheck.cmd
:: Version : 2.4.0
:: Runtime : PowerShell 7.x auto-detect, Windows PowerShell 5.1 fallback (/ForcePS5)
:: Needs   : components\*.ps1 and shared\*.ps1 next to this file
:: Help    : Invoke-SafeDiskHealthCheck.cmd /?
:: ============================================================================
:: ---- TOOL CONFIG (read by the shared launcher block below) ---------------
set "TOOL_NAME=Windows 11 Safe Disk Health Check"
set "TOOL_VERSION=2.4.0"
set "TOOL_TITLE=Windows 11 Safe Disk Health Check"
set "TOOL_ADMIN_REASON=Administrator privileges are required to query physical disk SMART / reliability"
set "TOOL_ADMIN_REASON2=counters, NTFS dirty bits, Event Viewer storage logs, and run chkdsk /scan."
set "TOOL_UAC_DEFAULT=Y"
set "TOOL_SWITCHES="
set "TOOL_ALLOW_POSITIONAL=0"
set "TOOL_PS5_ONLY=0"
set "TOOL_DEFAULT_EXIT=0"
:: >>> LAUNCHER v1 - shared toolkit launcher. Do not edit by hand.
:: Source: github.com/LukeNolet/Powershell-sub-components- launcher/launcher-block.cmd
:: Sync  : node tools/sync-launcher.mjs <file.cmd>   Check: node tools/verify-toolkit.mjs
:: ----------------------------------------------------------------------------
:: Inputs (set above this block): TOOL_NAME TOOL_VERSION TOOL_TITLE
::   TOOL_ADMIN_REASON TOOL_ADMIN_REASON2 TOOL_UAC_DEFAULT(Y/N) TOOL_SWITCHES
::   TOOL_ALLOW_POSITIONAL(0/1) TOOL_PS5_ONLY(0/1) TOOL_DEFAULT_EXIT(0/1)
:: Exit codes: 0 OK or warnings only | 1 script error, not admin, cancelled
::             2 blocked or critical finding | 3+ tool-specific (see README)
:: ----------------------------------------------------------------------------
set "SCRIPT_PATH=%~f0"
set "SCRIPT_DIR=%~dp0"
set "SYS_DIR=%SystemRoot%\System32"
if defined PROCESSOR_ARCHITEW6432 if exist "%SystemRoot%\Sysnative\cmd.exe" set "SYS_DIR=%SystemRoot%\Sysnative"
set "PS5_EXE=%SYS_DIR%\WindowsPowerShell\v1.0\powershell.exe"
set "PF64=%ProgramFiles%"
if defined ProgramW6432 set "PF64=%ProgramW6432%"
if not defined TOOL_UAC_DEFAULT set "TOOL_UAC_DEFAULT=Y"
if not defined TOOL_DEFAULT_EXIT set "TOOL_DEFAULT_EXIT=0"
set "TOOLKIT_LAUNCHER_VERSION=1"
set "TOOLKIT_FORCE_PS5=0"
set "TOOLKIT_NONINTERACTIVE=0"
set "TOOLKIT_SKIP_WT_PROMPT=0"
set "TOOLKIT_NO_LOG=0"
set "TOOLKIT_ALLOW_SCROLL=0"
set "TOOLKIT_TOOL_ARGS="
set "TOOLKIT_POSITIONAL1="
set "TOOLKIT_POSITIONAL_REST="
for %%S in (%TOOL_SWITCHES%) do set "TOOLKIT_SW_%%S="
set "TOOLKIT_PAUSED_FLAG=%TEMP%\tk_paused_%RANDOM%%RANDOM%_%RANDOM%.tmp"
set "TOOLKIT_REPLAY_FILE=%TEMP%\tk_replay_%RANDOM%%RANDOM%_%RANDOM%.txt"
if exist "%TOOLKIT_PAUSED_FLAG%" del /f /q "%TOOLKIT_PAUSED_FLAG%" >nul 2>&1
if exist "%TOOLKIT_REPLAY_FILE%" del /f /q "%TOOLKIT_REPLAY_FILE%" >nul 2>&1

:TK_PARSE
if "%~1"=="" goto TK_PARSE_DONE
set "TK_ARG=%~1"
if /I "%~1"=="/?" goto TK_HELP
if /I "%~1"=="-?" goto TK_HELP
if /I "%~1"=="/Help" goto TK_HELP
if /I "%~1"=="-Help" goto TK_HELP
if /I "%~1"=="/ForcePS5" (set "TOOLKIT_FORCE_PS5=1" & shift & goto TK_PARSE)
if /I "%~1"=="-ForcePS5" (set "TOOLKIT_FORCE_PS5=1" & shift & goto TK_PARSE)
if /I "%~1"=="/NonInteractive" (set "TOOLKIT_NONINTERACTIVE=1" & shift & goto TK_PARSE)
if /I "%~1"=="-NonInteractive" (set "TOOLKIT_NONINTERACTIVE=1" & shift & goto TK_PARSE)
if /I "%~1"=="/NoWT" (set "TOOLKIT_SKIP_WT_PROMPT=1" & shift & goto TK_PARSE)
if /I "%~1"=="-NoWT" (set "TOOLKIT_SKIP_WT_PROMPT=1" & shift & goto TK_PARSE)
if /I "%~1"=="/NoLog" (set "TOOLKIT_NO_LOG=1" & shift & goto TK_PARSE)
if /I "%~1"=="-NoLog" (set "TOOLKIT_NO_LOG=1" & shift & goto TK_PARSE)
if /I "%~1"=="/AllowScroll" (set "TOOLKIT_ALLOW_SCROLL=1" & shift & goto TK_PARSE)
if /I "%~1"=="-AllowScroll" (set "TOOLKIT_ALLOW_SCROLL=1" & shift & goto TK_PARSE)
if /I "%~1"=="/NoScroll" (shift & goto TK_PARSE)
if /I "%~1"=="-NoScroll" (shift & goto TK_PARSE)
set "TK_HIT="
for %%S in (%TOOL_SWITCHES%) do if /I "%~1"=="/%%S" set "TK_HIT=%%S"
for %%S in (%TOOL_SWITCHES%) do if /I "%~1"=="-%%S" set "TK_HIT=%%S"
if defined TK_HIT set "TOOLKIT_SW_%TK_HIT%=1"
if defined TK_HIT set "TOOLKIT_TOOL_ARGS=%TOOLKIT_TOOL_ARGS% /%TK_HIT%"
if defined TK_HIT (shift & goto TK_PARSE)
if "%TK_ARG:~0,1%"=="/" goto TK_UNKNOWN
if "%TK_ARG:~0,1%"=="-" goto TK_UNKNOWN
if not "%TOOL_ALLOW_POSITIONAL%"=="1" goto TK_UNKNOWN
set "TOOLKIT_POSITIONAL1=%~f1"
shift
:TK_POS_LOOP
if "%~1"=="" goto TK_PARSE_DONE
set "TOOLKIT_POSITIONAL_REST=%TOOLKIT_POSITIONAL_REST% %1"
shift
goto TK_POS_LOOP
:TK_UNKNOWN
echo [WARN] Unknown argument ignored: %1   ^(run with /? for the list^)
shift
goto TK_PARSE

:TK_HELP
echo %TOOL_NAME% v%TOOL_VERSION%
echo.
echo Usage: "%~nx0" [standard switches] [tool switches]
echo.
echo Standard switches (all toolkit scripts):
echo   /ForcePS5        Use Windows PowerShell 5.1 even if PowerShell 7 is installed
echo   /NonInteractive  No prompts or pauses; abort instead of asking for UAC
echo   /NoWT            Stay in this console; do not reopen in Windows Terminal
echo   /NoLog           Do not write a log file
echo   /AllowScroll     Keep normal scrollback during the run (no-scroll screen off)
echo(  /?               Show this help
echo.
if defined TOOL_SWITCHES echo Tool switches: %TOOL_SWITCHES%  (prefix each with /)
if defined TOOL_SWITCHES echo.
echo Exit codes: 0 OK or warnings only, 1 error / not admin / cancelled,
echo             2 blocked or critical finding, 3+ tool-specific (see README).
exit /b 0

:TK_PARSE_DONE
set "TK_ARG="
set "TK_HIT="
set "PS_EXE=%PS5_EXE%"
set "TOOLKIT_PS_ENGINE=WindowsPowerShell5.1"
if "%TOOL_PS5_ONLY%"=="1" set "TOOLKIT_FORCE_PS5=1"
if not "%TOOLKIT_FORCE_PS5%"=="1" if exist "%PF64%\PowerShell\7\pwsh.exe" set "TOOLKIT_PS_ENGINE=PowerShell7"
if "%TOOLKIT_PS_ENGINE%"=="PowerShell7" set "PS_EXE=%PF64%\PowerShell\7\pwsh.exe"
set "TK_FWD="
if "%TOOLKIT_FORCE_PS5%"=="1" set "TK_FWD=%TK_FWD% /ForcePS5"
if "%TOOLKIT_NO_LOG%"=="1" set "TK_FWD=%TK_FWD% /NoLog"
if "%TOOLKIT_ALLOW_SCROLL%"=="1" set "TK_FWD=%TK_FWD% /AllowScroll"
set "TK_FWD=%TK_FWD%%TOOLKIT_TOOL_ARGS%"

:: Lock PATH and working directory to System32 (no CWD / PATH binary hijacking)
set "PATH=%SYS_DIR%;%SystemRoot%\System32;%SystemRoot%;%SystemRoot%\System32\Wbem;%SystemRoot%\System32\WindowsPowerShell\v1.0"
cd /d "%SystemRoot%\System32" >nul 2>&1

if not exist "%PS5_EXE%" (
    echo [ERROR] Windows PowerShell was not found at: %PS5_EXE%
    if not "%TOOLKIT_NONINTERACTIVE%"=="1" pause
    exit /b 1
)

:: 1. ADMINISTRATOR CHECK (fltmc, then High / System integrity SID)
set "IS_ADMIN=0"
"%SYS_DIR%\fltmc.exe" >nul 2>&1
if "%ERRORLEVEL%"=="0" set "IS_ADMIN=1"
if "%IS_ADMIN%"=="1" goto TK_ADMIN_OK
"%SYS_DIR%\whoami.exe" /groups 2>nul | "%SYS_DIR%\findstr.exe" /C:"S-1-16-12288" /C:"S-1-16-16384" >nul 2>&1
if "%ERRORLEVEL%"=="0" set "IS_ADMIN=1"
if "%IS_ADMIN%"=="1" goto TK_ADMIN_OK

echo [WARNING] This script was NOT launched as Administrator.
if defined TOOL_ADMIN_REASON echo           %TOOL_ADMIN_REASON%
if defined TOOL_ADMIN_REASON2 echo           %TOOL_ADMIN_REASON2%
echo.
if "%TOOLKIT_NONINTERACTIVE%"=="1" (
    echo [ABORTED] Non-interactive session lacks Administrator privileges.
    exit /b 1
)
if /I "%TOOL_UAC_DEFAULT%"=="N" (
    "%SYS_DIR%\choice.exe" /C YN /T 60 /D N /N /M "Elevate to Administrator via User Account Control (UAC) now? [Y/N] (Defaults to No in 60s): "
) else (
    "%SYS_DIR%\choice.exe" /C YN /T 60 /D Y /N /M "Elevate to Administrator via User Account Control (UAC) now? [Y/N] (Defaults to Yes in 60s): "
)
if not "%ERRORLEVEL%"=="1" (
    echo.
    echo [ABORTED] Elevation declined or timed out. Right-click the script and
    echo           select "Run as administrator" ^(or launch from an elevated prompt^).
    pause
    exit /b 1
)
:: Inline elevation of signed System32\cmd.exe: no temp files, args passed via env
"%PS5_EXE%" -NoProfile -ExecutionPolicy Bypass -Command ^
  "Set-StrictMode -Version 2.0; $sp = $env:SCRIPT_PATH; if ([string]::IsNullOrWhiteSpace($sp) -or -not (Test-Path -LiteralPath $sp) -or $sp.IndexOf([char]34) -ge 0) { exit 1 }; $q = [char]34; $inner = $q + $sp + $q + $env:TK_FWD;" ^
  "if ($env:TOOLKIT_SKIP_WT_PROMPT -eq '1') { $inner += ' /NoWT' }; if (-not [string]::IsNullOrEmpty($env:TOOLKIT_POSITIONAL1)) { $inner += ' ' + $q + $env:TOOLKIT_POSITIONAL1 + $q + $env:TOOLKIT_POSITIONAL_REST };" ^
  "$cmdExe = Join-Path ([Environment]::SystemDirectory) 'cmd.exe';" ^
  "try { Start-Process -FilePath $cmdExe -ArgumentList ('/d /c ' + $q + $inner + $q) -WorkingDirectory ([Environment]::SystemDirectory) -Verb RunAs -ErrorAction Stop } catch { exit 1 }"
if not "%ERRORLEVEL%"=="0" (
    echo [ERROR] UAC elevation was cancelled, unavailable, or failed.
    pause
    exit /b 1
)
exit /b 0

:TK_ADMIN_OK
:: 2. WINDOWS TERMINAL HANDOFF (keeps elevation; /NoWT or /NonInteractive skip it)
if defined WT_SESSION goto TK_WT_DONE
if "%TOOLKIT_SKIP_WT_PROMPT%"=="1" goto TK_WT_DONE
if "%TOOLKIT_NONINTERACTIVE%"=="1" goto TK_WT_DONE
set "TK_WT_EXE="
if exist "%LOCALAPPDATA%\Microsoft\WindowsApps\wt.exe" set "TK_WT_EXE=%LOCALAPPDATA%\Microsoft\WindowsApps\wt.exe"
if not defined TK_WT_EXE if exist "%PF64%\Windows Terminal\wt.exe" set "TK_WT_EXE=%PF64%\Windows Terminal\wt.exe"
if not defined TK_WT_EXE if exist "%LOCALAPPDATA%\Programs\Windows Terminal\wt.exe" set "TK_WT_EXE=%LOCALAPPDATA%\Programs\Windows Terminal\wt.exe"
if not defined TK_WT_EXE goto TK_WT_DONE
:: Always System32\cmd.exe inside 64-bit wt.exe, '--' separator, refuse wt/cmd metacharacters
"%PS5_EXE%" -NoProfile -ExecutionPolicy Bypass -Command ^
  "Set-StrictMode -Version 2.0; $sp = $env:SCRIPT_PATH; $tt = [string]$env:TOOL_TITLE; $rest = [string]$env:TK_FWD + ' ' + [string]$env:TOOLKIT_POSITIONAL1 + [string]$env:TOOLKIT_POSITIONAL_REST;" ^
  "if ([string]::IsNullOrWhiteSpace($sp) -or -not (Test-Path -LiteralPath $sp) -or $sp -match '[;\x5E&|<>\x25!\x22]' -or $rest -match '[;\x5E&|<>\x25!]' -or $tt -match '[;\x22]') { exit 2 }; $q = [char]34;" ^
  "$a = ' /NoWT' + $env:TK_FWD; if (-not [string]::IsNullOrEmpty($env:TOOLKIT_POSITIONAL1)) { $a += ' ' + $q + $env:TOOLKIT_POSITIONAL1 + $q + $env:TOOLKIT_POSITIONAL_REST };" ^
  "if ([string]::IsNullOrWhiteSpace($tt)) { $tt = 'Toolkit' }; $cmdExe = Join-Path ([Environment]::SystemDirectory) 'cmd.exe';" ^
  "$argStr = '-w new new-tab --title ' + $q + $tt + $q + ' -- ' + $q + $cmdExe + $q + ' /d /c call ' + $q + $sp + $q + $a;" ^
  "try { Start-Process -FilePath $env:TK_WT_EXE -ArgumentList $argStr -WorkingDirectory ([Environment]::SystemDirectory) -ErrorAction Stop } catch { exit 3 }" >nul 2>&1
if "%ERRORLEVEL%"=="0" exit /b 0
echo [INFO] Unable to launch Windows Terminal; continuing in the current console.

:TK_WT_DONE
:: 3. TOOL ADAPTER (maps TOOLKIT_* to the payload's own names), then the payload
call :TOOL_ADAPTER
if not exist "%PS_EXE%" set "PS_EXE=%PS5_EXE%"
"%PS_EXE%" -NoProfile -ExecutionPolicy Bypass -Command ^
  "$global:TOOLKIT_EXIT_CODE = $null; try { if (-not [string]::IsNullOrWhiteSpace($env:TOOL_TITLE)) { $Host.UI.RawUI.WindowTitle = $env:TOOL_TITLE } } catch {}; $p = $env:SCRIPT_PATH;" ^
  "$lines = [System.IO.File]::ReadAllLines($p, [System.Text.Encoding]::ASCII); $m = '#' + '===PS1_START==='; $idx = [Array]::IndexOf($lines, $m);" ^
  "if ($idx -lt 0) { [Console]::Error.WriteLine('[ERROR] Embedded payload marker not found.'); exit 1 }; $code = ($lines[($idx + 1)..($lines.Length - 1)] -join [Environment]::NewLine);" ^
  "try { & ([ScriptBlock]::Create($code)) } catch { Write-Host ('[ERROR] ' + $_.Exception.Message) -ForegroundColor Red; exit 1 }; if ($null -ne $global:TOOLKIT_EXIT_CODE) { exit [int]$global:TOOLKIT_EXIT_CODE };" ^
  "exit [int]$env:TOOL_DEFAULT_EXIT"
set "PS_EXIT=%ERRORLEVEL%"

:: 4. SAFETY NET: PowerShell ended while the no-scroll screen was still active
:: (crash or forced exit). Leave the alternate buffer, then replay the output
:: into the normal buffer so it can be scrolled and copied.
if not exist "%TOOLKIT_REPLAY_FILE%" goto TK_REPLAY_DONE
"%PS5_EXE%" -NoProfile -ExecutionPolicy Bypass -Command "try { [Console]::Write([string][char]27 + '[?1049l') } catch {}"
echo.
echo [INFO] The run ended before the screen was restored. Its output is repeated
echo        below so you can scroll back and copy it.
echo ----------------------------------------------------------------------------
type "%TOOLKIT_REPLAY_FILE%"
echo ----------------------------------------------------------------------------
del /f /q "%TOOLKIT_REPLAY_FILE%" >nul 2>&1
:TK_REPLAY_DONE

if not "%PS_EXIT%"=="0" (
    echo.
    echo [WARN] Script exited with code %PS_EXIT%.
)
if exist "%TOOLKIT_PAUSED_FLAG%" (
    del /f /q "%TOOLKIT_PAUSED_FLAG%" >nul 2>&1
) else (
    if not "%TOOLKIT_NONINTERACTIVE%"=="1" (
        echo.
        echo Press any key to close this window...
        pause >nul
    )
)
exit /b %PS_EXIT%
:: <<< LAUNCHER v1

:TOOL_ADAPTER
:: Map the shared TOOLKIT_* variables to the names this payload reads.
set "FORCE_PS5=%TOOLKIT_FORCE_PS5%"
goto :eof

#===PS1_START===

if ($PSVersionTable.PSVersion.Major -lt 5) { Write-Host '[ERROR] PowerShell 5.1 or later is required.' -ForegroundColor Red; exit 1 }
Set-StrictMode -Version 2.0
$ErrorActionPreference = 'Stop'
$VerbosePreference = 'SilentlyContinue'
$global:ProgressPreference = 'SilentlyContinue'

$ScriptPath = if (-not [string]::IsNullOrWhiteSpace($env:SCRIPT_PATH)) { $env:SCRIPT_PATH } elseif ($MyInvocation.MyCommand.Path) { $MyInvocation.MyCommand.Path } else { '' }
$ScriptDir  = if (-not [string]::IsNullOrWhiteSpace($env:SCRIPT_DIR)) { $env:SCRIPT_DIR.TrimEnd('\') } elseif ($ScriptPath) { [System.IO.Path]::GetDirectoryName($ScriptPath) } else { (Get-Location).Path }
$CompDir    = Join-Path $ScriptDir 'components'
$SharedDir  = Join-Path $ScriptDir 'shared'

# Shared sub-components, copied verbatim from LukeNolet/Powershell-sub-components- (components/).
# Order matters: Toolkit-SessionGuards depends on Toolkit-ScrollbackReplay.
foreach ($sFile in @('Toolkit-SafeHelpers.ps1', 'Toolkit-Log.ps1', 'Toolkit-ScrollbackReplay.ps1', 'Toolkit-SessionGuards.ps1')) {
    $sPath = Join-Path $SharedDir $sFile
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

# Disk-health only: stage text in the window title + Windows Terminal taskbar progress.
# No shared equivalent exists, so it stays local and builds on Set-ToolkitTaskbarProgress.
function Update-DiskHealthProgress {
    param([string]$Stage, [string]$Operation, [int]$Percent)
    try { $Host.UI.RawUI.WindowTitle = ('Disk Health - ' + $Stage + ': ' + $Operation) } catch {}
    Set-ToolkitTaskbarProgress -State 1 -Percent $Percent
    Write-ToolkitDebugOnly ('[PROGRESS] ' + $Stage + ' ' + $Percent + '% ' + $Operation)
}

$exitCode = 1
try {
    [void](Enter-ToolkitSessionGuards -AllowScroll ($env:TOOLKIT_ALLOW_SCROLL -eq '1') -NonInteractive ($env:TOOLKIT_NONINTERACTIVE -eq '1'))
    $env:LOG_FILE = Initialize-ToolkitLog -PreferredDir $ScriptDir -Prefix 'SafeDiskHealthCheck' -FallbackFolderName 'SafeDiskHealthCheck-Logs'

    Write-ToolkitLog '============================================================================' 'Cyan'
    Write-ToolkitLog '  Windows 11 Safe Disk & Storage Health Audit (v2.4.0 | PS 5.1 & 7.x)' 'Cyan'
    Write-ToolkitLog '  (Non-Destructive SMART, Reliability, NTFS Dirty-Bit & Online chkdsk /scan)' 'DarkCyan'
    Write-ToolkitLog '============================================================================' 'Cyan'
    Write-ToolkitLog ('[INFO] Host: ' + $env:COMPUTERNAME + ' | PowerShell: ' + $PSVersionTable.PSVersion + ' (' + $PSVersionTable.PSEdition + ')') 'DarkCyan'
    Write-ToolkitLog '' 'White'

    $critFlags = 0
    $warnFlags = 0

    Update-DiskHealthProgress -Stage 'Step 1/6' -Operation 'Querying physical disks & health status' -Percent 15
    Write-ToolkitLog '[1/6] Physical Disks (Storage Subsystem)' 'Cyan'
    [object[]]$physDisks = @(Get-PhysicalDiskSummary)
    if ($physDisks.Count -eq 0) {
        Write-ToolkitLog '  [WARN] Get-PhysicalDisk returned no disks (storage provider unavailable).' 'Yellow'
        $warnFlags++
    } else {
        foreach ($d in $physDisks) {
            $szGB = [math]::Round(($d.Size / 1GB), 1)
            $hs   = [string]$d.HealthStatus
            $os   = [string]$d.OperationalStatus
            $col  = if ($hs -eq 'Healthy') { 'Green' } elseif ($hs -eq 'Warning') { $warnFlags++; 'Yellow' } else { $critFlags++; 'Red' }
            Write-ToolkitLog ('  Disk ' + $d.DeviceId + ' | ' + $d.FriendlyName + ' | ' + $d.MediaType + '/' + $d.BusType + ' | ' + $szGB + ' GB | Health=' + $hs + ' | Op=' + $os) $col
        }
    }
    Write-ToolkitLog '' 'White'

    Update-DiskHealthProgress -Stage 'Step 2/6' -Operation 'Reading SMART / Storage Reliability Counters' -Percent 35
    Write-ToolkitLog '[2/6] Storage Reliability Counters (SMART Telemetry)' 'Cyan'
    foreach ($d in $physDisks) {
        $rel = Get-DiskReliabilitySummary -PhysicalDisk $d
        if (-not $rel.Supported) {
            Write-ToolkitLog ('  Disk ' + $d.DeviceId + ' (' + $d.FriendlyName + '): Reliability counters unsupported by controller.') 'Gray'
        } else {
            $c = 'Green'
            if (([string]$rel.ReadErrors -match '^\d+$' -and [int]$rel.ReadErrors -gt 0) -or ([string]$rel.WriteErrors -match '^\d+$' -and [int]$rel.WriteErrors -gt 0)) {
                $critFlags++; $c = 'Red'
            } elseif ([string]$rel.Wear -match '^\d+$' -and [int]$rel.Wear -ge 80) {
                $warnFlags++; $c = 'Yellow'
            } elseif ([string]$rel.Temperature -match '^\d+$' -and [int]$rel.Temperature -ge 65) {
                $warnFlags++; $c = 'Yellow'
            }
            Write-ToolkitLog ('  Disk ' + $d.DeviceId + ' (' + $d.FriendlyName + '): Temp=' + $rel.Temperature + 'C | Wear=' + $rel.Wear + '% | ReadErr=' + $rel.ReadErrors + ' | WriteErr=' + $rel.WriteErrors + ' | PowerOnHrs=' + $rel.PowerOnHours) $c
        }
    }
    Write-ToolkitLog '' 'White'

    Update-DiskHealthProgress -Stage 'Step 3/6' -Operation 'Checking fixed volume free space & NTFS dirty bits' -Percent 55
    Write-ToolkitLog '[3/6] Fixed Volumes & NTFS Dirty-Bit Check (Win32_Volume)' 'Cyan'
    foreach ($v in @(Get-FixedVolumeDirtySummary)) {
        $col = 'Green'
        if ($v.DirtyBitSet -eq $true) { $critFlags++; $col = 'Red' }
        elseif ($v.FreePct -lt 10) { $critFlags++; $col = 'Red' }
        elseif ($v.FreePct -lt 15) { $warnFlags++; $col = 'Yellow' }
        $dbDisp = if ($null -eq $v.DirtyBitSet) { 'Unverified' } else { $v.DirtyBitSet }
        Write-ToolkitLog ('  ' + $v.DriveLetter + ' [' + $v.FileSystem + '] | Free=' + $v.FreeGB + ' GB / ' + $v.CapacityGB + ' GB (' + $v.FreePct + '%) | DirtyBit=' + $dbDisp) $col
    }
    Write-ToolkitLog '' 'White'

    Update-DiskHealthProgress -Stage 'Step 4/6' -Operation 'Checking BitLocker / Device Encryption status' -Percent 70
    Write-ToolkitLog '[4/6] BitLocker / Device Encryption Status' 'Cyan'
    Write-ToolkitLog ('  ' + (Get-SystemDriveBitLockerSummary -MountPoint $env:SystemDrive)) 'White'
    Write-ToolkitLog '' 'White'

    Update-DiskHealthProgress -Stage 'Step 5/6' -Operation 'Scanning Event Viewer for 14-day storage I/O errors' -Percent 85
    Write-ToolkitLog '[5/6] Event Viewer Storage & WHEA I/O Errors (Last 14 Days)' 'Cyan'
    [object[]]$ioEvs = @(Get-RecentStorageIoEvents -Days 14)
    if ($ioEvs.Count -eq 0) {
        Write-ToolkitLog '  [PASS] 0 disk, NTFS, NVMe, AHCI, or WHEA storage errors in the last 14 days.' 'Green'
    } else {
        $warnFlags++
        Write-ToolkitLog ('  [WARN] Found ' + $ioEvs.Count + ' storage/WHEA event(s) in the last 14 days:') 'Yellow'
        foreach ($g in ($ioEvs | Group-Object ProviderName, Id | Sort-Object Count -Descending | Select-Object -First 8)) {
            Write-ToolkitLog ('         - ' + $g.Name + ' : ' + $g.Count + 'x') 'Yellow'
        }
    }
    Write-ToolkitLog '' 'White'

    Update-DiskHealthProgress -Stage 'Step 6/6' -Operation 'Running non-destructive online chkdsk /scan on OS drive' -Percent 95
    Write-ToolkitLog ('[6/6] Online Non-Destructive NTFS Check (chkdsk ' + $env:SystemDrive + ' /scan)') 'Cyan'
    $chkRes = Invoke-SafeOnlineChkdskScan -DriveLetter $env:SystemDrive
    if ($chkRes.Skipped) {
        Write-ToolkitLog ('  [INFO] Skipped chkdsk /scan (FileSystem=' + $chkRes.FileSystem + '; /scan is NTFS-only per Microsoft Learn).') 'DarkCyan'
    } elseif ($chkRes.ExitCode -eq 0) {
        Write-ToolkitLog ('  [PASS] chkdsk ' + $env:SystemDrive + ' /scan completed with 0 errors (ExitCode=0).') 'Green'
    } else {
        $critFlags++
        Write-ToolkitLog ('  [FAIL] chkdsk ' + $env:SystemDrive + ' /scan reported filesystem issues (ExitCode=' + $chkRes.ExitCode + ').') 'Red'
        Write-ToolkitLog ('         Recommended offline repair: chkdsk ' + $env:SystemDrive + ' /f (requires reboot).') 'Yellow'
    }

    Set-ToolkitTaskbarProgress -State $(if ($critFlags -gt 0) { 2 } else { 1 }) -Percent 100
    Write-ToolkitLog '' 'White'
    Write-ToolkitLog '----------------------------------------------------------------------------' 'DarkCyan'
    if ($critFlags -gt 0) {
        Write-ToolkitLog ('[CRITICAL] Disk health audit found ' + $critFlags + ' critical issue(s) and ' + $warnFlags + ' warning(s).') 'Red'
        $exitCode = 2
    } elseif ($warnFlags -gt 0) {
        Write-ToolkitLog ('[WARN] Disk health audit completed with ' + $warnFlags + ' warning(s).') 'Yellow'
        $exitCode = 0
    } else {
        Write-ToolkitLog '[PASS] All physical disks, SMART counters, NTFS volumes, and online chkdsk /scan are HEALTHY.' 'Green'
        $exitCode = 0
    }
    Write-ToolkitLog '----------------------------------------------------------------------------' 'DarkCyan'
} catch {
    Set-ToolkitTaskbarProgress -State 2 -Percent 100
    Write-ToolkitLog ('[ERROR] Unhandled disk health audit error: ' + $_.Exception.Message) 'Red'
    Write-ToolkitDebugOnly ('[ERROR] ' + $_.Exception.ToString())
    $exitCode = 1
} finally {
    # Order: close the log/transcript, then restore QuickEdit + scrollback and replay
    # the session output, then wait so the operator can scroll up and copy it.
    Stop-ToolkitLog -ExitCode $exitCode
    Exit-ToolkitSessionGuards
    if ($env:TOOLKIT_NONINTERACTIVE -ne '1') {
        Wait-ToolkitExitKey -PausedFlagPath $env:TOOLKIT_PAUSED_FLAG
    }
}
exit $exitCode
