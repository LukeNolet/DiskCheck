export const FIXED_INVOKE_CMD = `@echo off
setlocal EnableExtensions DisableDelayedExpansion
:: Version: 2.3.83
set "SCRIPT_PATH=%~f0"
set "SCRIPT_DIR=%~dp0"
set "SYS_DIR=%SystemRoot%\\System32"
if defined PROCESSOR_ARCHITEW6432 set "SYS_DIR=%SystemRoot%\\Sysnative"
set "PS5_EXE=%SYS_DIR%\\WindowsPowerShell\\v1.0\\powershell.exe"
set "PS_EXE=%PS5_EXE%"
set "FORCE_PS5=0"
set "TOOLKIT_NONINTERACTIVE=0"
set "TOOLKIT_SKIP_WT_PROMPT=0"
set "TOOLKIT_NO_LOG=0"
set "TOOLKIT_ALLOW_SCROLL=0"
set "TOOLKIT_PAUSED_FLAG=%TEMP%\\tk_paused_%RANDOM%_%RANDOM%.tmp"
if exist "%TOOLKIT_PAUSED_FLAG%" del /f /q "%TOOLKIT_PAUSED_FLAG%" >nul 2>&1
set "UNKNOWN_ARGS="

:PARSE_ARGS
if "%~1"=="" goto ARGS_DONE
if /I "%~1"=="/?" goto SHOW_HELP
if /I "%~1"=="/Help" goto SHOW_HELP
if /I "%~1"=="-Help" goto SHOW_HELP
if /I "%~1"=="--help" goto SHOW_HELP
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
set "UNKNOWN_ARGS=%UNKNOWN_ARGS% %~1"
shift
goto PARSE_ARGS

:SHOW_HELP
echo Windows 11 Safe Disk ^& Storage Health Audit (v2.3.83)
echo.
echo Usage:
echo   %~nx0 [/ForcePS5] [/NoLog] [/NoWT] [/AllowScroll] [/NonInteractive] [/?]
echo.
echo Switches:
echo   /ForcePS5        Force Windows PowerShell 5.1 instead of PowerShell 7.x
echo   /NoLog           Disable silent debug log and transcript creation
echo   /NoWT            Stay in current console host (skip Windows Terminal handoff)
echo   /AllowScroll     Keep standard scrollback buffer (disable alternate screen)
echo   /NonInteractive  Unattended mode (no UAC prompt, no WT handoff, no exit pause)
echo   /? or /Help      Display this usage summary and exit
echo.
echo Exit Codes:
echo   0  Healthy or minor warnings only
echo   1  Runtime/prerequisite error or UAC elevation declined
echo   2  Critical physical disk, SMART, NTFS dirty bit, Event Log, or chkdsk failure
exit /b 0

:ARGS_DONE
if defined UNKNOWN_ARGS (
    echo [WARN] Ignoring unrecognized argument^(s^):%UNKNOWN_ARGS%
)

if "%FORCE_PS5%"=="0" (
    if exist "%ProgramFiles%\\PowerShell\\7\\pwsh.exe" set "PS_EXE=%ProgramFiles%\\PowerShell\\7\\pwsh.exe"
)
if not exist "%PS_EXE%" set "PS_EXE=%PS5_EXE%"

set "PATH=%SYS_DIR%;%SystemRoot%\\System32;%SystemRoot%;%SystemRoot%\\System32\\Wbem;%SystemRoot%\\System32\\WindowsPowerShell\\v1.0"
cd /d "%SystemRoot%\\System32" >nul 2>&1

set "IS_ADMIN=0"
"%SYS_DIR%\\fltmc.exe" >nul 2>&1
if "%ERRORLEVEL%"=="0" set "IS_ADMIN=1"
if "%IS_ADMIN%"=="1" goto ADMIN_OK

"%SYS_DIR%\\whoami.exe" /groups 2>nul | "%SYS_DIR%\\findstr.exe" /C:"S-1-5-16-12288" >nul 2>&1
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
"%SYS_DIR%\\choice.exe" /C YN /T 60 /D Y /N /M "Elevate to Administrator via User Account Control (UAC) now? [Y/N] (Defaults to Yes in 60s): "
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
if exist "%LOCALAPPDATA%\\Microsoft\\WindowsApps\\wt.exe" set "WT_EXE=%LOCALAPPDATA%\\Microsoft\\WindowsApps\\wt.exe"
if not defined WT_EXE if exist "%ProgramFiles%\\Windows Terminal\\wt.exe" set "WT_EXE=%ProgramFiles%\\Windows Terminal\\wt.exe"
if not defined WT_EXE goto WT_CHECK_DONE

:: Auto-switch to Windows Terminal while preserving Administrator elevation (opt-out via /NoWT)
set "WT_EXTRA=/NoWT"
if "%FORCE_PS5%"=="1" set "WT_EXTRA=%WT_EXTRA% /ForcePS5"
if "%TOOLKIT_NO_LOG%"=="1" set "WT_EXTRA=%WT_EXTRA% /NoLog"
if "%TOOLKIT_ALLOW_SCROLL%"=="1" set "WT_EXTRA=%WT_EXTRA% /AllowScroll"
set "WT_TITLE=Windows 11 Safe Disk Health Check"
"%SYS_DIR%\\cmd.exe" /c start "" "%WT_EXE%" -w new new-tab --title "%WT_TITLE%" "%SYS_DIR%\\cmd.exe" /c call "%SCRIPT_PATH%" %WT_EXTRA% >nul 2>&1
if "%ERRORLEVEL%"=="0" exit /b 0
echo [INFO] Unable to launch Windows Terminal; continuing in current console host.

:WT_CHECK_DONE

title Windows 11 Safe Disk Health Check
"%PS_EXE%" -NoProfile -ExecutionPolicy Bypass -Command ^
  "$p=$env:SCRIPT_PATH;$lines=[System.IO.File]::ReadAllLines($p,[System.Text.Encoding]::UTF8);$m='#'+'===PS1_START===';$idx=[Array]::IndexOf($lines,$m);if($idx -lt 0){Write-Error 'Embedded payload marker not found.';exit 99};$code=($lines[($idx+1)..($lines.Length-1)] -join [Environment]::NewLine);& ([ScriptBlock]::Create($code))"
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
$ScriptDir  = if (-not [string]::IsNullOrWhiteSpace($env:SCRIPT_DIR)) { $env:SCRIPT_DIR.TrimEnd('\\') } elseif ($ScriptPath) { [System.IO.Path]::GetDirectoryName($ScriptPath) } else { (Get-Location).Path }
if ($ScriptDir -match '^[A-Za-z]:$') { $ScriptDir = $ScriptDir + '\\' }
$RootDir    = [System.IO.Path]::GetDirectoryName($ScriptDir)
$SharedDir  = if (-not [string]::IsNullOrWhiteSpace($RootDir)) { Join-Path $RootDir 'shared' } else { '' }
$CompDir    = Join-Path $ScriptDir 'components'

# Load unified shared/ core when available; otherwise fall back to embedded standalone helpers
$script:StandaloneSharedFallback = $false
foreach ($sFile in @('Toolkit-Common.ps1', 'Toolkit-DebugLog.ps1', 'Toolkit-SessionGuards.ps1')) {
    $sPath = if (-not [string]::IsNullOrWhiteSpace($SharedDir)) { Join-Path $SharedDir $sFile } else { '' }
    if (-not [string]::IsNullOrWhiteSpace($sPath) -and (Test-Path -LiteralPath $sPath)) {
        . $sPath
    } else {
        $script:StandaloneSharedFallback = $true
    }
}

if (-not (Get-Command -Name 'Get-SafeProp' -ErrorAction SilentlyContinue)) {
    function Get-SafeProp {
        param($Object, [string]$PropertyName, $Default = $null)
        if ($null -eq $Object) { return $Default }
        $prop = $Object.PSObject.Properties[$PropertyName]
        if ($null -eq $prop -or $null -eq $prop.Value) { return $Default }
        return $prop.Value
    }
}
if (-not (Get-Command -Name 'Write-ToolkitDebug' -ErrorAction SilentlyContinue)) {
    function Write-ToolkitDebug {
        param([string]$Level = 'INFO', [AllowEmptyString()][string]$Message = '')
        if ([string]::IsNullOrWhiteSpace($env:LOG_FILE)) { return }
        try {
            $ts = (Get-Date).ToString('yyyy-MM-dd HH:mm:ss')
            $line = ('[' + $ts + '] [' + $Level + '] ' + $Message)
            [System.IO.File]::AppendAllText($env:LOG_FILE, $line + [Environment]::NewLine, (New-Object System.Text.UTF8Encoding($false)))
        } catch {}
    }
}
if (-not (Get-Command -Name 'Write-ToolkitUI' -ErrorAction SilentlyContinue)) {
    function Write-ToolkitUI {
        param([AllowEmptyString()][string]$Message = '', [string]$Color = 'White')
        Write-Host $Message -ForegroundColor $Color
        Write-ToolkitDebug -Level 'UI' $Message
    }
}
if (-not (Get-Command -Name 'Initialize-ToolkitDebugLog' -ErrorAction SilentlyContinue)) {
    function Initialize-ToolkitDebugLog {
        param([string]$PreferredDir = $env:TEMP, [string]$Prefix = 'SafeDiskHealthCheck')
        if ($env:TOOLKIT_NO_LOG -eq '1') { return '' }
        $stamp = (Get-Date).ToString('yyyyMMdd_HHmmss')
        $logDir = Join-Path $PreferredDir 'logs'
        try {
            if (-not (Test-Path -LiteralPath $logDir)) { [void](New-Item -Path $logDir -ItemType Directory -Force) }
            $logPath = Join-Path $logDir ($Prefix + '_Debug_' + $env:COMPUTERNAME + '_' + $stamp + '.log')
            [System.IO.File]::WriteAllText($logPath, ('# ' + $Prefix + ' Debug Log | Host=' + $env:COMPUTERNAME + ' | Started=' + (Get-Date).ToString('o') + [Environment]::NewLine), (New-Object System.Text.UTF8Encoding($false)))
            return $logPath
        } catch {
            try {
                $fallbackPath = Join-Path $env:TEMP ($Prefix + '_Debug_' + $env:COMPUTERNAME + '_' + $stamp + '.log')
                [System.IO.File]::WriteAllText($fallbackPath, ('# ' + $Prefix + ' Debug Log (TEMP fallback)' + [Environment]::NewLine), (New-Object System.Text.UTF8Encoding($false)))
                return $fallbackPath
            } catch {
                return ''
            }
        }
    }
}
if (-not (Get-Command -Name 'Stop-ToolkitDebugLog' -ErrorAction SilentlyContinue)) {
    function Stop-ToolkitDebugLog {
        param([int]$ExitCode = 0)
        Write-ToolkitDebug -Level 'INFO' ('Session finished with ExitCode=' + $ExitCode)
    }
}
if (-not (Get-Command -Name 'Enter-RepairSessionGuards' -ErrorAction SilentlyContinue)) {
    function Enter-RepairSessionGuards {
        try {
            if (-not ('Win32StandaloneSleepGuard' -as [type])) {
                Add-Type -TypeDefinition 'using System; using System.Runtime.InteropServices; public static class Win32StandaloneSleepGuard { [DllImport("kernel32.dll")] public static extern uint SetThreadExecutionState(uint esFlags); }' -ErrorAction SilentlyContinue
            }
            [void][Win32StandaloneSleepGuard]::SetThreadExecutionState(0x80000001)
        } catch {}
    }
}
if (-not (Get-Command -Name 'Exit-RepairSessionGuards' -ErrorAction SilentlyContinue)) {
    function Exit-RepairSessionGuards {
        param([string]$ActivityPrefix = 'Disk Health')
        try {
            if ('Win32StandaloneSleepGuard' -as [type]) {
                [void][Win32StandaloneSleepGuard]::SetThreadExecutionState(0x80000000)
            }
            if ($env:WT_SESSION) { [Console]::Write(([char]27) + ']9;4;0;0' + ([char]7)) }
        } catch {}
    }
}
if (-not (Get-Command -Name 'Update-RepairProgressBar' -ErrorAction SilentlyContinue)) {
    function Update-RepairProgressBar {
        param([string]$Stage = '', [string]$Operation = '', [int]$Percent = 0, [string]$ActivityPrefix = 'Disk Health')
        try {
            $Host.UI.RawUI.WindowTitle = ($ActivityPrefix + ' - ' + $Stage + ' (' + $Percent + '%): ' + $Operation)
            if ($env:WT_SESSION) { [Console]::Write(([char]27) + ']9;4;1;' + $Percent + ([char]7)) }
        } catch {}
    }
}
if (-not (Get-Command -Name 'Set-RepairTaskbarProgress' -ErrorAction SilentlyContinue)) {
    function Set-RepairTaskbarProgress {
        param([int]$State = 1, [int]$Percent = 100)
        try {
            if ($env:WT_SESSION) { [Console]::Write(([char]27) + ']9;4;' + $State + ';' + $Percent + ([char]7)) }
        } catch {}
    }
}
if (-not (Get-Command -Name 'Wait-ToolkitExitKey' -ErrorAction SilentlyContinue)) {
    function Wait-ToolkitExitKey {
        if ($env:TOOLKIT_NONINTERACTIVE -eq '1') { return }
        try {
            Start-Sleep -Milliseconds 250
            while ([Console]::KeyAvailable) { [void][Console]::ReadKey($true) }
            Write-Host ''
            Write-Host 'Press ENTER or ESC to close this window...' -ForegroundColor DarkGray
            while ($true) {
                $k = [Console]::ReadKey($true)
                if ($k.Key -eq [ConsoleKey]::Enter -or $k.Key -eq [ConsoleKey]::Escape) { break }
            }
            if (-not [string]::IsNullOrWhiteSpace($env:TOOLKIT_PAUSED_FLAG)) {
                [System.IO.File]::WriteAllText($env:TOOLKIT_PAUSED_FLAG, '1', [System.Text.Encoding]::ASCII)
            }
        } catch {}
    }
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
    Write-ToolkitUI '  Windows 11 Safe Disk & Storage Health Audit (v2.3.83 | PS 5.1 & 7.x)' 'Cyan'
    Write-ToolkitUI '  (Non-Destructive SMART, Reliability, NTFS Dirty-Bit & Online chkdsk /scan)' 'DarkCyan'
    Write-ToolkitUI '============================================================================' 'Cyan'
    Write-ToolkitUI ('[INFO] Host: ' + $env:COMPUTERNAME + ' | PowerShell: ' + $PSVersionTable.PSVersion + ' (' + $PSVersionTable.PSEdition + ')') 'DarkCyan'
    if ($script:StandaloneSharedFallback) {
        Write-ToolkitDebug -Level 'INFO' 'Unified ../shared/ folder not present; active standalone fallback helpers loaded.'
    }
    Write-ToolkitUI '' 'White'

    $critFlags = 0
    $warnFlags = 0
    $bitLockerActiveOnOs = $false

    Update-RepairProgressBar -Stage 'Step 1/6' -Operation 'Querying physical disks & health status' -Percent 15 -ActivityPrefix 'Disk Health'
    Write-ToolkitUI '[1/6] Physical Disks (Storage Subsystem)' 'Cyan'
    [object[]]$physDisks = @(Get-PhysicalDiskSummary)
    if ($physDisks.Count -eq 0) {
        Write-ToolkitUI '  [WARN] Get-PhysicalDisk returned no disks (storage provider unavailable).' 'Yellow'
        $warnFlags++
    } else {
        foreach ($d in $physDisks) {
            $rawSize = Get-SafeProp $d 'Size' $null
            $szDisp  = if ($null -ne $rawSize -and [double]$rawSize -gt 0) { ([string][math]::Round(([double]$rawSize / 1GB), 1)) + ' GB' } else { 'Size N/A' }
            $hs      = [string](Get-SafeProp $d 'HealthStatus' 'Unknown')
            $rawOp   = Get-SafeProp $d 'OperationalStatus' @('Unknown')
            $opList  = @($rawOp | ForEach-Object { [string]$_ })
            $osDisp  = $opList -join ', '
            $opCrit  = @($opList | Where-Object { $_ -match 'Predictive Failure|Error|Lost Communication|No Contact|Aborted|Stopped' }).Count -gt 0
            $opWarn  = @($opList | Where-Object { $_ -match 'Degraded|Stressed|Starting|Stopping|In Service|Unknown' }).Count -gt 0

            $col = 'Green'
            if ($hs -ne 'Healthy' -and $hs -ne 'Warning') {
                $critFlags++; $col = 'Red'
            } elseif ($opCrit) {
                $critFlags++; $col = 'Red'
            } elseif ($hs -eq 'Warning' -or $opWarn) {
                $warnFlags++; $col = 'Yellow'
            }
            $devId = [string](Get-SafeProp $d 'DeviceId' '?')
            $fname = [string](Get-SafeProp $d 'FriendlyName' 'Unknown Disk')
            $mtype = [string](Get-SafeProp $d 'MediaType' 'Unknown')
            $btype = [string](Get-SafeProp $d 'BusType' 'Unknown')
            Write-ToolkitUI ('  Disk ' + $devId + ' | ' + $fname + ' | ' + $mtype + '/' + $btype + ' | ' + $szDisp + ' | Health=' + $hs + ' | Op=' + $osDisp) $col
        }
    }
    Write-ToolkitUI '' 'White'

    Update-RepairProgressBar -Stage 'Step 2/6' -Operation 'Reading SMART / Storage Reliability Counters' -Percent 35 -ActivityPrefix 'Disk Health'
    Write-ToolkitUI '[2/6] Storage Reliability Counters (SMART Telemetry)' 'Cyan'
    foreach ($d in $physDisks) {
        $devId = [string](Get-SafeProp $d 'DeviceId' '?')
        $fname = [string](Get-SafeProp $d 'FriendlyName' 'Unknown Disk')
        $rel   = Get-DiskReliabilitySummary -PhysicalDisk $d
        if (-not $rel.Supported) {
            Write-ToolkitUI ('  Disk ' + $devId + ' (' + $fname + '): Reliability counters unsupported by controller.') 'Gray'
        } else {
            $diskCrit = $false
            $diskWarn = $false
            $notes    = New-Object System.Collections.Generic.List[string]

            [uint64]$rErrNum = 0
            [uint64]$wErrNum = 0
            if ([uint64]::TryParse([string]$rel.ReadErrors, [ref]$rErrNum) -and $rErrNum -gt 0) {
                $critFlags++; $diskCrit = $true; $notes.Add('Uncorrected Read Errors')
            }
            if ([uint64]::TryParse([string]$rel.WriteErrors, [ref]$wErrNum) -and $wErrNum -gt 0) {
                $critFlags++; $diskCrit = $true; $notes.Add('Uncorrected Write Errors')
            }

            [int]$wearNum = 0
            if ([int]::TryParse([string]$rel.Wear, [ref]$wearNum)) {
                if ($wearNum -ge 95) {
                    $critFlags++; $diskCrit = $true; $notes.Add('Critical Wear >=95%')
                } elseif ($wearNum -ge 80) {
                    $warnFlags++; $diskWarn = $true; $notes.Add('Elevated Wear >=80%')
                }
            }

            [int]$tempNum = 0
            [int]$tempMaxNum = 0
            $hasTempMax = [int]::TryParse([string]$rel.TemperatureMax, [ref]$tempMaxNum) -and $tempMaxNum -gt 0
            if ([int]::TryParse([string]$rel.Temperature, [ref]$tempNum) -and $tempNum -gt 0) {
                $critThresh = if ($hasTempMax) { $tempMaxNum } else { 75 }
                $warnThresh = if ($hasTempMax -and ($tempMaxNum - 10) -lt 65) { ($tempMaxNum - 10) } else { 65 }
                if ($tempNum -ge $critThresh) {
                    $critFlags++; $diskCrit = $true; $notes.Add('Over-Temperature')
                } elseif ($tempNum -ge $warnThresh) {
                    $warnFlags++; $diskWarn = $true; $notes.Add('High Temperature')
                }
            }

            $c        = if ($diskCrit) { 'Red' } elseif ($diskWarn) { 'Yellow' } else { 'Green' }
            $tempDisp = if ([string]$rel.Temperature -match '^\\d+$' -and [int]$rel.Temperature -gt 0) { ([string]$rel.Temperature) + 'C' } else { 'N/A' }
            $wearDisp = if ([string]$rel.Wear -match '^\\d+$') { ([string]$rel.Wear) + '%' } else { 'N/A' }
            $noteDisp = if ($notes.Count -gt 0) { ' [' + ($notes -join ', ') + ']' } else { '' }
            Write-ToolkitUI ('  Disk ' + $devId + ' (' + $fname + '): Temp=' + $tempDisp + ' | Wear=' + $wearDisp + ' | ReadErr=' + $rel.ReadErrors + ' | WriteErr=' + $rel.WriteErrors + ' | PowerOnHrs=' + $rel.PowerOnHours + $noteDisp) $c
        }
    }
    Write-ToolkitUI '' 'White'

    Update-RepairProgressBar -Stage 'Step 3/6' -Operation 'Checking fixed volume free space & NTFS dirty bits' -Percent 55 -ActivityPrefix 'Disk Health'
    Write-ToolkitUI '[3/6] Fixed Volumes & NTFS Dirty-Bit Check (Win32_Volume + fsutil)' 'Cyan'
    foreach ($v in @(Get-FixedVolumeDirtySummary)) {
        $volCrit = $false
        $volWarn = $false
        if ($v.DirtyBitSet -eq $true) { $critFlags++; $volCrit = $true }
        if ($null -ne $v.FreePct) {
            if ($v.FreePct -lt 10) { $critFlags++; $volCrit = $true }
            elseif ($v.FreePct -lt 15) { $warnFlags++; $volWarn = $true }
        }
        $col     = if ($volCrit) { 'Red' } elseif ($volWarn) { 'Yellow' } else { 'Green' }
        $dbDisp  = if ($null -eq $v.DirtyBitSet) { 'Unverified' } else { [string]$v.DirtyBitSet }
        $capDisp = if ($null -ne $v.FreePct) { 'Free=' + $v.FreeGB + ' GB / ' + $v.CapacityGB + ' GB (' + $v.FreePct + '%)' } else { 'Capacity unavailable (locked or RAW volume)' }
        Write-ToolkitUI ('  ' + $v.DriveLetter + ' [' + $v.FileSystem + '] | ' + $capDisp + ' | DirtyBit=' + $dbDisp + ' (' + $v.DirtySource + ')') $col
    }
    Write-ToolkitUI '' 'White'

    Update-RepairProgressBar -Stage 'Step 4/6' -Operation 'Checking BitLocker / Device Encryption status' -Percent 70 -ActivityPrefix 'Disk Health'
    Write-ToolkitUI '[4/6] BitLocker / Device Encryption Status (Locale-Independent CIM)' 'Cyan'
    $blInfo = Get-SystemDriveBitLockerSummary -MountPoint $env:SystemDrive
    $bitLockerActiveOnOs = [bool]$blInfo.ProtectionOn
    $blCol  = if ($blInfo.NeedsAttention) { $warnFlags++; 'Yellow' } else { 'White' }
    Write-ToolkitUI ('  ' + $blInfo.Summary) $blCol
    Write-ToolkitUI '' 'White'

    Update-RepairProgressBar -Stage 'Step 5/6' -Operation 'Scanning Event Viewer for 14-day storage I/O errors' -Percent 85 -ActivityPrefix 'Disk Health'
    Write-ToolkitUI '[5/6] Event Viewer Storage & WHEA I/O Errors (Last 14 Days)' 'Cyan'
    $evResult = Get-RecentStorageIoEvents -Days 14
    if (-not [string]::IsNullOrWhiteSpace($evResult.QueryError)) {
        $warnFlags++
        Write-ToolkitUI ('  [WARN] Event Viewer query failed: ' + $evResult.QueryError) 'Yellow'
    } else {
        [object[]]$ioEvs = @($evResult.Events)
        if ($ioEvs.Count -eq 0) {
            Write-ToolkitUI '  [PASS] 0 disk, NTFS, NVMe, AHCI, VolSnap, or WHEA storage errors in the last 14 days.' 'Green'
        } else {
            [object[]]$critEvs = @($ioEvs | Where-Object {
                ($_.Level -in @(1, 2)) -and (
                    ($_.ProviderName -eq 'disk' -and $_.Id -eq 7) -or
                    ($_.ProviderName -match '^(Ntfs|Microsoft-Windows-Ntfs)$' -and $_.Id -in @(55, 98, 130)) -or
                    ($_.ProviderName -eq 'Microsoft-Windows-WHEA-Logger' -and $_.Id -in @(1, 18, 20))
                )
            })
            if ($critEvs.Count -gt 0) {
                $critFlags++
                Write-ToolkitUI ('  [CRITICAL] Found ' + $ioEvs.Count + ' storage/WHEA event(s) (' + $critEvs.Count + ' critical bad-block, NTFS corruption, or fatal WHEA):') 'Red'
                $evColor = 'Red'
            } else {
                $warnFlags++
                Write-ToolkitUI ('  [WARN] Found ' + $ioEvs.Count + ' storage/WHEA warning/error event(s) in the last 14 days:') 'Yellow'
                $evColor = 'Yellow'
            }
            foreach ($g in ($ioEvs | Group-Object ProviderName, Id | Sort-Object Count -Descending | Select-Object -First 8)) {
                $latest = ($g.Group | Sort-Object TimeCreated -Descending | Select-Object -First 1).TimeCreated
                $tsStr  = if ($null -ne $latest) { $latest.ToString('yyyy-MM-dd HH:mm') } else { 'Unknown' }
                Write-ToolkitUI ('         - ' + $g.Name + ' : ' + $g.Count + 'x (latest: ' + $tsStr + ')') $evColor
            }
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
        Write-ToolkitUI ('  [FAIL] chkdsk ' + $env:SystemDrive + ' /scan reported filesystem issues (ExitCode=' + $chkRes.ExitCode + ': ' + $chkRes.StatusMeaning + ').') 'Red'
        Write-ToolkitUI ('         Recommended offline repair: chkdsk ' + $env:SystemDrive + ' /f (requires reboot).') 'Yellow'
        if ($bitLockerActiveOnOs) {
            Write-ToolkitUI '         BitLocker is active on OS volume: ensure your 48-digit BitLocker Recovery Key is backed up before offline repair.' 'Yellow'
        }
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
exit $exitCode`;

