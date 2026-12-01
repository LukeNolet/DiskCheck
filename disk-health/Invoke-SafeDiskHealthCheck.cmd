@echo off
setlocal EnableExtensions DisableDelayedExpansion
:: Version: 2.3.83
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
$ScriptDir  = if (-not [string]::IsNullOrWhiteSpace($env:SCRIPT_DIR)) { $env:SCRIPT_DIR.TrimEnd('\') } elseif ($ScriptPath) { [System.IO.Path]::GetDirectoryName($ScriptPath) } else { (Get-Location).Path }
if ($ScriptDir -match '^[A-Za-z]:$') { $ScriptDir = $ScriptDir + '\' }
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
            $tempDisp = if ([string]$rel.Temperature -match '^\d+$' -and [int]$rel.Temperature -gt 0) { ([string]$rel.Temperature) + 'C' } else { 'N/A' }
            $wearDisp = if ([string]$rel.Wear -match '^\d+$') { ([string]$rel.Wear) + '%' } else { 'N/A' }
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
exit $exitCode