export const FIXED_CHECK_PHYSICAL_DISKS = `Set-StrictMode -Version 2.0
$VerbosePreference = 'SilentlyContinue'

function Get-PhysicalDiskSummary {
    [object[]]$physDisks = @()
    try {
        # Sort numerically on DeviceId (string property) so Disk 2 precedes Disk 10
        $physDisks = @(Get-PhysicalDisk -ErrorAction Stop | Sort-Object -Property @{
            Expression = {
                $num = 0
                if ([int]::TryParse([string]$_.DeviceId, [ref]$num)) { $num } else { [int]::MaxValue }
            }
        }, DeviceId)
    } catch {
        if (Get-Command -Name 'Write-ToolkitDebug' -ErrorAction SilentlyContinue) {
            Write-ToolkitDebug -Level 'WARN' ('Get-PhysicalDisk failed: ' + $_.Exception.Message)
        }
    }
    return $physDisks
}`;

export const FIXED_CHECK_STORAGE_RELIABILITY = `Set-StrictMode -Version 2.0
$VerbosePreference = 'SilentlyContinue'

function Get-DiskReliabilitySummary {
    param([Parameter(Mandatory)]$PhysicalDisk)
    try {
        $rel     = Get-StorageReliabilityCounter -PhysicalDisk $PhysicalDisk -ErrorAction Stop
        $temp    = Get-SafeProp $rel 'Temperature' 'N/A'
        $tempMax = Get-SafeProp $rel 'TemperatureMax' 'N/A'
        $wear    = Get-SafeProp $rel 'Wear' 'N/A'
        $rErr    = Get-SafeProp $rel 'ReadErrorsUncorrected' 'N/A'
        $wErr    = Get-SafeProp $rel 'WriteErrorsUncorrected' 'N/A'
        $poh     = Get-SafeProp $rel 'PowerOnHours' 'N/A'
        return [PSCustomObject]@{
            Supported      = $true
            Temperature    = $temp
            TemperatureMax = $tempMax
            Wear           = $wear
            ReadErrors     = $rErr
            WriteErrors    = $wErr
            PowerOnHours   = $poh
        }
    } catch {
        $devId = [string](Get-SafeProp $PhysicalDisk 'DeviceId' '?')
        if (Get-Command -Name 'Write-ToolkitDebug' -ErrorAction SilentlyContinue) {
            Write-ToolkitDebug -Level 'DEBUG' ('Get-StorageReliabilityCounter skipped on Disk ' + $devId + ': ' + $_.Exception.Message)
        }
        return [PSCustomObject]@{
            Supported      = $false
            Temperature    = 'N/A'
            TemperatureMax = 'N/A'
            Wear           = 'N/A'
            ReadErrors     = 'N/A'
            WriteErrors    = 'N/A'
            PowerOnHours   = 'N/A'
        }
    }
}`;

export const FIXED_CHECK_VOLUMES_DIRTY_BIT = `Set-StrictMode -Version 2.0
$VerbosePreference = 'SilentlyContinue'

function Get-FixedVolumeDirtySummary {
    $results = New-Object System.Collections.Generic.List[object]
    [object[]]$vols = @(Get-CimInstance -ClassName Win32_Volume -Filter 'DriveType=3' -ErrorAction SilentlyContinue | Where-Object { -not [string]::IsNullOrWhiteSpace($_.DriveLetter) } | Sort-Object DriveLetter)
    foreach ($v in $vols) {
        $dl        = [string]$v.DriveLetter
        $fs        = [string](Get-SafeProp $v 'FileSystem' 'Unknown')
        $capBytes  = [double](Get-SafeProp $v 'Capacity' 0)
        $freeBytes = [double](Get-SafeProp $v 'FreeSpace' 0)
        $hasCap    = ($capBytes -gt 0)
        $capGB     = if ($hasCap) { [math]::Round(($capBytes / 1GB), 1) } else { 0 }
        $freeGB    = if ($hasCap) { [math]::Round(($freeBytes / 1GB), 1) } else { 0 }
        # Compute percentage from raw bytes prior to GB rounding to prevent drift on smaller partitions
        $pct       = if ($hasCap) { [math]::Round((($freeBytes / $capBytes) * 100), 1) } else { $null }

        $dirty       = Get-SafeProp $v 'DirtyBitSet' $null
        $dirtySource = if ($null -ne $dirty) { 'Win32_Volume' } else { 'Unverified' }

        # Guard native 2>&1 call against ErrorActionPreference=Stop terminating on stderr
        $fsOut = ''
        $prevEap = $ErrorActionPreference
        try {
            $ErrorActionPreference = 'Continue'
            $fsOut = (@(& "$env:SystemRoot\\System32\\fsutil.exe" dirty query $dl 2>&1)) -join ' '
        } catch {
            $fsOut = 'fsutil invocation failed: ' + $_.Exception.Message
        } finally {
            $ErrorActionPreference = $prevEap
        }

        if (Get-Command -Name 'Write-ToolkitDebug' -ErrorAction SilentlyContinue) {
            Write-ToolkitDebug -Level 'DEBUG' ('fsutil dirty query ' + $dl + ' => ' + $fsOut)
        }

        # Fallback or cross-check using fsutil output when Win32_Volume.DirtyBitSet is null or stale
        if ($fsOut -match 'is\\s+Dirty' -and $fsOut -notmatch 'is\\s+NOT\\s+Dirty') {
            $dirty = $true
            $dirtySource = if ($dirtySource -eq 'Win32_Volume') { 'Win32_Volume+fsutil' } else { 'fsutil' }
        } elseif ($null -eq $dirty -and $fsOut -match 'is\\s+NOT\\s+Dirty') {
            $dirty = $false
            $dirtySource = 'fsutil'
        }

        $results.Add([PSCustomObject]@{
            DriveLetter = $dl
            FileSystem  = $fs
            CapacityGB  = $capGB
            FreeGB      = $freeGB
            FreePct     = $pct
            DirtyBitSet = $dirty
            DirtySource = $dirtySource
        })
    }
    return @($results)
}`;

export const FIXED_CHECK_BITLOCKER = `Set-StrictMode -Version 2.0
$VerbosePreference = 'SilentlyContinue'

function Get-SystemDriveBitLockerSummary {
    param([string]$MountPoint = $env:SystemDrive)
    $mp = $MountPoint.Trim().TrimEnd('\\')
    if ($mp -match '^[A-Za-z]$') { $mp = $mp + ':' }

    # Primary: locale-independent Win32_EncryptableVolume CIM query
    try {
        $vol = Get-CimInstance -Namespace 'root\\CIMV2\\Security\\MicrosoftVolumeEncryption' -ClassName Win32_EncryptableVolume -Filter ("DriveLetter='" + $mp + "'") -ErrorAction Stop
        if ($null -ne $vol) {
            $protCode = [int](Get-SafeProp $vol 'ProtectionStatus' 2)
            $convCode = -1
            $pctEnc   = $null
            try {
                $convRes  = Invoke-CimMethod -InputObject $vol -MethodName GetConversionStatus -ErrorAction Stop
                $convCode = [int](Get-SafeProp $convRes 'ConversionStatus' -1)
                $pctEnc   = Get-SafeProp $convRes 'EncryptionPercentage' $null
            } catch {}

            $protText = switch ($protCode) {
                0 { 'Protection Off' }
                1 { 'Protection On' }
                default { 'Protection Unknown' }
            }
            $convText = switch ($convCode) {
                0 { 'Fully Decrypted' }
                1 { 'Fully Encrypted' }
                2 { 'Encryption In Progress' }
                3 { 'Decryption In Progress' }
                4 { 'Encryption Paused' }
                5 { 'Decryption Paused' }
                default { 'Status Unknown' }
            }
            $pctDisp        = if ($null -ne $pctEnc) { ([string]$pctEnc) + '%' } else { 'N/A' }
            $needsAttention = (($convCode -in @(1, 2, 4, 5)) -and ($protCode -eq 0)) -or ($convCode -in @(4, 5))
            $warnSuffix     = if ($needsAttention) { ' [WARN: Encrypted volume protection suspended or paused]' } else { '' }
            $summary        = $mp + ' ' + $protText + ' | ' + $convText + ' (' + $pctDisp + ')' + $warnSuffix

            return [PSCustomObject]@{
                MountPoint          = $mp
                ProtectionOn        = ($protCode -eq 1)
                NeedsAttention      = $needsAttention
                PercentageEncrypted = $pctEnc
                Source              = 'CIM'
                Summary             = $summary
            }
        }
    } catch {
        if (Get-Command -Name 'Write-ToolkitDebug' -ErrorAction SilentlyContinue) {
            Write-ToolkitDebug -Level 'DEBUG' ('Win32_EncryptableVolume CIM fallback to manage-bde: ' + $_.Exception.Message)
        }
    }

    # Fallback: manage-bde.exe -status (guarded against ErrorActionPreference=Stop)
    $prevEap = $ErrorActionPreference
    try {
        $ErrorActionPreference = 'Continue'
        $bdeLines = @(& "$env:SystemRoot\\System32\\manage-bde.exe" -status $mp 2>&1)
        $bdeRc    = $LASTEXITCODE
        if ($bdeRc -ne 0) {
            if (Get-Command -Name 'Write-ToolkitDebug' -ErrorAction SilentlyContinue) {
                Write-ToolkitDebug -Level 'DEBUG' ('manage-bde -status exited ' + $bdeRc + ': ' + ($bdeLines -join ' '))
            }
            return [PSCustomObject]@{
                MountPoint          = $mp
                ProtectionOn        = $false
                NeedsAttention      = $false
                PercentageEncrypted = $null
                Source              = 'manage-bde'
                Summary             = ($mp + ' BitLocker status unavailable (ExitCode=' + $bdeRc + ').')
            }
        }
        $prot = ($bdeLines | Where-Object { [string]$_ -match 'Protection Status:' } | Select-Object -First 1)
        $pctE = ($bdeLines | Where-Object { [string]$_ -match 'Percentage Encrypted:' } | Select-Object -First 1)
        $pStr = if ($prot) { ([string]$prot).Trim() } else { 'Status unavailable (localized output)' }
        $eStr = if ($pctE) { ' | ' + ([string]$pctE).Trim() } else { '' }
        $isOn = ($pStr -match 'Protection On')
        $isSuspended = ($pStr -match 'Protection Off') -and ($eStr -match '[1-9]\\d*%')
        return [PSCustomObject]@{
            MountPoint          = $mp
            ProtectionOn        = $isOn
            NeedsAttention      = $isSuspended
            PercentageEncrypted = $null
            Source              = 'manage-bde'
            Summary             = ($mp + ' ' + $pStr + $eStr)
        }
    } catch {
        return [PSCustomObject]@{
            MountPoint          = $mp
            ProtectionOn        = $false
            NeedsAttention      = $false
            PercentageEncrypted = $null
            Source              = 'Unavailable'
            Summary             = 'manage-bde.exe unavailable.'
        }
    } finally {
        $ErrorActionPreference = $prevEap
    }
}`;

export const FIXED_CHECK_STORAGE_EVENTS = `Set-StrictMode -Version 2.0
$VerbosePreference = 'SilentlyContinue'

function Get-RecentStorageIoEvents {
    param([int]$Days = 14)
    $windowMs = [int64]$Days * 24 * 60 * 60 * 1000
    # Filter server-side in Event Log engine by Provider, Level (Critical/Error/Warning),
    # storage/WHEA EventIDs, and time window BEFORE MaxEvents so noisy System events
    # (Kernel-General 1, WindowsUpdateClient 19) cannot crowd out real disk errors.
    $xpath = @"
<QueryList>
  <Query Id="0" Path="System">
    <Select Path="System">
      *[System[
        Provider[
          @Name='disk' or
          @Name='Ntfs' or
          @Name='Microsoft-Windows-Ntfs' or
          @Name='stornvme' or
          @Name='storahci' or
          @Name='volsnap' or
          @Name='Microsoft-Windows-WHEA-Logger'
        ]
        and (Level=1 or Level=2 or Level=3)
        and (
          EventID=1 or EventID=7 or EventID=11 or EventID=17 or EventID=18 or
          EventID=19 or EventID=20 or EventID=36 or EventID=51 or EventID=55 or
          EventID=98 or EventID=129 or EventID=130 or EventID=140 or EventID=153 or EventID=157
        )
        and TimeCreated[timediff(@SystemTime) &lt;= $windowMs]
      ]]
    </Select>
  </Query>
</QueryList>
"@
    try {
        [object[]]$ioEvs = @(Get-WinEvent -FilterXml $xpath -MaxEvents 250 -ErrorAction Stop)
        return [PSCustomObject]@{
            Events     = $ioEvs
            QueryError = ''
        }
    } catch {
        $fqid = [string]$_.FullyQualifiedErrorId
        if ($fqid -match 'NoMatchingEventsFound' -or $_.Exception.Message -match 'No events were found') {
            return [PSCustomObject]@{
                Events     = @()
                QueryError = ''
            }
        }
        if (Get-Command -Name 'Write-ToolkitDebug' -ErrorAction SilentlyContinue) {
            Write-ToolkitDebug -Level 'WARN' ('Get-WinEvent storage query failed: ' + $_.Exception.Message)
        }
        return [PSCustomObject]@{
            Events     = @()
            QueryError = $_.Exception.Message
        }
    }
}`;

export const FIXED_INVOKE_ONLINE_CHKDSK = `Set-StrictMode -Version 2.0
$VerbosePreference = 'SilentlyContinue'

function Invoke-SafeOnlineChkdskScan {
    param([string]$DriveLetter = $env:SystemDrive)
    $dl = $DriveLetter.Trim().TrimEnd('\\')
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
        $chkOut = @(& "$env:SystemRoot\\System32\\chkdsk.exe" $dl /scan 2>&1)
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
}`;

export const FIXED_README = `# Windows 11 Safe Disk & Storage Health Audit (\`v2.3.83\`)

Non-destructive 6-stage Windows 10/11 storage and NTFS health verification module using the unified \`shared/\` toolkit core (\`Toolkit-Common.ps1\`, \`Toolkit-DebugLog.ps1\`, \`Toolkit-SessionGuards.ps1\`)—with built-in standalone fallback helpers when \`disk-health/\` is copied without \`../shared/\`—and modular \`disk-health/components/*.ps1\`.

## Folder Structure

* \`Invoke-SafeDiskHealthCheck.cmd\` — Standalone 6-stage orchestrator (signed \`System32\\cmd.exe\` UAC, automatic elevated Windows Terminal handoff, Session Guards, silent high-verbose debug log, embedded \`shared/\` fallback)
* \`components/\` — 6 modular PowerShell components:
  * \`Check-PhysicalDisks.ps1\` — Numeric-sorted \`Get-PhysicalDisk\` inventory with \`HealthStatus\` + \`OperationalStatus\` checks
  * \`Check-StorageReliability.ps1\` — SMART \`Get-StorageReliabilityCounter\` with \`UInt64\` error parsing, \`TemperatureMax\` awareness, and clean \`N/A\` handling
  * \`Check-VolumesDirtyBit.ps1\` — Raw-byte free-space math, locked/RAW volume safety, and \`Win32_Volume.DirtyBitSet\` + \`fsutil dirty query\` fallback
  * \`Check-BitLockerStatus.ps1\` — Locale-independent \`Win32_EncryptableVolume\` CIM primary query with \`manage-bde -status\` fallback
  * \`Check-StorageEvents.ps1\` — Server-side XPath \`FilterXml\` 14-day scan across \`disk\`, \`Ntfs\`, \`Microsoft-Windows-Ntfs\`, \`stornvme\`, \`storahci\`, \`volsnap\`, and \`Microsoft-Windows-WHEA-Logger\` (Levels 1–3)
  * \`Invoke-OnlineChkdsk.ps1\` — Normalized NTFS gate (\`Win32_Volume\` + \`DriveInfo\` fallback), stderr-safe \`chkdsk /scan\`, and Microsoft Learn exit-code decoding
* \`doc/Windows11_DiskHealth_Guide.pdf\` — Consolidated Technician Reference Guide (with vector execution flowchart & official sources)
* \`doc/CHANGELOG.md\` — Synchronized historic changelog (\`v2.2.0\`–\`v2.3.83\`)
* \`history/\` — Individual archived \`.zip\` builds

## Switches

\`/ForcePS5\`, \`/NoLog\`, \`/NoWT\`, \`/AllowScroll\`, \`/NonInteractive\`, \`/?\` (\`/Help\`)

## Exit Codes

* \`0\` — Healthy or minor warnings only
* \`1\` — Runtime/prerequisite error or UAC elevation declined
* \`2\` — Critical physical disk, SMART, NTFS dirty bit, Event Log corruption/WHEA, or \`chkdsk /scan\` failure`;

export const FIXED_CHANGELOG_EXCERPT = `## [2.3.83] - 2026-11-30

### Fixed (Deep Audit & Hardening Across Orchestrator and All 6 Components)
- **Eliminated Event Viewer 250-Event Crowding Bug (\`Check-StorageEvents.ps1\`):** Replaced post-query \`Where-Object\` provider filtering with a server-side XPath \`FilterXml\` query filtering \`Provider\` (including \`Microsoft-Windows-Ntfs\`), \`Level\` (1–3 Critical/Error/Warning), storage/WHEA Event IDs, and 14-day \`timediff(@SystemTime)\` directly in the Event Log engine so noisy \`Kernel-General\` (1) and \`WindowsUpdateClient\` (19) records can never crowd out genuine disk/NTFS/WHEA failures. Distinguished \`NoMatchingEventsFound\` from real query/access errors and promoted Level 1–2 bad-block, NTFS corruption, and fatal WHEA events to critical flags (Exit 2).
- **Fixed \`ErrorActionPreference = 'Stop'\` Native \`2>&1\` Crash (\`Check-VolumesDirtyBit.ps1\`, \`Invoke-OnlineChkdsk.ps1\`):** Guarded \`fsutil.exe\` and \`chkdsk.exe\` invocations with \`$ErrorActionPreference = 'Continue'\` inside \`try/finally\` so stderr lines no longer throw unhandled \`NativeCommandError\` exceptions.
- **Restored Standalone Portability & Root-Drive Safety (\`Invoke-SafeDiskHealthCheck.cmd\`):** Added embedded fallback helpers when \`../shared/\` is absent and guarded \`GetDirectoryName\` when launched from a drive root; added \`/?\` / \`/Help\` usage output and unrecognized-argument warnings.
- **Fixed SMART \`UInt64\` Overflow, Mutually-Exclusive Thresholds & Formatting (\`Check-StorageReliability.ps1\`, \`Invoke-SafeDiskHealthCheck.cmd\`):** Switched error parsing to \`[uint64]::TryParse\`, returned \`N/A\` instead of fabricated \`0\` for unsupported counters, added \`TemperatureMax\` awareness and independent Wear/Temp checks, and removed malformed \`N/AC\`/\`N/A%\` suffixes.
- **Locale-Independent BitLocker & Accurate Volume/Disk Checks (\`Check-BitLockerStatus.ps1\`, \`Check-VolumesDirtyBit.ps1\`, \`Check-PhysicalDisks.ps1\`):** Added \`Win32_EncryptableVolume\` CIM primary query with \`manage-bde\` fallback, raw-byte free-space percentage math, locked/RAW volume handling, \`fsutil\` dirty-bit fallback/cross-check, numeric \`DeviceId\` sorting, and \`OperationalStatus\` (\`Predictive Failure\`/\`Degraded\`) detection.
- **Synchronized Version Metadata & Removed Copy-Paste Drift:** Updated script header/banner from \`v2.3.81\` to \`v2.3.83\`, updated \`README.md\` and \`CHANGELOG_COMMIT_ENTRY.txt\`, and corrected the stray Secure Boot header inside \`disk-health/doc/CHANGELOG.md\`.

## [2.3.82] - 2026-11-30

### Documentation & AI Instructions Only (Zero Code Logic Changes)
- **Resolved README Drift Across All 6 Modules:** Updated \`event-viewer-export/doc/README.md\`, \`secureboot/doc/README.md\`, \`audit/doc/README.md\`, \`repair/README.md\`, \`repair/doc/README.md\`, and \`disk-health/doc/README.md\` to match the current \`v2.3.82\` architecture (\`components/\` layout, \`0x5944\`, \`-rc 2\`, Autopilot Pre-Provisioning \`/oobe /shutdown\`, signed UAC, automatic Windows Terminal handoff, and consolidated single-PDF guides).
- **Zero Code Modifications Verified:** Confirmed via SHA-256 hash comparison that every \`.cmd\` and \`.ps1\` file outside the \`[AI_INSTRUCTIONS]\` text lines in \`event-viewer-export/\` is byte-for-byte identical to \`v2.3.81\`, and archived \`v2.3.81\` into each module's \`history/\` folder.

...

# Changelog

All notable changes to the Windows 11 Safe Disk & Storage Health Audit module are documented in this file.`;

export const FIXED_COMMIT_ENTRY = `fix(disk-health): fix Event Log 250-event crowding via FilterXml, stderr NativeCommandError traps, standalone shared/ fallback, UInt64 SMART parsing, locale-independent BitLocker CIM, OperationalStatus checks, and v2.3.83 version/changelog sync`;
