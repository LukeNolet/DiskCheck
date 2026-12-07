@echo off
setlocal EnableExtensions DisableDelayedExpansion
:: ============================================================================
:: Safe Disk Health Check - read-only disk and storage check for Windows 10/11
:: File    : Invoke-SafeDiskHealthCheck.cmd (standalone, no other files needed)
:: Version : 3.5.0
:: Runtime : PowerShell 7.x when installed, else Windows PowerShell 5.1 (/ForcePS5)
:: Help    : Invoke-SafeDiskHealthCheck.cmd /?
:: Source  : the PowerShell below is generated from components\ by
::           node tools/sync-components.mjs. Edit components\, not this file.
:: ============================================================================
:: ---- TOOL CONFIG (read by the shared launcher block below) ---------------
set "TOOL_NAME=Safe Disk Health Check - read-only"
set "TOOL_VERSION=3.5.0"
set "TOOL_TITLE=Safe Disk Health Check v3.5.0"
set "TOOL_ADMIN_REASON=Administrator rights are needed to read disk reliability counters, the NTFS"
set "TOOL_ADMIN_REASON2=dirty bit, BitLocker and storage events, and to run chkdsk /scan. Nothing is changed."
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
::   TOOL_REQUIRE_ADMIN(1/0, default 1)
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
if not defined TOOL_REQUIRE_ADMIN set "TOOL_REQUIRE_ADMIN=1"
set "TOOLKIT_LAUNCHER_VERSION=1"
set "TOOLKIT_FORCE_PS5=0"
set "TOOLKIT_NONINTERACTIVE=0"
set "TOOLKIT_SKIP_WT_PROMPT=0"
set "TOOLKIT_ALLOW_PREVIEW=0"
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
if /I "%~1"=="/AllowPreview" (set "TOOLKIT_ALLOW_PREVIEW=1" & shift & goto TK_PARSE)
if /I "%~1"=="-AllowPreview" (set "TOOLKIT_ALLOW_PREVIEW=1" & shift & goto TK_PARSE)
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
echo   /AllowPreview    Use PowerShell 7 PREVIEW (pre-release) without asking when no stable PowerShell 7 exists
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
set "TK_PS7_EXE="
set "TK_PS7_TRUST="
:: PowerShell 7 search order: 1 MSI install, 2 Microsoft Store / MSIX execution alias, 3 the alias found by where.exe
:: (some Windows builds hide the alias from "if exist"), 4 the Store package folder (needs rights to list WindowsApps),
:: 5 PowerShell PREVIEW (MSI or Store alias), only when no stable build exists. Whatever is found is verified as
:: published by Microsoft, and a preview needs consent, before it is used (section 2b below).
if not "%TOOLKIT_FORCE_PS5%"=="1" if exist "%PF64%\PowerShell\7\pwsh.exe" set "TK_PS7_EXE=%PF64%\PowerShell\7\pwsh.exe"
if not "%TOOLKIT_FORCE_PS5%"=="1" if not defined TK_PS7_EXE if exist "%LOCALAPPDATA%\Microsoft\WindowsApps\pwsh.exe" set "TK_PS7_EXE=%LOCALAPPDATA%\Microsoft\WindowsApps\pwsh.exe"
if not "%TOOLKIT_FORCE_PS5%"=="1" if not defined TK_PS7_EXE for /f "delims=" %%P in ('"%SYS_DIR%\where.exe" "%LOCALAPPDATA%\Microsoft\WindowsApps:pwsh.exe" 2^>nul') do if not defined TK_PS7_EXE set "TK_PS7_EXE=%%P" & set "TK_PS7_TRUST=1"
if not "%TOOLKIT_FORCE_PS5%"=="1" if not defined TK_PS7_EXE for /f "delims=" %%P in ('dir /b /ad /o:n "%PF64%\WindowsApps\Microsoft.PowerShell_*__8wekyb3d8bbwe" 2^>nul') do if exist "%PF64%\WindowsApps\%%P\pwsh.exe" set "TK_PS7_EXE=%PF64%\WindowsApps\%%P\pwsh.exe"
if not "%TOOLKIT_FORCE_PS5%"=="1" if not defined TK_PS7_EXE if exist "%PF64%\PowerShell\7-preview\pwsh.exe" set "TK_PS7_EXE=%PF64%\PowerShell\7-preview\pwsh.exe"
if not "%TOOLKIT_FORCE_PS5%"=="1" if not defined TK_PS7_EXE if exist "%LOCALAPPDATA%\Microsoft\WindowsApps\pwsh-preview.exe" set "TK_PS7_EXE=%LOCALAPPDATA%\Microsoft\WindowsApps\pwsh-preview.exe"
if defined TK_PS7_EXE set "TOOLKIT_PS_ENGINE=PowerShell7"
if defined TK_PS7_EXE set "PS_EXE=%TK_PS7_EXE%"
set "TK_FWD="
if "%TOOLKIT_FORCE_PS5%"=="1" set "TK_FWD=%TK_FWD% /ForcePS5"
if "%TOOLKIT_ALLOW_PREVIEW%"=="1" set "TK_FWD=%TK_FWD% /AllowPreview"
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

:: 0. FIND WINDOWS TERMINAL ONCE (the elevation below and the handoff after it both use it;
:: /NoWT and /NonInteractive never look for it)
set "TK_WT_EXE="
if "%TOOLKIT_SKIP_WT_PROMPT%"=="1" goto TK_WT_FOUND
if "%TOOLKIT_NONINTERACTIVE%"=="1" goto TK_WT_FOUND
if exist "%LOCALAPPDATA%\Microsoft\WindowsApps\wt.exe" set "TK_WT_EXE=%LOCALAPPDATA%\Microsoft\WindowsApps\wt.exe"
if not defined TK_WT_EXE if exist "%PF64%\Windows Terminal\wt.exe" set "TK_WT_EXE=%PF64%\Windows Terminal\wt.exe"
if not defined TK_WT_EXE if exist "%LOCALAPPDATA%\Programs\Windows Terminal\wt.exe" set "TK_WT_EXE=%LOCALAPPDATA%\Programs\Windows Terminal\wt.exe"
if not defined TK_WT_EXE for /f "delims=" %%P in ('"%SYS_DIR%\where.exe" "%LOCALAPPDATA%\Microsoft\WindowsApps:wt.exe" 2^>nul') do if not defined TK_WT_EXE set "TK_WT_EXE=%%P"
if not defined TK_WT_EXE for /f "delims=" %%P in ('dir /b /ad /o:n "%PF64%\WindowsApps\Microsoft.WindowsTerminal_*__8wekyb3d8bbwe" 2^>nul') do if exist "%PF64%\WindowsApps\%%P\wt.exe" set "TK_WT_EXE=%PF64%\WindowsApps\%%P\wt.exe"
:: Use Windows Terminal only when wt.exe is verified as published by Microsoft (signature, or the Microsoft Store package for the alias)
if defined TK_WT_EXE "%PS5_EXE%" -NoProfile -ExecutionPolicy Bypass -Command "$p = $env:TK_WT_EXE; $ms = '^CN=Microsoft Corporation(,|$)'; $ok = $false; try { $s = Get-AuthenticodeSignature -LiteralPath $p -ErrorAction Stop; if ($s.Status -eq 'Valid' -and $s.SignerCertificate.Subject -match $ms) { $ok = $true } } catch {}; if (-not $ok -and $p -like '*\WindowsApps\*') { try { $k = @(Get-AppxPackage -Name 'Microsoft.WindowsTerminal' -ErrorAction Stop | Where-Object { $_.PublisherId -eq '8wekyb3d8bbwe' -and $_.Publisher -match $ms }); if ($k.Count -gt 0) { $ok = $true } } catch {} }; if ($ok) { exit 0 } else { exit 20 }" >nul 2>&1
if defined TK_WT_EXE if "%ERRORLEVEL%"=="20" set "TK_WT_EXE="
:TK_WT_FOUND

:: 1. ADMINISTRATOR CHECK (fltmc, then High / System integrity SID; skipped if TOOL_REQUIRE_ADMIN=0)
set "IS_ADMIN=0"
if "%TOOL_REQUIRE_ADMIN%"=="0" goto TK_ADMIN_OK
"%SYS_DIR%\fltmc.exe" >nul 2>&1
if "%ERRORLEVEL%"=="0" set "IS_ADMIN=1"
if "%IS_ADMIN%"=="1" goto TK_ADMIN_OK
"%SYS_DIR%\whoami.exe" /groups 2>nul | "%SYS_DIR%\findstr.exe" /C:"S-1-16-12288" /C:"S-1-16-16384" >nul 2>&1
if "%ERRORLEVEL%"=="0" set "IS_ADMIN=1"
if "%IS_ADMIN%"=="1" goto TK_ADMIN_OK

if not "%TOOLKIT_NONINTERACTIVE%"=="1" goto TK_NOADMIN_ASK
:: Non-interactive: nobody can answer a UAC question. Write a short log (logs folder next to the
:: script, else %TEMP%) and show one line that points to it. Single-line ifs on purpose: a path
:: with a closing parenthesis would break a parenthesised block.
set "TK_ABORT_WHY=Not running as Administrator (non-interactive session, no elevation offered)."
call :TK_NOADMIN_LOG
if defined TK_LOGDIR echo [ABORTED] Not running as Administrator. Log: %TK_LOGDIR%\Launcher_Debug.log
if not defined TK_LOGDIR echo [ABORTED] Not running as Administrator. No log could be written.
exit /b 1
:TK_NOADMIN_ASK
echo [WARNING] This script was NOT launched as Administrator.
if defined TOOL_ADMIN_REASON echo           %TOOL_ADMIN_REASON%
if defined TOOL_ADMIN_REASON2 echo           %TOOL_ADMIN_REASON2%
echo.
if /I "%TOOL_UAC_DEFAULT%"=="N" (
    "%SYS_DIR%\choice.exe" /C YN /T 60 /D N /N /M "Elevate to Administrator via User Account Control (UAC) now? [Y/N] (Defaults to No in 60s): "
) else (
    "%SYS_DIR%\choice.exe" /C YN /T 60 /D Y /N /M "Elevate to Administrator via User Account Control (UAC) now? [Y/N] (Defaults to Yes in 60s): "
)
if not "%ERRORLEVEL%"=="1" (
    set "TK_ABORT_WHY=Elevation declined or timed out at the UAC question."
    call :TK_NOADMIN_LOG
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
  "$cmdExe = Join-Path ([Environment]::SystemDirectory) 'cmd.exe'; $wt = [string]$env:TK_WT_EXE;" ^
  "if ($wt.Length -gt 0) { try { $tt = [string]$env:TOOL_TITLE; if ([string]::IsNullOrWhiteSpace($tt)) { $tt = 'Toolkit' }; $rest = [string]$env:TK_FWD + ' ' + [string]$env:TOOLKIT_POSITIONAL1 + [string]$env:TOOLKIT_POSITIONAL_REST;" ^
  "$same = @([Security.Principal.WindowsIdentity]::GetCurrent().Groups | Where-Object { $_.Value -eq 'S-1-5-32-544' }).Count -gt 0;" ^
  "if ($same -and $sp -notmatch '[;\x5E&|<>\x25!\x22]' -and $rest -notmatch '[;\x5E&|<>\x25!]' -and $tt -notmatch '[;\x22]') { $a = ' /NoWT' + $env:TK_FWD; if (-not [string]::IsNullOrEmpty($env:TOOLKIT_POSITIONAL1)) { $a += ' ' + $q + $env:TOOLKIT_POSITIONAL1 + $q + $env:TOOLKIT_POSITIONAL_REST };" ^
  "$argStr = '-w new new-tab --title ' + $q + $tt + $q + ' -- ' + $q + $cmdExe + $q + ' /d /c call ' + $q + $sp + $q + $a;" ^
  "Start-Process -FilePath $wt -ArgumentList $argStr -WorkingDirectory ([Environment]::SystemDirectory) -Verb RunAs -ErrorAction Stop; Write-Host '[INFO] Opened an elevated Windows Terminal window. This window can be closed.'; exit 0 } } catch { $w = $_.Exception; if (($w -is [System.ComponentModel.Win32Exception]) -and $w.NativeErrorCode -eq 1223) { exit 1223 } } };" ^
  "try { $p = Start-Process -FilePath $cmdExe -ArgumentList ('/d /c ' + $q + $inner + $q) -WorkingDirectory ([Environment]::SystemDirectory) -Verb RunAs -PassThru -ErrorAction Stop } catch { exit 1223 };" ^
  "if ($null -eq $p) { exit 0 }; try { $null = $p.Handle; Write-Host '[INFO] Running in the elevated window. This window closes when it finishes.'; $p.WaitForExit(); $c = $p.ExitCode } catch { $c = 0 }; if ($null -eq $c -or [int]$c -eq 1223) { $c = 1 }; exit [int]$c"
set "TK_ELEV_EXIT=%ERRORLEVEL%"
if "%TK_ELEV_EXIT%"=="1223" (
    echo [ERROR] UAC elevation was cancelled, unavailable, or failed.
    pause
    exit /b 1
)
:: The elevated window's exit code (0 when it handed off to Windows Terminal; see README)
if "%TK_ELEV_EXIT%"=="-1073741510" set "TK_ELEV_EXIT=1"
exit /b %TK_ELEV_EXIT%
:: Writes logs\Launcher_Debug.log (one file, overwritten each time) before the payload exists.
:: Falls back to %TEMP%. Sets TK_LOGDIR to the folder used, or clears it when nothing was writable.
:: Records no computer, user or path names.
:TK_NOADMIN_LOG
set "TK_LOGDIR=%SCRIPT_DIR%logs"
if not exist "%TK_LOGDIR%\" md "%TK_LOGDIR%" >nul 2>&1
copy /y nul "%TK_LOGDIR%\Launcher_Debug.log" >nul 2>&1
if errorlevel 1 set "TK_LOGDIR=%TEMP%"
copy /y nul "%TK_LOGDIR%\Launcher_Debug.log" >nul 2>&1
if errorlevel 1 set "TK_LOGDIR="
if not defined TK_LOGDIR exit /b 1
>>"%TK_LOGDIR%\Launcher_Debug.log" echo Launcher log : written before the PowerShell payload started
>>"%TK_LOGDIR%\Launcher_Debug.log" echo Time         : %DATE% %TIME%
>>"%TK_LOGDIR%\Launcher_Debug.log" echo Tool         : %TOOL_NAME% v%TOOL_VERSION%
>>"%TK_LOGDIR%\Launcher_Debug.log" echo Result       : ABORTED, exit code 1
>>"%TK_LOGDIR%\Launcher_Debug.log" echo Reason       : %TK_ABORT_WHY%
if defined TOOL_ADMIN_REASON >>"%TK_LOGDIR%\Launcher_Debug.log" echo Needs admin : %TOOL_ADMIN_REASON%
if defined TOOL_ADMIN_REASON2 >>"%TK_LOGDIR%\Launcher_Debug.log" echo Needs admin : %TOOL_ADMIN_REASON2%
>>"%TK_LOGDIR%\Launcher_Debug.log" echo Next step    : run this script from an elevated window, or accept the UAC question.
exit /b 0

:TK_ADMIN_OK
:: 2. WINDOWS TERMINAL HANDOFF (keeps elevation; /NoWT or /NonInteractive skip it)
if defined WT_SESSION goto TK_WT_DONE
if "%TOOLKIT_SKIP_WT_PROMPT%"=="1" goto TK_WT_DONE
if "%TOOLKIT_NONINTERACTIVE%"=="1" goto TK_WT_DONE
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
:: 2b. VERIFY THE POWERSHELL 7 FOUND ABOVE (runs only in the instance that will run the payload, so a UAC
:: relaunch or the Windows Terminal handoff does not ask twice). Exit 0 = Microsoft stable, 10 = Microsoft
:: PREVIEW, 20 = could not be verified as published by Microsoft.
if not defined TK_PS7_EXE goto TK_PS7_CHECKED
"%PS5_EXE%" -NoProfile -ExecutionPolicy Bypass -Command "$p = $env:TK_PS7_EXE; $ms = '^CN=Microsoft Corporation(,|$)'; $ok = $false; $pre = ($p -match '\\7-preview\\|pwsh-preview\.exe'); try { $s = Get-AuthenticodeSignature -LiteralPath $p -ErrorAction Stop; if ($s.Status -eq 'Valid' -and $s.SignerCertificate.Subject -match $ms) { $ok = $true } } catch {}; if (-not $ok -and $p -like '*\WindowsApps\*') { try { $k = @(Get-AppxPackage -Name 'Microsoft.PowerShell*' -ErrorAction Stop | Where-Object { $_.PublisherId -eq '8wekyb3d8bbwe' -and $_.Publisher -match $ms }); if ($k.Count -gt 0) { $ok = $true } } catch {} }; if ($ok -and -not $pre) { try { $v = (Get-Item -LiteralPath $p -ErrorAction Stop).VersionInfo.ProductVersion; if ($v -match '-(preview|rc)') { $pre = $true } } catch {} }; if (-not $ok) { exit 20 }; if ($pre) { exit 10 }; exit 0" >nul 2>&1
set "TK_PS7_RC=%ERRORLEVEL%"
if "%TK_PS7_RC%"=="0" goto TK_PS7_CHECKED
if "%TK_PS7_RC%"=="10" goto TK_PS7_PREVIEW
echo [WARN] A PowerShell 7 was found but could not be verified as published by Microsoft, so it is not used.
echo        Falling back to Windows PowerShell 5.1.
goto TK_PS7_FALLBACK
:TK_PS7_PREVIEW
echo [WARN] Only PowerShell 7 PREVIEW was found. Preview builds are pre-release and may be unstable.
if "%TOOLKIT_ALLOW_PREVIEW%"=="1" goto TK_PS7_CHECKED
if "%TOOLKIT_NONINTERACTIVE%"=="1" (
    echo        Falling back to Windows PowerShell 5.1 ^(use /AllowPreview to run on the preview^).
    goto TK_PS7_FALLBACK
)
"%SYS_DIR%\choice.exe" /C YN /T 20 /D N /N /M "Use the preview anyway? [Y/N] (Defaults to No in 20s: Windows PowerShell 5.1 is used): "
if "%ERRORLEVEL%"=="1" goto TK_PS7_CHECKED
echo        Falling back to Windows PowerShell 5.1.
:TK_PS7_FALLBACK
set "TK_PS7_EXE="
set "TK_PS7_TRUST="
set "TOOLKIT_PS_ENGINE=WindowsPowerShell5.1"
set "PS_EXE=%PS5_EXE%"
:TK_PS7_CHECKED

:: 3. TOOL ADAPTER (maps TOOLKIT_* to the payload's own names), then the payload
call :TOOL_ADAPTER
if not exist "%PS_EXE%" if not defined TK_PS7_TRUST set "PS_EXE=%PS5_EXE%"
"%PS_EXE%" -NoProfile -ExecutionPolicy Bypass -Command ^
  "if ($ExecutionContext.SessionState.LanguageMode -ne 'FullLanguage') { Write-Host ('[ERROR] PowerShell is running in ' + $ExecutionContext.SessionState.LanguageMode + ' mode (an AppLocker or Windows Defender Application Control policy). This tool needs FullLanguage mode; ask the administrator of this PC to allow it.') -ForegroundColor Red; exit 1 };" ^
  "try { $tp = [System.IO.Path]::GetTempPath(); $old = [DateTime]::Now.AddDays(-1); foreach ($pat in @('tk_paused_*.tmp', 'tk_replay_*.txt', 'tk_proc_*.out', 'tk_proc_*.err')) { foreach ($f in [System.IO.Directory]::GetFiles($tp, $pat)) { if ([System.IO.File]::GetLastWriteTime($f) -lt $old) { try { [System.IO.File]::Delete($f) } catch {} } } } } catch {};" ^
  "$global:TOOLKIT_EXIT_CODE = $null; try { if (-not [string]::IsNullOrWhiteSpace($env:TOOL_TITLE)) { $Host.UI.RawUI.WindowTitle = $env:TOOL_TITLE } } catch {}; $p = $env:SCRIPT_PATH;" ^
  "$lines = [System.IO.File]::ReadAllLines($p, [System.Text.Encoding]::ASCII); $m = '#' + '===PS1_START==='; $idx = [Array]::IndexOf($lines, $m);" ^
  "if ($idx -lt 0) { [Console]::Error.WriteLine('[ERROR] Embedded payload marker not found.'); exit 1 }; $code = ($lines[($idx + 1)..($lines.Length - 1)] -join [Environment]::NewLine);" ^
  "try { & ([ScriptBlock]::Create($code)) } catch { Write-Host ('[ERROR] ' + $_.Exception.Message) -ForegroundColor Red; exit 1 }; if ($null -ne $global:TOOLKIT_EXIT_CODE) { exit [int]$global:TOOLKIT_EXIT_CODE };" ^
  "exit [int]$env:TOOL_DEFAULT_EXIT"
set "PS_EXIT=%ERRORLEVEL%"
:: Ctrl+C / Ctrl+Break end PowerShell with STATUS_CONTROL_C_EXIT (0xC000013A): report it as 1 (cancelled)
if "%PS_EXIT%"=="-1073741510" set "PS_EXIT=1"

:: 4. SAFETY NET: PowerShell ended while the no-scroll screen was still active
:: (crash or forced exit). Leave the alternate buffer, then replay the output
:: into the normal buffer so it can be scrolled and copied.
if not exist "%TOOLKIT_REPLAY_FILE%" goto TK_REPLAY_DONE
"%PS5_EXE%" -NoProfile -ExecutionPolicy Bypass -Command "try { [Console]::Write([string][char]27 + '[?1049l') } catch {}"
echo.
echo [INFO] The run ended before the screen was restored. Its output is repeated
echo        below so you can scroll back and copy it.
echo ----------------------------------------------------------------------------
:: The file is UTF-8 (event messages on non-English Windows are not ASCII); "type" would print
:: it in the OEM code page, so PowerShell prints it and "type" is only the fallback.
"%PS5_EXE%" -NoProfile -ExecutionPolicy Bypass -Command "try { Write-Host ([System.IO.File]::ReadAllText($env:TOOLKIT_REPLAY_FILE, [System.Text.Encoding]::UTF8)) } catch { exit 1 }"
if errorlevel 1 type "%TOOLKIT_REPLAY_FILE%"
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
:: The payload reads the shared TOOLKIT_* variables directly.
goto :eof

#===PS1_START===
if ($PSVersionTable.PSVersion.Major -lt 5) { Write-Host '[ERROR] PowerShell 5.1 or later is required.' -ForegroundColor Red; $global:TOOLKIT_EXIT_CODE = 1; return }
Set-StrictMode -Version 2.0
$ErrorActionPreference = 'Stop'

# >>> COMPONENT components/shared/Toolkit-DependencyCheck.ps1
# ============================================================================
# Component : Toolkit-DependencyCheck
# Version   : 1.3.0
# Requires  : Windows PowerShell 5.0 or later or PowerShell 7.x, Set-StrictMode 2.0 safe
# Depends on: none (runs first, before anything else can fail)
# Purpose   : Start-of-run dependency check that tells the user what to do.
#               Test-ToolkitDependencies - Windows build range (with the other edition
#                   to use when outside it), Server Core, Windows PowerShell / PowerShell
#                   version and edition, FullLanguage mode, 32-bit process on 64-bit
#                   Windows, Administrator, required and optional commands, built-in
#                   modules and System32 programs. Each item is Ok, Info, Warn or Block
#                   and carries an Action line in plain words.
#               Get-ToolkitElevationState - admin awareness (1.1.0): elevated or not,
#                   SYSTEM, whether this user can elevate (member of Administrators with
#                   a filtered token) and what to do about it.
#               Get-ToolkitPowerShell7Status - is PowerShell 7 installed (MSI, Microsoft
#                   Store / MSIX, or on PATH; 1.2.0 finds all of them, in the same order
#                   as the launcher), is that version still supported, and can it be
#                   installed safely on this PC (and how). Result has Source.
#               Write-ToolkitDependencyReport - prints the result: blockers, warnings
#                   and advice (every Ok line too with -ShowAll).
#             -Admin None | Recommended | Required (1.1.0) says how much the tool needs
#             Administrator: Required blocks, Recommended warns and lists what is skipped
#             (-AdminOnlyChecks), None says nothing. The old -RequireAdmin $true still
#             works and means -Admin Required.
#             Read-only. Nothing is installed or changed.
# Source    : Written for all six tools in Powershell-sub-components- 1.6.0.
#             PowerShell facts from Microsoft Learn: "Install PowerShell 7 on Windows",
#             "PowerShell Support Lifecycle", "Differences between Windows PowerShell 5.1
#             and PowerShell 7.x" (read 2026-12-01).
# ============================================================================
Set-StrictMode -Version 2.0

# Supported PowerShell 7 releases and their end of support (PowerShell Support
# Lifecycle, read 2026-12-01). Update this table when Microsoft publishes a new release.
$script:ToolkitPs7Support = @(
    @{ Minor = '7.6'; EndOfSupport = [datetime]'2028-11-14'; Kind = 'LTS' },
    @{ Minor = '7.5'; EndOfSupport = [datetime]'2026-11-10'; Kind = 'Stable' },
    @{ Minor = '7.4'; EndOfSupport = [datetime]'2026-11-10'; Kind = 'LTS' }
)
$script:ToolkitPs7Recommended = '7.6 (LTS)'

function Get-ToolkitDepOsFacts {
    # Build, UBR, installation type and architecture from the 64-bit registry view and
    # the environment, without any other component.
    $f = [ordered]@{ Build = 0; InstallationType = ''; ProductName = ''; Is64BitOS = [Environment]::Is64BitOperatingSystem; Architecture = '' }
    try {
        $view = [Microsoft.Win32.RegistryView]::Default
        if ([Environment]::Is64BitOperatingSystem) { $view = [Microsoft.Win32.RegistryView]::Registry64 }
        $base = [Microsoft.Win32.RegistryKey]::OpenBaseKey([Microsoft.Win32.RegistryHive]::LocalMachine, $view)
        $k = $base.OpenSubKey('SOFTWARE\Microsoft\Windows NT\CurrentVersion')
        if ($null -ne $k) {
            $b = 0
            if ([int]::TryParse([string]$k.GetValue('CurrentBuildNumber', ''), [ref]$b)) { $f.Build = $b }
            $f.InstallationType = [string]$k.GetValue('InstallationType', '')
            $f.ProductName = [string]$k.GetValue('ProductName', '')
            $k.Close()
        }
        $e = $base.OpenSubKey('SYSTEM\CurrentControlSet\Control\Session Manager\Environment')
        if ($null -ne $e) { $f.Architecture = [string]$e.GetValue('PROCESSOR_ARCHITECTURE', ''); $e.Close() }
        $base.Close()
    } catch {}
    if ($f.Build -eq 0) { try { $f.Build = [Environment]::OSVersion.Version.Build } catch {} }
    if ([string]::IsNullOrEmpty($f.Architecture)) { $f.Architecture = [string]$env:PROCESSOR_ARCHITECTURE }
    return [PSCustomObject]$f
}

function Get-ToolkitElevationState {
    $r = [ordered]@{ IsAdmin = $false; IsSystem = $false; CanElevate = $false; Identity = ''; Advice = '' }
    try {
        $id = [Security.Principal.WindowsIdentity]::GetCurrent()
        $r.Identity = $id.Name
        $r.IsSystem = ($id.User.Value -eq 'S-1-5-18')
        $r.IsAdmin = ([Security.Principal.WindowsPrincipal]$id).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)
        if (-not $r.IsAdmin) {
            # A filtered (UAC) token still lists the Administrators group, marked deny-only.
            $r.CanElevate = (@($id.Groups | Where-Object { $_.Value -eq 'S-1-5-32-544' }).Count -gt 0)
        }
    } catch {}
    if ($r.IsAdmin) { $r.Advice = 'Running as Administrator.' }
    elseif ($r.CanElevate) { $r.Advice = 'Not elevated. Right-click the .cmd file and choose Run as administrator, or answer Y to the elevation prompt.' }
    else { $r.Advice = 'Not elevated, and this account is not an administrator. Sign in as an administrator, or ask one to run the tool.' }
    return [PSCustomObject]$r
}

function Test-ToolkitMicrosoftPublisher {
    # Is this binary published by Microsoft? Read-only. Two proofs, either is enough:
    #  1. A valid Authenticode signature whose signer is "CN=Microsoft Corporation".
    #  2. For a Microsoft Store / MSIX app (files under WindowsApps, where the alias file cannot be
    #     signature-checked): an installed package with the given name whose publisher is
    #     "CN=Microsoft Corporation" and whose publisher id is 8wekyb3d8bbwe (Microsoft's id).
    param([string]$Path, [string]$PackageName = '')
    $res = [ordered]@{ Verified = $false; Method = ''; Publisher = '' }
    if ([string]::IsNullOrEmpty($Path)) { return [PSCustomObject]$res }
    try {
        $sig = Get-AuthenticodeSignature -LiteralPath $Path -ErrorAction Stop
        if ($null -ne $sig -and [string]$sig.Status -eq 'Valid' -and $null -ne $sig.SignerCertificate) {
            $subj = [string]$sig.SignerCertificate.Subject
            if ($subj -match '^CN=Microsoft Corporation(,|$)') { $res.Verified = $true; $res.Method = 'Signature'; $res.Publisher = 'Microsoft Corporation' }
        }
    } catch {}
    if (-not $res.Verified -and -not [string]::IsNullOrEmpty($PackageName) -and $Path -like '*\WindowsApps\*') {
        try {
            $pk = @(Get-AppxPackage -Name $PackageName -ErrorAction Stop) | Where-Object { [string]$_.PublisherId -eq '8wekyb3d8bbwe' -and [string]$_.Publisher -match '^CN=Microsoft Corporation(,|$)' } | Select-Object -First 1
            if ($null -ne $pk) { $res.Verified = $true; $res.Method = 'Package'; $res.Publisher = 'Microsoft Corporation' }
        } catch {}
    }
    return [PSCustomObject]$res
}

function Get-ToolkitWindowsTerminalStatus {
    # Windows Terminal (stable) from the Microsoft Store: the wt.exe alias, the package folder, or an
    # install under Program Files / the user's Programs folder. Only used when published by Microsoft.
    # Terminal Preview and Canary are not used.
    $r = [ordered]@{ Installed = $false; Path = ''; Source = ''; Verified = $false; Advice = '' }
    $cands = New-Object System.Collections.Generic.List[object]
    $lad = [string]$env:LOCALAPPDATA
    $pf = [string]$env:ProgramW6432
    if ([string]::IsNullOrEmpty($pf)) { $pf = [string]$env:ProgramFiles }
    if (-not [string]::IsNullOrEmpty($lad)) { $cands.Add(@((Join-Path $lad 'Microsoft\WindowsApps\wt.exe'), 'Store')) }
    if (-not [string]::IsNullOrEmpty($pf)) {
        $cands.Add(@((Join-Path $pf 'Windows Terminal\wt.exe'), 'ProgramFiles'))
        try {
            foreach ($d in @(Get-ChildItem -LiteralPath (Join-Path $pf 'WindowsApps') -Directory -Filter 'Microsoft.WindowsTerminal_*__8wekyb3d8bbwe' -ErrorAction Stop | Sort-Object Name)) {
                $cands.Add(@((Join-Path $d.FullName 'wt.exe'), 'Store'))
            }
        } catch {}
    }
    if (-not [string]::IsNullOrEmpty($lad)) { $cands.Add(@((Join-Path $lad 'Programs\Windows Terminal\wt.exe'), 'UserProgram')) }
    foreach ($c in $cands) {
        if (-not (Test-Path -LiteralPath $c[0])) { continue }
        $v = Test-ToolkitMicrosoftPublisher -Path $c[0] -PackageName 'Microsoft.WindowsTerminal'
        if ($v.Verified) { $r.Installed = $true; $r.Path = $c[0]; $r.Source = $c[1]; $r.Verified = $true; break }
        if ($r.Advice -eq '') { $r.Advice = 'A wt.exe at ' + $c[0] + ' was ignored because it could not be verified as published by Microsoft.' }
    }
    if (-not $r.Installed -and $r.Advice -eq '') { $r.Advice = 'Windows Terminal (Microsoft Store) was not found; the tool runs in the console window instead.' }
    return [PSCustomObject]$r
}

function Get-ToolkitPowerShell7Status {
    param([datetime]$Now = (Get-Date))
    $os = Get-ToolkitDepOsFacts
    $pf = [string]$env:ProgramW6432
    if ([string]::IsNullOrEmpty($pf)) { $pf = [string]$env:ProgramFiles }
    $lad = [string]$env:LOCALAPPDATA
    $r = [ordered]@{
        Installed = $false; Path = ''; Source = ''; Version = ''; Supported = $null; EndOfSupport = $null
        Preview = $false; Verified = $false; Publisher = ''; Rejected = ''; StableFallback = 'Windows PowerShell 5.1'
        CanInstall = $false; InstallCommand = ''; Advice = ''; Status = 'Info'
    }
    # Candidates, stable first (same order as the launcher): MSI, pwsh on PATH, the Microsoft Store
    # execution alias, the Store package folder, the Store package list; then the preview builds
    # (preview MSI, preview alias, preview package). A Store / MSIX install lives under WindowsApps,
    # never under Program Files, so the MSI path alone misses it. Every candidate must be published
    # by Microsoft (Test-ToolkitMicrosoftPublisher) or it is ignored and listed in Rejected.
    $cands = New-Object System.Collections.Generic.List[object]
    if (-not [string]::IsNullOrEmpty($pf)) { $cands.Add(@((Join-Path $pf 'PowerShell\7\pwsh.exe'), 'MSI', 'Microsoft.PowerShell', '')) }
    try {
        foreach ($cm in @(Get-Command -Name 'pwsh' -CommandType Application -All -ErrorAction SilentlyContinue)) {
            if (-not [string]::IsNullOrEmpty([string]$cm.Source)) {
                $srcName = 'PATH'
                if ([string]$cm.Source -like '*\WindowsApps\*') { $srcName = 'Store' }
                $cands.Add(@([string]$cm.Source, $srcName, 'Microsoft.PowerShell', ''))
            }
        }
    } catch {}
    if (-not [string]::IsNullOrEmpty($lad)) { $cands.Add(@((Join-Path $lad 'Microsoft\WindowsApps\pwsh.exe'), 'Store', 'Microsoft.PowerShell', '')) }
    if (-not [string]::IsNullOrEmpty($pf)) {
        # Listing WindowsApps needs rights the user may not have; failure just means "not found here".
        try {
            foreach ($d in @(Get-ChildItem -LiteralPath (Join-Path $pf 'WindowsApps') -Directory -Filter 'Microsoft.PowerShell_*__8wekyb3d8bbwe' -ErrorAction Stop | Sort-Object Name)) {
                $cands.Add(@((Join-Path $d.FullName 'pwsh.exe'), 'Store', 'Microsoft.PowerShell', ''))
            }
        } catch {}
    }
    try {
        # Store package list (Get-AppxPackage can be unavailable in some sessions, which is fine).
        $pkg = @(Get-AppxPackage -Name 'Microsoft.PowerShell' -ErrorAction Stop) | Sort-Object { [version]$_.Version } | Select-Object -Last 1
        if ($null -ne $pkg -and -not [string]::IsNullOrEmpty([string]$pkg.InstallLocation)) {
            $cands.Add(@((Join-Path ([string]$pkg.InstallLocation) 'pwsh.exe'), 'Store', 'Microsoft.PowerShell', [string]$pkg.Version))
        }
    } catch {}
    if (-not [string]::IsNullOrEmpty($pf)) { $cands.Add(@((Join-Path $pf 'PowerShell\7-preview\pwsh.exe'), 'MSI', 'Microsoft.PowerShellPreview', '')) }
    if (-not [string]::IsNullOrEmpty($lad)) { $cands.Add(@((Join-Path $lad 'Microsoft\WindowsApps\pwsh-preview.exe'), 'Store', 'Microsoft.PowerShellPreview', '')) }
    try {
        $pkp = @(Get-AppxPackage -Name 'Microsoft.PowerShellPreview' -ErrorAction Stop) | Sort-Object { [version]$_.Version } | Select-Object -Last 1
        if ($null -ne $pkp -and -not [string]::IsNullOrEmpty([string]$pkp.InstallLocation)) {
            $cands.Add(@((Join-Path ([string]$pkp.InstallLocation) 'pwsh.exe'), 'Store', 'Microsoft.PowerShellPreview', [string]$pkp.Version))
        }
    } catch {}
    $stable = $null; $preview = $null; $rejected = New-Object System.Collections.Generic.List[string]
    foreach ($c in $cands) {
        if ($null -ne $stable) { break }
        $cp = [string]$c[0]
        if (-not (Test-Path -LiteralPath $cp)) { continue }
        $ver = [string]$c[3]
        if ($ver -eq '') { try { $ver = [string](Get-Item -LiteralPath $cp -ErrorAction Stop).VersionInfo.ProductVersion } catch {} }
        $isPre = ($cp -match '\\7-preview\\|pwsh-preview\.exe|PowerShellPreview') -or ($ver -match '-(preview|rc)') -or ([string]$c[2] -like '*Preview')
        $pk = [string]$c[2]
        if ($isPre) { $pk = 'Microsoft.PowerShellPreview' }
        $v = Test-ToolkitMicrosoftPublisher -Path $cp -PackageName $pk
        if (-not $v.Verified) { $rejected.Add($cp); continue }
        $hit = [PSCustomObject]@{ Path = $cp; Source = [string]$c[1]; Version = $ver; Publisher = $v.Publisher; Preview = $isPre }
        if ($isPre) { if ($null -eq $preview) { $preview = $hit } } else { $stable = $hit }
    }
    $pick = $stable
    if ($null -eq $pick) { $pick = $preview }
    $r.Rejected = ($rejected.ToArray() -join '; ')
    if ($null -ne $pick) {
        $r.Installed = $true; $r.Verified = $true
        $r.Path = $pick.Path; $r.Source = $pick.Source; $r.Version = $pick.Version; $r.Publisher = $pick.Publisher; $r.Preview = $pick.Preview
        if ([string]::IsNullOrEmpty($r.Version)) {
            # The Store alias is a reparse point that does not report a file version; ask the package.
            try {
                $pn = 'Microsoft.PowerShell'
                if ($r.Preview) { $pn = 'Microsoft.PowerShellPreview' }
                $pk2 = @(Get-AppxPackage -Name $pn -ErrorAction Stop) | Sort-Object { [version]$_.Version } | Select-Object -Last 1
                if ($null -ne $pk2) { $r.Version = [string]$pk2.Version }
            } catch {}
        }
        $mm = [regex]::Match([string]$r.Version, '^(\d+\.\d+)')
        if (-not $r.Preview) {
            $row = $null
            if ($mm.Success) { $row = @($script:ToolkitPs7Support | Where-Object { $_.Minor -eq $mm.Groups[1].Value }) | Select-Object -First 1 }
            if ($null -ne $row) {
                $r.EndOfSupport = $row.EndOfSupport
                $r.Supported = ($Now -le $row.EndOfSupport)
            } elseif ($mm.Success) {
                $r.Supported = ([version]($mm.Groups[1].Value + '.0') -gt [version]'7.6.0')
            }
        }
    }
    $arch = ([string]$os.Architecture).ToUpperInvariant()
    $isServer = ([string]$os.InstallationType -like 'Server*')
    $isCore = ([string]$os.InstallationType -eq 'Server Core')
    if (-not $os.Is64BitOS -or $arch -eq 'X86') {
        $r.CanInstall = $false
        $r.Advice = 'This is 32-bit Windows. Microsoft publishes PowerShell 7 only for x64 and Arm64, so keep using Windows PowerShell 5.1 (the tool supports it).'
    } else {
        $r.CanInstall = $true
        # Since 7.6.0 winget installs the MSIX (Store) package by default. The launcher and this check
        # both find the MSI and the Store package, so the default winget command is enough; do not
        # add --installer-type wix on a PC that already has the Store copy (that would add a second one).
        if ($isServer -and [int]$os.Build -lt 26100) {
            $r.InstallCommand = 'Download the PowerShell 7.6 MSI (x64 or Arm64) from https://github.com/PowerShell/PowerShell/releases and run it as Administrator (winget is not available on Windows Server 2022 or earlier).'
        } elseif ($isCore) {
            $r.InstallCommand = 'Use the PowerShell 7.6 MSI or ZIP package from https://github.com/PowerShell/PowerShell/releases (winget is only included with Desktop Experience).'
        } else {
            $r.InstallCommand = 'winget install --id Microsoft.PowerShell --source winget'
        }
        if ($r.Installed -and $r.Preview) {
            $r.Status = 'Warn'
            $r.Advice = 'Only PowerShell 7 PREVIEW (' + $r.Version + ', ' + $r.Source + ') is installed. Preview builds are pre-release and not supported for production use. The launcher asks before using it (or use /AllowPreview) and otherwise falls back to Windows PowerShell 5.1. Install the stable release to avoid the question: ' + $r.InstallCommand
        } elseif ($r.Installed -and $r.Supported -eq $false) {
            $r.Status = 'Warn'
            $upd = $r.InstallCommand
            if ($r.Source -eq 'Store') { $upd = 'update it in the Microsoft Store (Downloads and updates), or: winget upgrade --id Microsoft.PowerShell' }
            elseif ($r.InstallCommand -like 'winget*') { $upd = 'winget upgrade --id Microsoft.PowerShell' }
            $r.Advice = 'PowerShell ' + $r.Version + ' is out of support. Update it to ' + $script:ToolkitPs7Recommended + ', or run the tool with /ForcePS5. Update: ' + $upd
        } elseif ($r.Installed) {
            $r.Advice = 'PowerShell ' + $r.Version + ' is installed (' + $r.Source + ') and supported.'
        } else {
            $rj = ''
            if ($r.Rejected -ne '') { $rj = ' A pwsh.exe at ' + $r.Rejected + ' was ignored because it could not be verified as published by Microsoft.' }
            $r.Advice = 'PowerShell 7 is not installed.' + $rj + ' It is optional: this tool runs on Windows PowerShell 5.1. It is safe to add because it installs side by side and does not replace Windows PowerShell 5.1. To install: ' + $r.InstallCommand
        }
    }
    return [PSCustomObject]$r
}

function Test-ToolkitDependencies {
    param(
        [string]$ToolName = 'This tool',
        [int]$MinimumBuild = 10240,
        [int]$MaximumBuild = 0,
        [string]$OutsideBuildAction = '',
        [version]$MinimumPSVersion = '5.1',
        [bool]$AllowServerCore = $true,
        [bool]$RequireAdmin = $false,
        [ValidateSet('None', 'Recommended', 'Required')]
        [string]$Admin = 'None',
        [string[]]$AdminOnlyChecks = @(),
        [bool]$Require64BitProcess = $false,
        [string[]]$Commands = @(),
        [string[]]$OptionalCommands = @(),
        [string[]]$Modules = @(),
        [string[]]$Programs = @(),
        [bool]$IncludePowerShell7Advice = $true
    )
    $items = New-Object System.Collections.Generic.List[object]
    $add = {
        param($Name, $Status, $Detail, $Action)
        $items.Add([PSCustomObject]@{ Name = $Name; Status = $Status; Detail = $Detail; Action = $Action })
    }
    $os = Get-ToolkitDepOsFacts

    # Windows build range: the other edition of the tool covers the rest.
    $b = [int]$os.Build
    $outside = ($b -gt 0 -and ($b -lt $MinimumBuild -or ($MaximumBuild -gt 0 -and $b -gt $MaximumBuild)))
    $range = 'build ' + $MinimumBuild + $(if ($MaximumBuild -gt 0) { ' to ' + $MaximumBuild } else { ' or later' })
    if ($outside) {
        $act = $OutsideBuildAction
        if ([string]::IsNullOrEmpty($act)) { $act = 'Use a Windows version this tool supports (' + $range + ').' }
        & $add 'Windows build' 'Block' ('Build ' + $b + ' is outside ' + $range + '.') $act
    } else {
        & $add 'Windows build' 'Ok' ('Build ' + $b + ' (' + $range + ')') ''
    }

    if ([string]$os.InstallationType -eq 'Server Core') {
        if ($AllowServerCore) { & $add 'Server Core' 'Info' 'Server Core: no desktop programs (Event Viewer, Notepad) to open reports.' 'Copy the report folder to a PC with a desktop to read it.' }
        else { & $add 'Server Core' 'Block' 'This tool needs Windows with a desktop.' 'Run it on Windows Server with Desktop Experience or on Windows 10/11.' }
    }

    # PowerShell version and edition.
    $psv = $PSVersionTable.PSVersion
    $ed = 'Desktop'
    try { $ed = [string]$PSVersionTable.PSEdition } catch {}
    $psName = $(if ($ed -eq 'Core') { 'PowerShell ' } else { 'Windows PowerShell ' }) + $psv.ToString()
    if ($psv -lt $MinimumPSVersion) {
        & $add 'PowerShell version' 'Block' ($psName + ' is older than ' + $MinimumPSVersion + '.') 'Windows PowerShell 5.1 is part of Windows 10 version 1607 (Anniversary Update) and Windows Server 2016 and later. Update Windows to get it.'
    } else {
        & $add 'PowerShell version' 'Ok' $psName ''
    }

    # FullLanguage mode (the launcher checks this too; a direct .ps1 run does not).
    $lm = 'FullLanguage'
    try { $lm = [string]$ExecutionContext.SessionState.LanguageMode } catch {}
    if ($lm -ne 'FullLanguage') {
        & $add 'Language mode' 'Block' ('PowerShell runs in ' + $lm + ' mode (AppLocker or App Control for Business policy).') 'Ask the administrator of this PC to allow the tool, or run it where FullLanguage mode is allowed.'
    }

    # 32-bit PowerShell on 64-bit Windows sees a redirected registry and System32.
    if ([Environment]::Is64BitOperatingSystem -and -not [Environment]::Is64BitProcess) {
        $st = $(if ($Require64BitProcess) { 'Block' } else { 'Warn' })
        & $add '64-bit PowerShell' $st 'This is 32-bit PowerShell on 64-bit Windows; some modules (BitLocker, Storage, Appx) and System32 programs are not visible.' 'Start the tool from its .cmd file, which opens 64-bit PowerShell, or run %SystemRoot%\System32\WindowsPowerShell\v1.0\powershell.exe.'
    }

    if ($RequireAdmin) { $Admin = 'Required' }
    $elev = Get-ToolkitElevationState
    if ($Admin -ne 'None' -and -not $elev.IsAdmin) {
        if ($Admin -eq 'Required') {
            & $add 'Administrator' 'Block' 'The session is not elevated.' $elev.Advice
        } else {
            $skipped = ''
            if (@($AdminOnlyChecks).Count -gt 0) { $skipped = ' Skipped without it: ' + (@($AdminOnlyChecks) -join ', ') + '.' }
            & $add 'Administrator' 'Warn' ('Not elevated, so the results are partial.' + $skipped) $elev.Advice
        }
    }

    foreach ($c in @($Commands)) {
        if ([string]::IsNullOrEmpty($c)) { continue }
        if ($null -eq (Get-Command -Name $c -ErrorAction SilentlyContinue)) {
            & $add ('Command ' + $c) 'Block' ($c + ' is not available in ' + $psName + '.') $(if ($ed -eq 'Core') { 'Run the tool with /ForcePS5 to use Windows PowerShell 5.1.' } else { 'This Windows installation is missing a built-in part; run the System Repair Toolkit or DISM /RestoreHealth.' })
        }
    }
    foreach ($c in @($OptionalCommands)) {
        if ([string]::IsNullOrEmpty($c)) { continue }
        if ($null -eq (Get-Command -Name $c -ErrorAction SilentlyContinue)) {
            & $add ('Command ' + $c) 'Warn' ($c + ' is not available; the checks that use it are skipped.') 'Nothing to do unless you need those checks; the Windows feature that provides it may not be installed on this edition.'
        }
    }
    foreach ($m in @($Modules)) {
        if ([string]::IsNullOrEmpty($m)) { continue }
        if ($null -eq (Get-Module -ListAvailable -Name $m -ErrorAction SilentlyContinue)) {
            & $add ('Module ' + $m) 'Warn' ('The built-in ' + $m + ' module is not available.') 'The checks that need it are skipped. It ships with Windows features that may not be installed on this edition.'
        }
    }
    $sysDir = [string][Environment]::SystemDirectory
    foreach ($p in @($Programs)) {
        if ([string]::IsNullOrEmpty($p) -or [string]::IsNullOrEmpty($sysDir)) { continue }
        $full = Join-Path $sysDir $p
        if (-not (Test-Path -LiteralPath $full)) {
            & $add ('Program ' + $p) 'Block' ($p + ' was not found in ' + [Environment]::SystemDirectory + '.') 'This Windows installation is missing a built-in program; run the System Repair Toolkit or DISM /RestoreHealth.'
        }
    }

    $ps7 = $null
    if ($IncludePowerShell7Advice) {
        $ps7 = Get-ToolkitPowerShell7Status
        if ($ps7.Status -eq 'Warn') { & $add 'PowerShell 7' 'Warn' $ps7.Advice '' }
        else { & $add 'PowerShell 7' 'Info' $ps7.Advice '' }
    }

    $blocked = @($items | Where-Object { $_.Status -eq 'Block' }).Count
    $warned = @($items | Where-Object { $_.Status -eq 'Warn' }).Count
    return [PSCustomObject]@{
        ToolName = $ToolName; Ok = ($blocked -eq 0); Blocked = $blocked; Warnings = $warned
        Items = $items.ToArray(); Os = $os; PowerShell7 = $ps7; Elevation = $elev
    }
}

function Write-ToolkitDependencyReport {
    param(
        [Parameter(Mandatory = $true)]$Result,
        [switch]$ShowAll
    )
    $title = '[DEPENDENCIES] ' + $Result.ToolName + ': '
    if ($Result.Blocked -gt 0) { Write-Host ($title + $Result.Blocked + ' blocker(s), ' + $Result.Warnings + ' warning(s)') -ForegroundColor Red }
    elseif ($Result.Warnings -gt 0) { Write-Host ($title + 'ready, ' + $Result.Warnings + ' warning(s)') -ForegroundColor Yellow }
    else { Write-Host ($title + 'ready') -ForegroundColor Green }
    foreach ($i in @($Result.Items)) {
        # Ok lines only with -ShowAll; Info lines (PowerShell 7 advice, Server Core) always.
        if (-not $ShowAll -and $i.Status -eq 'Ok') { continue }
        $color = 'Gray'
        $tag = '[OK]   '
        switch ($i.Status) {
            'Block' { $color = 'Red'; $tag = '[BLOCK]' }
            'Warn'  { $color = 'Yellow'; $tag = '[WARN] ' }
            'Info'  { $color = 'Cyan'; $tag = '[INFO] ' }
        }
        Write-Host ('  ' + $tag + ' ' + $i.Name + ': ' + $i.Detail) -ForegroundColor $color
        if (-not [string]::IsNullOrEmpty([string]$i.Action)) { Write-Host ('          Action: ' + $i.Action) -ForegroundColor $color }
    }
}
# <<< COMPONENT components/shared/Toolkit-DependencyCheck.ps1
# >>> COMPONENT components/shared/Toolkit-SafeHelpers.ps1
# ============================================================================
# Component : Toolkit-SafeHelpers
# Version   : 1.2.0
# Requires  : Windows PowerShell 5.1 or PowerShell 7.x, Set-StrictMode 2.0 safe
# Depends on: nothing
# Purpose   : Small StrictMode-safe building blocks used by every tool.
#               Get-ToolkitSafeProperty     - read a property without throwing
#               Get-ToolkitItemCount        - count $null / scalar / array safely
#               Invoke-ToolkitNativeCommand - run an .exe, capture stdout+stderr
#                                             and the exit code without PS 5.1
#                                             NativeCommandError under
#                                             ErrorActionPreference = Stop
#               Test-ToolkitAdministrator   - elevated token check
#               Test-ToolkitInteractiveSession - safe to prompt the user?
#               Get-ToolkitRegValue         - read one registry value or a default
#               Get-ToolkitRegistryItem     - all values of a key, 64-bit view (1.1.0)
#               Test-ToolkitRegistryKey     - key exists, 64-bit view (1.1.0)
#             1.2.0: Invoke-ToolkitNativeCommand writes the command line, exit code,
#             duration and output size to the run log (Write-ToolkitTrace from
#             Toolkit-Log, when that component is present; nothing is shown on screen).
#             1.1.0: a 32-bit PowerShell on 64-bit Windows sees HKLM\SOFTWARE
#             through WOW6432Node, where CurrentVersion lacks values such as
#             UBR and InstallDate and the servicing keys do not exist. The two
#             new functions always read the native (64-bit) view, and
#             Get-ToolkitRegValue now uses them.
# Source    : Windows11-EventViewer-Diagnostic v2.5.0 (Common-Helpers.ps1),
#             and Audit Mode v3.1.0 (Get-RegVal), renamed with the Toolkit-
#             prefix. Behaviour is unchanged.
# ============================================================================
Set-StrictMode -Version 2.0

function Get-ToolkitSafeProperty {
    param(
        [Parameter(Mandatory = $false)]
        $InputObject,
        [Parameter(Mandatory = $true)]
        [string]$PropertyName,
        [Parameter(Mandatory = $false)]
        $DefaultValue = $null
    )
    if ($null -eq $InputObject) { return $DefaultValue }
    $prop = $InputObject.PSObject.Properties[$PropertyName]
    if ($null -eq $prop) { return $DefaultValue }
    if ($null -eq $prop.Value) { return $DefaultValue }
    return $prop.Value
}

function Get-ToolkitItemCount {
    param(
        [Parameter(Mandatory = $false)]
        $Items
    )
    if ($null -eq $Items) { return 0 }
    if ($Items -is [System.Array]) { return $Items.Count }
    if ($Items -is [System.Collections.ICollection]) { return $Items.Count }
    return 1
}

function Invoke-ToolkitNativeCommand {
    param(
        [Parameter(Mandatory = $true)]
        [string]$FilePath,
        [Parameter(Mandatory = $false)]
        [string[]]$Arguments = @()
    )
    $prevEap = $ErrorActionPreference
    $lines = New-Object System.Collections.Generic.List[string]
    $code = -1
    $sw = [System.Diagnostics.Stopwatch]::StartNew()
    try {
        $ErrorActionPreference = 'Continue'
        $rawOut = @(& $FilePath @Arguments 2>&1)
        $code = $LASTEXITCODE
        foreach ($item in $rawOut) {
            if ($null -ne $item) {
                $lines.Add([string]$item)
            }
        }
    } catch {
        $lines.Add($_.Exception.Message)
        if ($code -eq 0 -or $code -eq -1) { $code = 1 }
    } finally {
        $ErrorActionPreference = $prevEap
    }
    if (Test-Path -LiteralPath 'Function:\Write-ToolkitTrace') {
        Write-ToolkitTrace 'CMD' ($FilePath + ' ' + ($Arguments -join ' ') + ' => exit ' + $code + ', ' + $lines.Count + ' line(s), ' + [int]$sw.Elapsed.TotalMilliseconds + ' ms')
    }
    return [PSCustomObject]@{
        ExitCode = $code
        Output   = @($lines.ToArray())
    }
}

function Test-ToolkitAdministrator {
    try {
        $id = [Security.Principal.WindowsIdentity]::GetCurrent()
        $principal = New-Object Security.Principal.WindowsPrincipal($id)
        return $principal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)
    } catch {
        return $false
    }
}

function Test-ToolkitInteractiveSession {
    if ($env:TOOLKIT_NONINTERACTIVE -eq '1') { return $false }
    try {
        if (-not [Environment]::UserInteractive) { return $false }
        if ([Console]::IsInputRedirected) { return $false }
        return $true
    } catch {
        return $false
    }
}

function ConvertTo-ToolkitNativeRegPath {
    param([string]$Path)
    $m = [regex]::Match($Path, '^(?i)(HKLM|HKEY_LOCAL_MACHINE|HKCU|HKEY_CURRENT_USER):?\\(.*)$')
    if (-not $m.Success) { return $null }
    $hive = [Microsoft.Win32.RegistryHive]::LocalMachine
    if ($m.Groups[1].Value -match '^(?i)HKCU|HKEY_CURRENT_USER$') { $hive = [Microsoft.Win32.RegistryHive]::CurrentUser }
    return @($hive, $m.Groups[2].Value.TrimEnd('\'))
}

function Open-ToolkitNativeRegKey {
    param([string]$Path)
    $parts = ConvertTo-ToolkitNativeRegPath -Path $Path
    if ($null -eq $parts) { return $null }
    $view = [Microsoft.Win32.RegistryView]::Default
    if ([Environment]::Is64BitOperatingSystem) { $view = [Microsoft.Win32.RegistryView]::Registry64 }
    $base = [Microsoft.Win32.RegistryKey]::OpenBaseKey($parts[0], $view)
    try {
        return $base.OpenSubKey($parts[1], $false)
    } finally {
        $base.Dispose()
    }
}

function Test-ToolkitRegistryKey {
    param(
        [Parameter(Mandatory = $true)]
        [string]$Path
    )
    try {
        $k = Open-ToolkitNativeRegKey -Path $Path
        if ($null -eq $k) {
            if ($null -eq (ConvertTo-ToolkitNativeRegPath -Path $Path)) { return (Test-Path -LiteralPath $Path) }
            return $false
        }
        $k.Dispose()
        return $true
    } catch {
        return (Test-Path -LiteralPath $Path)
    }
}

function Get-ToolkitRegistryItem {
    param(
        [Parameter(Mandatory = $true)]
        [string]$Path
    )
    try {
        $k = Open-ToolkitNativeRegKey -Path $Path
        if ($null -eq $k) {
            if ($null -eq (ConvertTo-ToolkitNativeRegPath -Path $Path)) {
                return (Get-ItemProperty -LiteralPath $Path -ErrorAction Stop)
            }
            return $null
        }
        try {
            $h = [ordered]@{}
            foreach ($n in $k.GetValueNames()) {
                $key = $n
                if ([string]::IsNullOrEmpty($key)) { $key = '(default)' }
                $h[$key] = $k.GetValue($n, $null, [Microsoft.Win32.RegistryValueOptions]::None)
            }
            return [PSCustomObject]$h
        } finally {
            $k.Dispose()
        }
    } catch {
        try { return (Get-ItemProperty -LiteralPath $Path -ErrorAction Stop) } catch { return $null }
    }
}

function Get-ToolkitRegValue {
    param(
        [Parameter(Mandatory = $true)]
        [string]$Path,
        [Parameter(Mandatory = $true)]
        [string]$Name,
        [Parameter(Mandatory = $false)]
        $DefaultValue = $null
    )
    $item = Get-ToolkitRegistryItem -Path $Path
    if ($null -eq $item) { return $DefaultValue }
    return (Get-ToolkitSafeProperty -InputObject $item -PropertyName $Name -DefaultValue $DefaultValue)
}
# <<< COMPONENT components/shared/Toolkit-SafeHelpers.ps1

# >>> COMPONENT components/shared/Toolkit-ScrollbackReplay.ps1
# ============================================================================
# Component : Toolkit-ScrollbackReplay
# Version   : 1.1.1
# Requires  : Windows PowerShell 5.1 or PowerShell 7.x, Set-StrictMode 2.0 safe
# Depends on: nothing (self-contained)
# Purpose   : Run the tool inside the VT alternate screen buffer ("no-scroll",
#             so the window never scrolls into empty black space), then at
#             finish / error / Ctrl+C return to the normal buffer and REPLAY
#             everything that was printed, so the operator can scroll back and
#             copy/paste the full session text.
#
# How it works
#   1. Enter-ToolkitAltBuffer switches to the alternate buffer and turns on
#      capture. While capture is on, the Write-Host proxy below records every
#      Write-Host call (text, colors, -NoNewline) in memory and, when the
#      launcher provides $env:TOOLKIT_REPLAY_FILE, appends the plain text to
#      that file as a crash-safe copy.
#   2. Exit-ToolkitAltBuffer switches back to the normal buffer and re-prints
#      the captured output (with its colors) between two banner lines, then
#      deletes TOOLKIT_REPLAY_FILE. Call it from the outermost finally block.
#   3. Wait-ToolkitExitKey shows the close prompt in the normal buffer, after
#      QuickEdit has been restored, so text can be selected and copied.
#   4. Launcher contract (crash safety): if PowerShell dies before step 2,
#      TOOLKIT_REPLAY_FILE still exists. The .cmd launcher then emits
#      ESC[?1049l, types the file and pauses. See launcher/ in this repo.
#
# Recommended finally-block order
#   Stop-Transcript (if used) -> restore console input mode (QuickEdit) ->
#   Exit-ToolkitAltBuffer -> Wait-ToolkitExitKey -> other cleanup.
#
# Notes
#   - Only Write-Host output is captured. Output written with
#     [Console]::Write, native tools printing straight to the console, and
#     prompt text typed by choice.exe / Read-Host are not captured.
#   - The proxy is transparent: it forwards the exact bound parameters to
#     Microsoft.PowerShell.Utility\Write-Host, so Start-Transcript still
#     records the output as before.
#   - Capture is capped (default 20000 records); the oldest records are
#     dropped first and the replay banner says how many were dropped.
# ============================================================================
Set-StrictMode -Version 2.0

$script:ToolkitCaptureEnabled  = $false
$script:ToolkitCaptureMax      = 20000
$script:ToolkitCaptureDropped  = 0
$script:ToolkitCaptureBuffer   = New-Object System.Collections.Generic.List[object]
$script:ToolkitAltBufferActive = $false
$script:ToolkitReplayFileOk    = $false
if ($null -eq (Get-Variable -Name ToolkitActivityLineVisible -Scope Script -ErrorAction SilentlyContinue)) {
    $script:ToolkitActivityLineVisible = $false
}

function Write-Host {
    [CmdletBinding()]
    param(
        [Parameter(Mandatory = $false, Position = 0, ValueFromPipeline = $true)]
        [AllowNull()]
        [object]$Object,
        [Parameter(Mandatory = $false)]
        [switch]$NoNewline,
        [Parameter(Mandatory = $false)]
        [object]$Separator,
        [Parameter(Mandatory = $false)]
        [System.ConsoleColor]$ForegroundColor,
        [Parameter(Mandatory = $false)]
        [System.ConsoleColor]$BackgroundColor
    )
    process {
        # A live status line from Toolkit-Activity is erased first so normal
        # output never lands on top of it.
        if ($script:ToolkitActivityLineVisible) {
            try { Clear-ToolkitActivityStatus } catch {}
        }
        if ($script:ToolkitCaptureEnabled) {
            try { Add-ToolkitCaptureRecord -BoundParameters $PSBoundParameters } catch {}
        }
        Microsoft.PowerShell.Utility\Write-Host @PSBoundParameters
    }
}

function Add-ToolkitCaptureRecord {
    param(
        [Parameter(Mandatory = $true)]
        [System.Collections.IDictionary]$BoundParameters
    )
    # $PSBoundParameters is a Dictionary[string, object]. Its IDictionary.Contains is an
    # explicit interface member that PowerShell 7 cannot call ("Cannot find an overload
    # for Contains"), which left the replay empty. The key list is read instead.
    $keys = @($BoundParameters.Keys | ForEach-Object { [string]$_ })
    $text = ''
    if (($keys -contains 'Object') -and $null -ne $BoundParameters['Object']) {
        $obj = $BoundParameters['Object']
        if (($obj -is [System.Collections.IEnumerable]) -and -not ($obj -is [string])) {
            $sep = ' '
            if (($keys -contains 'Separator') -and $null -ne $BoundParameters['Separator']) {
                $sep = [string]$BoundParameters['Separator']
            }
            $parts = New-Object System.Collections.Generic.List[string]
            foreach ($item in $obj) { $parts.Add([string]$item) }
            $text = ($parts.ToArray() -join $sep)
        } else {
            $text = [string]$obj
        }
    }
    $noNl = $false
    if (($keys -contains 'NoNewline')) { $noNl = [bool]$BoundParameters['NoNewline'] }
    $fg = ''
    if (($keys -contains 'ForegroundColor')) { $fg = [string]$BoundParameters['ForegroundColor'] }
    $bg = ''
    if (($keys -contains 'BackgroundColor')) { $bg = [string]$BoundParameters['BackgroundColor'] }

    if ($script:ToolkitCaptureBuffer.Count -ge $script:ToolkitCaptureMax) {
        $script:ToolkitCaptureBuffer.RemoveAt(0)
        $script:ToolkitCaptureDropped++
    }
    $script:ToolkitCaptureBuffer.Add([PSCustomObject]@{
        Text      = $text
        NoNewline = $noNl
        Fg        = $fg
        Bg        = $bg
    })

    if ($script:ToolkitReplayFileOk) {
        try {
            $line = $text
            if (-not $noNl) { $line = $line + [Environment]::NewLine }
            [System.IO.File]::AppendAllText($env:TOOLKIT_REPLAY_FILE, $line, (New-Object System.Text.UTF8Encoding($false)))
        } catch {
            $script:ToolkitReplayFileOk = $false
        }
    }
}

function Enter-ToolkitAltBuffer {
    if ($script:ToolkitAltBufferActive) { return $true }
    try {
        $esc = [char]27
        [Console]::Write(($esc + '[?1049h' + $esc + '[2J' + $esc + '[H'))
    } catch {
        return $false
    }
    $script:ToolkitAltBufferActive = $true
    $script:ToolkitCaptureBuffer.Clear()
    $script:ToolkitCaptureDropped = 0
    $script:ToolkitReplayFileOk = $false
    if (-not [string]::IsNullOrWhiteSpace($env:TOOLKIT_REPLAY_FILE)) {
        try {
            [System.IO.File]::WriteAllText($env:TOOLKIT_REPLAY_FILE, '', (New-Object System.Text.UTF8Encoding($false)))
            $script:ToolkitReplayFileOk = $true
        } catch {
            $script:ToolkitReplayFileOk = $false
        }
    }
    $script:ToolkitCaptureEnabled = $true
    return $true
}

function Invoke-ToolkitCaptureReplay {
    $count = $script:ToolkitCaptureBuffer.Count
    if ($count -eq 0) { return }
    $rule = '----------------------------------------------------------------------------'
    Microsoft.PowerShell.Utility\Write-Host ''
    Microsoft.PowerShell.Utility\Write-Host $rule -ForegroundColor DarkGray
    Microsoft.PowerShell.Utility\Write-Host ' SESSION OUTPUT (scrollback restored - scroll up, select and copy as needed)' -ForegroundColor DarkGray
    if ($script:ToolkitCaptureDropped -gt 0) {
        Microsoft.PowerShell.Utility\Write-Host (' Note: the first ' + $script:ToolkitCaptureDropped + ' line(s) were dropped from this replay; see the log file for the full text.') -ForegroundColor DarkGray
    }
    Microsoft.PowerShell.Utility\Write-Host $rule -ForegroundColor DarkGray
    foreach ($rec in $script:ToolkitCaptureBuffer) {
        $p = @{ Object = $rec.Text }
        if ($rec.NoNewline) { $p['NoNewline'] = $true }
        if (-not [string]::IsNullOrEmpty($rec.Fg)) { $p['ForegroundColor'] = $rec.Fg }
        if (-not [string]::IsNullOrEmpty($rec.Bg)) { $p['BackgroundColor'] = $rec.Bg }
        try {
            Microsoft.PowerShell.Utility\Write-Host @p
        } catch {
            try { [Console]::WriteLine($rec.Text) } catch {}
        }
    }
    Microsoft.PowerShell.Utility\Write-Host ''
    Microsoft.PowerShell.Utility\Write-Host $rule -ForegroundColor DarkGray
    Microsoft.PowerShell.Utility\Write-Host ' END OF SESSION OUTPUT' -ForegroundColor DarkGray
    Microsoft.PowerShell.Utility\Write-Host $rule -ForegroundColor DarkGray
}

function Exit-ToolkitAltBuffer {
    param(
        [Parameter(Mandatory = $false)]
        [switch]$NoReplay
    )
    if (-not $script:ToolkitAltBufferActive) { return }
    $script:ToolkitCaptureEnabled = $false
    try { [Console]::Write(([char]27 + '[?1049l')) } catch {}
    $script:ToolkitAltBufferActive = $false
    if (-not $NoReplay) {
        try { Invoke-ToolkitCaptureReplay } catch {}
    }
    $script:ToolkitCaptureBuffer.Clear()
    if (-not [string]::IsNullOrWhiteSpace($env:TOOLKIT_REPLAY_FILE)) {
        try {
            if (Test-Path -LiteralPath $env:TOOLKIT_REPLAY_FILE) {
                Remove-Item -LiteralPath $env:TOOLKIT_REPLAY_FILE -Force -ErrorAction SilentlyContinue
            }
        } catch {}
    }
    $script:ToolkitReplayFileOk = $false
}

function Wait-ToolkitExitKey {
    param(
        [Parameter(Mandatory = $false)]
        [string]$PausedFlagPath = '',
        [Parameter(Mandatory = $false)]
        [string]$Message = 'Press ENTER or ESC to close this window...'
    )
    $prevCtrlC = $false
    $ctrlCSet = $false
    try {
        Microsoft.PowerShell.Utility\Write-Host ''
        Microsoft.PowerShell.Utility\Write-Host '============================================================================' -ForegroundColor DarkGray
        Microsoft.PowerShell.Utility\Write-Host 'Tip: select text with the mouse and press Ctrl+C or ENTER to copy it.' -ForegroundColor DarkGray
        Microsoft.PowerShell.Utility\Write-Host $Message -ForegroundColor White -NoNewline
        try {
            $prevCtrlC = [Console]::TreatControlCAsInput
            [Console]::TreatControlCAsInput = $true
            $ctrlCSet = $true
        } catch {}
        Start-Sleep -Milliseconds 250
        while ([Console]::KeyAvailable) { [void][Console]::ReadKey($true) }
        while ($true) {
            $k = [Console]::ReadKey($true)
            if ($k.Key -eq [ConsoleKey]::Enter -or $k.Key -eq [ConsoleKey]::Escape) { break }
        }
        Microsoft.PowerShell.Utility\Write-Host ''
    } catch {
        try { [void](Read-Host '') } catch {}
    } finally {
        if ($ctrlCSet) {
            try { [Console]::TreatControlCAsInput = $prevCtrlC } catch {}
        }
    }
    if (-not [string]::IsNullOrWhiteSpace($PausedFlagPath)) {
        try { [System.IO.File]::WriteAllText($PausedFlagPath, '1', [System.Text.Encoding]::ASCII) } catch {}
    }
}
# <<< COMPONENT components/shared/Toolkit-ScrollbackReplay.ps1

# >>> COMPONENT components/shared/Toolkit-SessionGuards.ps1
# ============================================================================
# Component : Toolkit-SessionGuards
# Version   : 1.0.1
# Requires  : Windows PowerShell 5.1 or PowerShell 7.x, Set-StrictMode 2.0 safe
# Depends on: console/Toolkit-ScrollbackReplay.ps1 (Enter-/Exit-ToolkitAltBuffer)
# Purpose   : Session-only console and power guards. Nothing is written to the
#             registry or the power plan; everything is restored on exit.
#               - QuickEdit off while running (a stray click can't pause the run)
#               - Idle sleep blocked while running (SetThreadExecutionState)
#               - VT processing enabled on conhost.exe so escape codes work
#               - No-scroll alternate buffer (default on, -AllowScroll to skip)
#               - Windows Terminal taskbar progress (OSC 9;4)
#             Exit-ToolkitSessionGuards restores QuickEdit FIRST, then leaves
#             the alternate buffer and replays the session output, so the
#             operator can scroll back and select/copy text immediately.
# Source    : Merged from Windows11-EventViewer-Diagnostic v2.5.0
#             (Session-Guards.ps1) and Windows11-AuditMode-Sysprep v3.1.0
#             (Repair-ConsoleProgress.ps1).
#             1.0.1: VT support is checked on the console itself, not assumed from
#             WT_SESSION. A console window started from Windows Terminal (for
#             example with "start" or a second UAC prompt) inherits WT_SESSION
#             but is conhost.exe; without VT on, the no-scroll and taskbar escape
#             codes were printed as text there.
# ============================================================================
Set-StrictMode -Version 2.0

$script:ToolkitGuardWin32Loaded      = $false
$script:ToolkitGuardInputHandle      = [IntPtr]::Zero
$script:ToolkitGuardInputMode        = [uint32]0
$script:ToolkitGuardInputModeSaved   = $false
$script:ToolkitGuardOutputHandle     = [IntPtr]::Zero
$script:ToolkitGuardOutputMode       = [uint32]0
$script:ToolkitGuardOutputModeSaved  = $false
$script:ToolkitGuardSleepActive      = $false
$script:ToolkitGuardIsWindowsTerminal = (-not [string]::IsNullOrEmpty($env:WT_SESSION))
$script:ToolkitGuardVtOk             = $true

function Initialize-ToolkitGuardInterop {
    if ($script:ToolkitGuardWin32Loaded) { return }
    if ($null -ne ('ToolkitConsoleGuard' -as [type])) {
        $script:ToolkitGuardWin32Loaded = $true
        return
    }
    $csCode = @'
using System;
using System.Runtime.InteropServices;

public static class ToolkitConsoleGuard {
    public const int STD_INPUT_HANDLE = -10;
    public const int STD_OUTPUT_HANDLE = -11;
    public const uint ENABLE_VIRTUAL_TERMINAL_PROCESSING = 0x0004;
    public const uint ENABLE_QUICK_EDIT_MODE = 0x0040;
    public const uint ENABLE_EXTENDED_FLAGS = 0x0080;
    public const uint ES_CONTINUOUS = 0x80000000;
    public const uint ES_SYSTEM_REQUIRED = 0x00000001;

    [DllImport("kernel32.dll", SetLastError = true)]
    public static extern uint SetThreadExecutionState(uint esFlags);

    [DllImport("kernel32.dll", SetLastError = true)]
    public static extern IntPtr GetStdHandle(int nStdHandle);

    [DllImport("kernel32.dll", SetLastError = true)]
    public static extern bool GetConsoleMode(IntPtr hConsoleHandle, out uint lpMode);

    [DllImport("kernel32.dll", SetLastError = true)]
    public static extern bool SetConsoleMode(IntPtr hConsoleHandle, uint dwMode);
}
'@
    try {
        Add-Type -TypeDefinition $csCode -Language CSharp -ErrorAction Stop
        $script:ToolkitGuardWin32Loaded = $true
    } catch {
        $script:ToolkitGuardWin32Loaded = $false
    }
}

function Set-ToolkitTaskbarProgress {
    param(
        [Parameter(Mandatory = $true)]
        [ValidateRange(0, 4)]
        [int]$State,
        [Parameter(Mandatory = $false)]
        [int]$Percent = 0
    )
    if (-not $script:ToolkitGuardIsWindowsTerminal -or -not $script:ToolkitGuardVtOk) { return }
    $p = [Math]::Max(0, [Math]::Min(100, $Percent))
    try {
        [Console]::Write(('{0}]9;4;{1};{2}{3}' -f [char]27, $State, $p, [char]7))
    } catch {}
}

function Enter-ToolkitSessionGuards {
    param(
        [Parameter(Mandatory = $false)]
        [bool]$AllowScroll = $false,
        [Parameter(Mandatory = $false)]
        [bool]$NonInteractive = $false
    )
    Initialize-ToolkitGuardInterop
    $invalidHandle = New-Object System.IntPtr(-1)
    $quickEditOff = $false
    $vtReady = $false
    $vtKnown = $false

    if ($script:ToolkitGuardWin32Loaded) {
        # 1. Idle sleep guard
        try {
            $flags = [uint32]([ToolkitConsoleGuard]::ES_CONTINUOUS -bor [ToolkitConsoleGuard]::ES_SYSTEM_REQUIRED)
            $script:ToolkitGuardSleepActive = ([ToolkitConsoleGuard]::SetThreadExecutionState($flags) -ne 0)
        } catch {
            $script:ToolkitGuardSleepActive = $false
        }

        # 2. QuickEdit off (original input mode saved for exact restore)
        try {
            $hIn = [ToolkitConsoleGuard]::GetStdHandle([ToolkitConsoleGuard]::STD_INPUT_HANDLE)
            $mode = [uint32]0
            if ($hIn -ne [IntPtr]::Zero -and $hIn -ne $invalidHandle -and [ToolkitConsoleGuard]::GetConsoleMode($hIn, [ref]$mode)) {
                $script:ToolkitGuardInputHandle = $hIn
                $script:ToolkitGuardInputMode = $mode
                $clearMask = [uint32]([uint32]::MaxValue -bxor [ToolkitConsoleGuard]::ENABLE_QUICK_EDIT_MODE)
                $newMode = [uint32](([uint32]$mode -band $clearMask) -bor [ToolkitConsoleGuard]::ENABLE_EXTENDED_FLAGS)
                if ([ToolkitConsoleGuard]::SetConsoleMode($hIn, $newMode)) {
                    $script:ToolkitGuardInputModeSaved = $true
                    $quickEditOff = $true
                }
            }
        } catch {}

        # 3. VT processing so the alternate buffer and taskbar escape codes work. Checked
        #    on the console itself, also when WT_SESSION is set (see 1.0.1 above).
        try {
            $hOut = [ToolkitConsoleGuard]::GetStdHandle([ToolkitConsoleGuard]::STD_OUTPUT_HANDLE)
            $outMode = [uint32]0
            $vtBit = [ToolkitConsoleGuard]::ENABLE_VIRTUAL_TERMINAL_PROCESSING
            if ($hOut -ne [IntPtr]::Zero -and $hOut -ne $invalidHandle -and [ToolkitConsoleGuard]::GetConsoleMode($hOut, [ref]$outMode)) {
                $vtKnown = $true
                if (([uint32]$outMode -band $vtBit) -ne 0) {
                    $vtReady = $true
                } elseif ([ToolkitConsoleGuard]::SetConsoleMode($hOut, [uint32]([uint32]$outMode -bor $vtBit))) {
                    $script:ToolkitGuardOutputHandle = $hOut
                    $script:ToolkitGuardOutputMode = $outMode
                    $script:ToolkitGuardOutputModeSaved = $true
                    $vtReady = $true
                }
            }
        } catch {}
    }
    # Output redirected or the console API unavailable: fall back to what WT_SESSION says
    if (-not $vtKnown) { $vtReady = $script:ToolkitGuardIsWindowsTerminal }
    $script:ToolkitGuardVtOk = $vtReady

    # 4. No-scroll alternate buffer (interactive, VT-capable, not redirected, no /AllowScroll)
    $noScroll = $false
    $interactiveOut = $false
    try {
        $interactiveOut = (-not $NonInteractive) -and [Environment]::UserInteractive -and (-not [Console]::IsOutputRedirected)
    } catch {
        $interactiveOut = $false
    }
    if ((-not $AllowScroll) -and $interactiveOut -and $vtReady) {
        $noScroll = Enter-ToolkitAltBuffer
    }

    return [PSCustomObject]@{
        Host         = $(if ($script:ToolkitGuardIsWindowsTerminal) { 'Windows Terminal' } else { 'Console Host' })
        QuickEditOff = $quickEditOff
        SleepGuard   = $script:ToolkitGuardSleepActive
        NoScroll     = $noScroll
        VtReady      = $vtReady
    }
}

function Exit-ToolkitSessionGuards {
    param(
        [Parameter(Mandatory = $false)]
        [switch]$NoReplay
    )
    Set-ToolkitTaskbarProgress -State 0 -Percent 0

    # Restore QuickEdit before the replay so the operator can select text at once
    if ($script:ToolkitGuardWin32Loaded -and $script:ToolkitGuardInputModeSaved) {
        try {
            $restoreMode = [uint32]([uint32]$script:ToolkitGuardInputMode -bor [ToolkitConsoleGuard]::ENABLE_EXTENDED_FLAGS)
            [void][ToolkitConsoleGuard]::SetConsoleMode($script:ToolkitGuardInputHandle, $restoreMode)
        } catch {}
        $script:ToolkitGuardInputModeSaved = $false
    }

    # Leave the alternate buffer (needs VT still on) and replay the session output
    if ($NoReplay) {
        Exit-ToolkitAltBuffer -NoReplay
    } else {
        Exit-ToolkitAltBuffer
    }

    if ($script:ToolkitGuardWin32Loaded -and $script:ToolkitGuardOutputModeSaved) {
        try { [void][ToolkitConsoleGuard]::SetConsoleMode($script:ToolkitGuardOutputHandle, $script:ToolkitGuardOutputMode) } catch {}
        $script:ToolkitGuardOutputModeSaved = $false
    }

    if ($script:ToolkitGuardWin32Loaded -and $script:ToolkitGuardSleepActive) {
        try { [void][ToolkitConsoleGuard]::SetThreadExecutionState([ToolkitConsoleGuard]::ES_CONTINUOUS) } catch {}
        $script:ToolkitGuardSleepActive = $false
    }
}
# <<< COMPONENT components/shared/Toolkit-SessionGuards.ps1

# >>> COMPONENT components/shared/Toolkit-Activity.ps1
# ============================================================================
# Component : Toolkit-Activity
# Version   : 1.1.0
# Requires  : Windows PowerShell 5.1 or PowerShell 7.x, Set-StrictMode 2.0 safe
# Depends on: optional console/Toolkit-SessionGuards.ps1 (Set-ToolkitTaskbarProgress,
#             used for the Windows Terminal tab/taskbar indicator when loaded);
#             optional logging/Toolkit-Log.ps1 (1.1.0: every step is also written to
#             the run log through Write-ToolkitTrace, never on screen)
# Purpose   : Show that a tool is running and how far it has got WITHOUT
#             Write-Progress. Write-Progress draws a block at the top of the
#             window that does not survive the no-scroll alternate buffer,
#             leaves artifacts on conhost, is lost from logs, and does not move
#             while a native program (dism.exe, sfc.exe, chkdsk.exe) is busy.
#
#             Four indicators, all optional and all safe to call when the
#             console is redirected or non-interactive:
#               1. Step lines   "[06:14:02] Step 3 of 7: DISM ScanHealth"
#                               (Write-Host, so they are logged and replayed)
#               2. Live status  one line redrawn in place with a spinner,
#                               the step, the label, percent if known and the
#                               elapsed time. Never logged (it is transient).
#               3. Heartbeat    the window title changes every second
#                               "[/ RUNNING 03:12 3/7 42%] Tool - Label"
#                               from a background runspace, so the operator can
#                               see the script is alive even while the main
#                               thread is blocked in a long cmdlet or exe.
#               4. Taskbar      Windows Terminal tab/taskbar progress (OSC 9;4):
#                               percent when known, indeterminate otherwise,
#                               warning state (yellow) while waiting for input.
#
#   Start-ToolkitActivity            -Name <tool> [-TotalSteps <n>] [-NoHeartbeat]
#   Set-ToolkitActivityStep          -Step <n> -Label <text> [-Percent <0-100>]
#   Write-ToolkitActivityStatus      [-Text <text>] [-Percent <0-100>]
#   Clear-ToolkitActivityStatus
#   Set-ToolkitActivityWaiting       [-Waiting <bool>] [-Reason <text>]
#   Invoke-ToolkitProcessWithActivity -FilePath <exe> [-ArgumentList <string|string[]>]
#                                     [-Label <text>] [-LogPath <file>] [-Quiet]
#   Stop-ToolkitActivity             [-Result Completed|Failed|Cancelled]
#   Format-ToolkitDuration           -Duration <TimeSpan>
#
# Invoke-ToolkitProcessWithActivity runs a console program with its output
# redirected to a temporary file and follows that file: lines the program
# overwrites with carriage returns (progress bars such as
# "[=====   42.0%   ]" or "Verification 42% complete.") update the live status
# line and the percent instead of flooding the screen; every other line is
# printed once with Write-Host. sfc.exe writes UTF-16 when redirected and dism
# writes the OEM code page; both are detected. The program is never killed:
# if the script is stopped with Ctrl+C the program keeps running and a warning
# says so.
#
# 1.0.2: arguments are quoted with the Windows (CommandLineToArgvW) rules, so a
# value ending in a backslash ("C:\Mount Dir\") no longer swallows its closing
# quote; an exit code that cannot be read is reported as -1, never as 0.
#
# Call Stop-ToolkitActivity in the outermost finally block, BEFORE
# Exit-ToolkitSessionGuards, so the title and taskbar are restored first.
# ============================================================================
Set-StrictMode -Version 2.0

$script:ToolkitActivityState = [hashtable]::Synchronized(@{
    Name       = ''
    Label      = ''
    Step       = 0
    Total      = 0
    Percent    = -1
    Waiting    = $false
    Running    = $false
    StartedUtc = [DateTime]::UtcNow
    StepUtc    = [DateTime]::UtcNow
})
$script:ToolkitActivityLineVisible = $false
$script:ToolkitActivityLineWidth   = 0
$script:ToolkitActivitySpin        = 0
$script:ToolkitActivityOrigTitle   = $null
$script:ToolkitActivityHeartbeat   = $null
$script:ToolkitActivityTaskbarOk   = $false
$script:ToolkitActivityLastTaskbar = ''

function Format-ToolkitDuration {
    param(
        [Parameter(Mandatory = $true)]
        [TimeSpan]$Duration
    )
    $total = [int64][Math]::Floor($Duration.TotalSeconds)
    if ($total -lt 0) { $total = 0 }
    $h = [int64][Math]::Floor($total / 3600)
    $m = [int64][Math]::Floor(($total % 3600) / 60)
    $s = [int64]($total % 60)
    if ($h -gt 0) { return ('{0}h {1:00}m {2:00}s' -f $h, $m, $s) }
    if ($m -gt 0) { return ('{0}m {1:00}s' -f $m, $s) }
    return ('{0}s' -f $s)
}

function Test-ToolkitActivityLiveConsole {
    if ($env:TOOLKIT_NONINTERACTIVE -eq '1') { return $false }
    try {
        if (-not [Environment]::UserInteractive) { return $false }
        if ([Console]::IsOutputRedirected) { return $false }
        return $true
    } catch {
        return $false
    }
}

function Set-ToolkitActivityTaskbar {
    param([int]$State, [int]$Percent = 0)
    if (-not $script:ToolkitActivityTaskbarOk) { return }
    $key = [string]$State + ':' + [string]$Percent
    if ($key -eq $script:ToolkitActivityLastTaskbar) { return }
    $script:ToolkitActivityLastTaskbar = $key
    try { Set-ToolkitTaskbarProgress -State $State -Percent $Percent } catch {}
}

function Update-ToolkitActivityTaskbar {
    $st = $script:ToolkitActivityState
    if (-not $st.Running) { return }
    if ($st.Waiting) {
        $p = [Math]::Max(0, [int]$st.Percent)
        Set-ToolkitActivityTaskbar -State 4 -Percent $p
    } elseif ($st.Percent -ge 0) {
        Set-ToolkitActivityTaskbar -State 1 -Percent ([int]$st.Percent)
    } else {
        Set-ToolkitActivityTaskbar -State 3 -Percent 0
    }
}

function Start-ToolkitActivityHeartbeat {
    if ($null -ne $script:ToolkitActivityHeartbeat) { return }
    $body = {
        param($S)
        $frames = @('|', '/', '-', '\')
        $i = 0
        while ($S.Running) {
            try {
                $el = [DateTime]::UtcNow - $S.StartedUtc
                $sec = [int64][Math]::Floor($el.TotalSeconds)
                if ($sec -ge 3600) {
                    $clock = '{0}:{1:00}:{2:00}' -f [int64][Math]::Floor($sec / 3600), [int64][Math]::Floor(($sec % 3600) / 60), ($sec % 60)
                } else {
                    $clock = '{0:00}:{1:00}' -f [int64][Math]::Floor($sec / 60), ($sec % 60)
                }
                $tag = 'RUNNING'
                if ($S.Waiting) { $tag = 'WAITING FOR INPUT' }
                $extra = ''
                if ($S.Total -gt 0 -and $S.Step -gt 0) { $extra += ' ' + $S.Step + '/' + $S.Total }
                if ($S.Percent -ge 0) { $extra += ' ' + $S.Percent + '%' }
                $t = '[' + $frames[$i % 4] + ' ' + $tag + ' ' + $clock + $extra + '] ' + $S.Name
                if (-not [string]::IsNullOrEmpty($S.Label)) { $t += ' - ' + $S.Label }
                [Console]::Title = $t
            } catch {}
            $i++
            Start-Sleep -Milliseconds 1000
        }
    }
    try {
        $ps = [PowerShell]::Create()
        [void]$ps.AddScript($body.ToString()).AddArgument($script:ToolkitActivityState)
        $handle = $ps.BeginInvoke()
        $script:ToolkitActivityHeartbeat = @{ PS = $ps; Handle = $handle }
    } catch {
        $script:ToolkitActivityHeartbeat = $null
    }
}

function Stop-ToolkitActivityHeartbeat {
    $hb = $script:ToolkitActivityHeartbeat
    if ($null -eq $hb) { return }
    $script:ToolkitActivityHeartbeat = $null
    try {
        [void]$hb.Handle.AsyncWaitHandle.WaitOne(2000)
        if (-not $hb.Handle.IsCompleted) { [void]$hb.PS.Stop() }
    } catch {}
    try { $hb.PS.Dispose() } catch {}
}

function Start-ToolkitActivity {
    [CmdletBinding()]
    param(
        [Parameter(Mandatory = $true)]
        [string]$Name,
        [Parameter(Mandatory = $false)]
        [ValidateRange(0, 1000)]
        [int]$TotalSteps = 0,
        [Parameter(Mandatory = $false)]
        [switch]$NoHeartbeat
    )
    $st = $script:ToolkitActivityState
    $st.Name = $Name
    $st.Label = 'Starting'
    $st.Step = 0
    $st.Total = $TotalSteps
    $st.Percent = -1
    $st.Waiting = $false
    $st.StartedUtc = [DateTime]::UtcNow
    $st.StepUtc = [DateTime]::UtcNow
    $st.Running = $true

    if ($null -eq $script:ToolkitActivityOrigTitle) {
        try { $script:ToolkitActivityOrigTitle = [Console]::Title } catch { $script:ToolkitActivityOrigTitle = $null }
    }
    $script:ToolkitActivityTaskbarOk = ($null -ne (Get-Command -Name Set-ToolkitTaskbarProgress -CommandType Function -ErrorAction SilentlyContinue))
    $script:ToolkitActivityLastTaskbar = ''
    Update-ToolkitActivityTaskbar
    if (-not $NoHeartbeat) { Start-ToolkitActivityHeartbeat }
}

function Clear-ToolkitActivityStatus {
    if (-not $script:ToolkitActivityLineVisible) { return }
    $script:ToolkitActivityLineVisible = $false
    try {
        $w = [Math]::Max(1, $script:ToolkitActivityLineWidth)
        [Console]::Write(([string][char]13 + (' ' * $w) + [string][char]13))
    } catch {}
}

function Set-ToolkitActivityStep {
    [CmdletBinding()]
    param(
        [Parameter(Mandatory = $true)]
        [ValidateRange(0, 1000)]
        [int]$Step,
        [Parameter(Mandatory = $true)]
        [string]$Label,
        [Parameter(Mandatory = $false)]
        [ValidateRange(-1, 100)]
        [int]$Percent = -1
    )
    $st = $script:ToolkitActivityState
    Clear-ToolkitActivityStatus
    $st.Step = $Step
    $st.Label = $Label
    $st.Waiting = $false
    $st.StepUtc = [DateTime]::UtcNow
    if ($Percent -ge 0) {
        $st.Percent = $Percent
    } elseif ($st.Total -gt 0 -and $Step -gt 0) {
        $st.Percent = [int][Math]::Floor(100.0 * ($Step - 1) / $st.Total)
    } else {
        $st.Percent = -1
    }
    $head = '[' + (Get-Date).ToString('HH:mm:ss') + '] '
    if ($st.Total -gt 0 -and $Step -gt 0) {
        $head += 'Step ' + $Step + ' of ' + $st.Total + ': '
    }
    Write-Host ''
    Write-Host ($head + $Label) -ForegroundColor Cyan
    if (Test-Path -LiteralPath 'Function:\Write-ToolkitTrace') {
        Write-ToolkitTrace 'STEP' ('step ' + $Step + '/' + $st.Total + ': ' + $Label)
    }
    Update-ToolkitActivityTaskbar
}

function Write-ToolkitActivityStatus {
    [CmdletBinding()]
    param(
        [Parameter(Mandatory = $false)]
        [string]$Text = '',
        [Parameter(Mandatory = $false)]
        [double]$Percent = -1
    )
    $st = $script:ToolkitActivityState
    if ($Percent -ge 0) {
        $st.Percent = [int][Math]::Min(100, [Math]::Floor($Percent))
        Update-ToolkitActivityTaskbar
    }
    if (-not (Test-ToolkitActivityLiveConsole)) { return }

    $frames = @('|', '/', '-', '\')
    $script:ToolkitActivitySpin++
    $spin = $frames[$script:ToolkitActivitySpin % 4]
    $line = '  [' + $spin + '] '
    if ($st.Total -gt 0 -and $st.Step -gt 0) { $line += $st.Step.ToString() + '/' + $st.Total + ' ' }
    $label = $Text
    if ([string]::IsNullOrEmpty($label)) { $label = [string]$st.Label }
    $line += $label
    if ($Percent -ge 0) {
        $line += '  ' + $Percent.ToString('0.0', [System.Globalization.CultureInfo]::InvariantCulture) + '%'
    } elseif ($st.Percent -ge 0 -and [string]::IsNullOrEmpty($Text)) {
        $line += '  ' + $st.Percent + '%'
    }
    $line += '  ' + (Format-ToolkitDuration -Duration ([DateTime]::UtcNow - $st.StepUtc))
    if ($st.Waiting) { $line += '  (waiting for input)' }

    $width = 79
    try {
        $ww = [int][Console]::WindowWidth
        if ($ww -gt 20) { $width = $ww - 1 }
    } catch {}
    if ($line.Length -gt $width) { $line = $line.Substring(0, $width) }
    $pad = [Math]::Max($line.Length, $script:ToolkitActivityLineWidth)
    try {
        [Console]::Write(([string][char]13 + $line.PadRight($pad)))
        $script:ToolkitActivityLineVisible = $true
        $script:ToolkitActivityLineWidth = $pad
    } catch {}
}

function Set-ToolkitActivityWaiting {
    [CmdletBinding()]
    param(
        [Parameter(Mandatory = $false)]
        [bool]$Waiting = $true,
        [Parameter(Mandatory = $false)]
        [string]$Reason = ''
    )
    $st = $script:ToolkitActivityState
    Clear-ToolkitActivityStatus
    $st.Waiting = $Waiting
    Update-ToolkitActivityTaskbar
}

function Stop-ToolkitActivity {
    [CmdletBinding()]
    param(
        [Parameter(Mandatory = $false)]
        [ValidateSet('Completed', 'Failed', 'Cancelled', 'Silent')]
        [string]$Result = 'Completed'
    )
    $st = $script:ToolkitActivityState
    Clear-ToolkitActivityStatus
    $wasRunning = [bool]$st.Running
    $st.Running = $false
    Stop-ToolkitActivityHeartbeat
    if ($wasRunning) {
        Set-ToolkitActivityTaskbar -State 0 -Percent 0
        if ($Result -ne 'Silent') {
            $took = Format-ToolkitDuration -Duration ([DateTime]::UtcNow - $st.StartedUtc)
            $color = 'Gray'
            if ($Result -eq 'Failed') { $color = 'Red' } elseif ($Result -eq 'Cancelled') { $color = 'Yellow' }
            Write-Host ('[' + (Get-Date).ToString('HH:mm:ss') + '] ' + $st.Name + ' ' + $Result.ToLowerInvariant() + ' after ' + $took + '.') -ForegroundColor $color
        }
    }
    if ($null -ne $script:ToolkitActivityOrigTitle) {
        try { [Console]::Title = $script:ToolkitActivityOrigTitle } catch {}
        $script:ToolkitActivityOrigTitle = $null
    }
}

function ConvertTo-ToolkitArgumentString {
    param([object]$ArgumentList)
    if ($null -eq $ArgumentList) { return '' }
    if ($ArgumentList -is [string]) { return $ArgumentList }
    $parts = New-Object System.Collections.Generic.List[string]
    foreach ($a in @($ArgumentList)) {
        $s = [string]$a
        if ($s.Length -eq 0) { $parts.Add('""'); continue }
        if ($s.IndexOfAny([char[]]@(' ', "`t", '"')) -ge 0) {
            # CommandLineToArgvW / C runtime rules: backslashes are literal unless they
            # come before a quote. Before an embedded quote they are doubled and the
            # quote is escaped; before the closing quote they are doubled.
            $sb = New-Object System.Text.StringBuilder
            [void]$sb.Append([char]34)
            $bs = 0
            foreach ($ch in $s.ToCharArray()) {
                if ($ch -eq [char]92) { $bs++; continue }
                if ($ch -eq [char]34) {
                    [void]$sb.Append([char]92, (2 * $bs) + 1)
                    [void]$sb.Append([char]34)
                    $bs = 0
                    continue
                }
                if ($bs -gt 0) { [void]$sb.Append([char]92, $bs); $bs = 0 }
                [void]$sb.Append($ch)
            }
            if ($bs -gt 0) { [void]$sb.Append([char]92, 2 * $bs) }
            [void]$sb.Append([char]34)
            $s = $sb.ToString()
        }
        $parts.Add($s)
    }
    return ($parts.ToArray() -join ' ')
}

function Get-ToolkitOemEncoding {
    try {
        $cp = [System.Globalization.CultureInfo]::CurrentCulture.TextInfo.OEMCodePage
        return [System.Text.Encoding]::GetEncoding($cp)
    } catch {
        return [System.Text.Encoding]::Default
    }
}

function Invoke-ToolkitProcessWithActivity {
    [CmdletBinding()]
    param(
        [Parameter(Mandatory = $true)]
        [string]$FilePath,
        [Parameter(Mandatory = $false)]
        [object]$ArgumentList = $null,
        [Parameter(Mandatory = $false)]
        [string]$Label = '',
        [Parameter(Mandatory = $false)]
        [string]$LogPath = '',
        [Parameter(Mandatory = $false)]
        [ValidateRange(10, 3600)]
        [int]$HeartbeatLineSeconds = 60,
        [Parameter(Mandatory = $false)]
        [switch]$Quiet
    )
    $st = $script:ToolkitActivityState
    if ([string]::IsNullOrEmpty($Label)) { $Label = [System.IO.Path]::GetFileName($FilePath) }
    $prevLabel = $st.Label
    $prevPercent = $st.Percent
    $st.Label = $Label
    $st.Percent = -1
    Update-ToolkitActivityTaskbar

    $tmpBase = Join-Path ([System.IO.Path]::GetTempPath()) ('tk_proc_' + [Guid]::NewGuid().ToString('N'))
    $outFile = $tmpBase + '.out'
    $errFile = $tmpBase + '.err'
    $argString = ConvertTo-ToolkitArgumentString -ArgumentList $ArgumentList
    $lines = New-Object System.Collections.Generic.List[string]
    $lastPercent = -1.0
    $started = [DateTime]::UtcNow
    $exitCode = -1
    $proc = $null
    $fs = $null
    $live = Test-ToolkitActivityLiveConsole
    $percentRe = New-Object System.Text.RegularExpressions.Regex('(\d{1,3}(?:[.,]\d+)?)\s*%')
    $progressOnlyRe = New-Object System.Text.RegularExpressions.Regex('^\s*(\[[=\-\s]*\d{1,3}(?:[.,]\d+)?\s*%[=\-\s]*\]|\d{1,3}(?:[.,]\d+)?\s*%)\s*$')

    try {
        [System.IO.File]::WriteAllText($outFile, '')
        [System.IO.File]::WriteAllText($errFile, '')
        $spArgs = @{
            FilePath               = $FilePath
            NoNewWindow            = $true
            PassThru               = $true
            RedirectStandardOutput = $outFile
            RedirectStandardError  = $errFile
            ErrorAction            = 'Stop'
        }
        if (-not [string]::IsNullOrEmpty($argString)) { $spArgs['ArgumentList'] = $argString }
        $proc = Start-Process @spArgs
        $null = $proc.Handle

        $fs = [System.IO.File]::Open($outFile, [System.IO.FileMode]::Open, [System.IO.FileAccess]::Read, [System.IO.FileShare]'ReadWrite, Delete')
        $buf = New-Object byte[] 65536
        $decoder = $null
        $pending = ''
        $lastDraw = [DateTime]::MinValue
        $lastBeat = [DateTime]::UtcNow
        $done = $false
        $lastTemplate = ''

        while (-not $done) {
            $exited = $proc.HasExited
            $n = 0
            do {
                $n = $fs.Read($buf, 0, $buf.Length)
                if ($n -gt 0) {
                    if ($null -eq $decoder) {
                        $zeros = 0
                        $odd = 0
                        for ($i = 1; $i -lt $n; $i += 2) { $odd++; if ($buf[$i] -eq 0) { $zeros++ } }
                        if ($odd -gt 0 -and ($zeros / $odd) -gt 0.3) {
                            $decoder = [System.Text.Encoding]::Unicode.GetDecoder()
                        } else {
                            $decoder = (Get-ToolkitOemEncoding).GetDecoder()
                        }
                    }
                    $chars = New-Object char[] ($n + 4)
                    $c = $decoder.GetChars($buf, 0, $n, $chars, 0)
                    $pending += (New-Object string($chars, 0, $c))
                }
            } while ($n -gt 0)

            if ($pending.Length -gt 0 -and $pending[0] -eq [char]0xFEFF) { $pending = $pending.Substring(1) }

            # Complete lines end with LF. Inside a line, segments before a CR were
            # overwritten on screen by the program: they are progress, not output.
            $nl = $pending.LastIndexOf([char]10)
            if ($nl -ge 0) {
                $complete = $pending.Substring(0, $nl)
                $pending = $pending.Substring($nl + 1)
                foreach ($raw in $complete.Split([char]10)) {
                    $segs = @($raw.Split([char]13) | Where-Object { $_.Trim().Length -gt 0 })
                    if ($segs.Count -eq 0) { continue }
                    for ($j = 0; $j -lt $segs.Count; $j++) {
                        $m = $percentRe.Matches($segs[$j])
                        if ($m.Count -gt 0) {
                            $v = 0.0
                            if ([double]::TryParse($m[$m.Count - 1].Groups[1].Value.Replace(',', '.'), [System.Globalization.NumberStyles]::Float, [System.Globalization.CultureInfo]::InvariantCulture, [ref]$v) -and $v -le 100) {
                                if ($j -lt $segs.Count - 1 -or $progressOnlyRe.IsMatch($segs[$j])) { $lastPercent = $v }
                            }
                        }
                    }
                    $content = $segs[$segs.Count - 1]
                    if ($progressOnlyRe.IsMatch($content)) { continue }
                    # A short line with one percent value that repeats the previous
                    # line's wording ("Verification 5% complete." then 6%, 7% ...)
                    # is progress written line by line; show it once, then only
                    # update the percent.
                    $pm = $percentRe.Matches($content)
                    if ($pm.Count -eq 1 -and $content.Trim().Length -le 100) {
                        $template = $percentRe.Replace($content.Trim(), '#')
                        $v = 0.0
                        if ([double]::TryParse($pm[0].Groups[1].Value.Replace(',', '.'), [System.Globalization.NumberStyles]::Float, [System.Globalization.CultureInfo]::InvariantCulture, [ref]$v) -and $v -le 100) {
                            if ($template -eq $lastTemplate -or $segs.Count -gt 1) {
                                $lastPercent = $v
                                $lastTemplate = $template
                                continue
                            }
                            $lastTemplate = $template
                        }
                    } else {
                        $lastTemplate = ''
                    }
                    $text = $content.TrimEnd()
                    $lines.Add($text)
                    if (-not $Quiet) {
                        Clear-ToolkitActivityStatus
                        Write-Host ('  ' + $text) -ForegroundColor Gray
                    }
                }
            }
            if ($pending.Length -gt 0) {
                $segs = @($pending.Split([char]13) | Where-Object { $_.Trim().Length -gt 0 })
                if ($segs.Count -gt 0) {
                    $m = $percentRe.Matches($segs[$segs.Count - 1])
                    if ($m.Count -gt 0) {
                        $v = 0.0
                        if ([double]::TryParse($m[$m.Count - 1].Groups[1].Value.Replace(',', '.'), [System.Globalization.NumberStyles]::Float, [System.Globalization.CultureInfo]::InvariantCulture, [ref]$v) -and $v -le 100) {
                            $lastPercent = $v
                        }
                    }
                }
                # Keep only the newest CR segment so the buffer stays small.
                $cr = $pending.LastIndexOf([char]13)
                if ($cr -gt 0 -and $cr -lt $pending.Length - 1) { $pending = $pending.Substring($cr) }
            }

            $now = [DateTime]::UtcNow
            if ($lastPercent -ge 0) { $st.Percent = [int][Math]::Floor($lastPercent) }
            Update-ToolkitActivityTaskbar
            if ($live) {
                if (($now - $lastDraw).TotalMilliseconds -ge 250) {
                    Write-ToolkitActivityStatus -Text $Label -Percent $lastPercent
                    $lastDraw = $now
                }
            } elseif (($now - $lastBeat).TotalSeconds -ge $HeartbeatLineSeconds) {
                $msg = '  ... ' + $Label + ' still running (' + (Format-ToolkitDuration -Duration ($now - $started))
                if ($lastPercent -ge 0) { $msg += ', ' + $lastPercent.ToString('0.0', [System.Globalization.CultureInfo]::InvariantCulture) + '%' }
                Write-Host ($msg + ')') -ForegroundColor DarkGray
                $lastBeat = $now
            }

            if ($exited) {
                $done = $true
            } else {
                Start-Sleep -Milliseconds 200
            }
        }

        if ($pending.Trim().Length -gt 0) {
            $segs = @($pending.Split([char]13) | Where-Object { $_.Trim().Length -gt 0 })
            if ($segs.Count -gt 0 -and -not $progressOnlyRe.IsMatch($segs[$segs.Count - 1])) {
                $text = $segs[$segs.Count - 1].TrimEnd()
                $lines.Add($text)
                if (-not $Quiet) { Clear-ToolkitActivityStatus; Write-Host ('  ' + $text) -ForegroundColor Gray }
            }
        }

        $proc.WaitForExit()
        # Never turn an unreadable exit code into 0 (success): keep -1 instead
        $ec = $proc.ExitCode
        if ($null -ne $ec) { $exitCode = [int]$ec }
    } finally {
        Clear-ToolkitActivityStatus
        if ($null -ne $fs) { try { $fs.Dispose() } catch {} }
        # Ctrl+C reaches the program too; give it a moment to exit, so its redirected
        # output files are no longer open and can be deleted below.
        if ($null -ne $proc -and -not $proc.HasExited) {
            try { [void]$proc.WaitForExit(3000) } catch {}
        }
        if ($null -ne $proc -and -not $proc.HasExited) {
            Write-Host ('[WARN] ' + $Label + ' is still running in the background (process id ' + $proc.Id + '). Let it finish before running repairs again.') -ForegroundColor Yellow
        }
        $errText = ''
        try {
            if (Test-Path -LiteralPath $errFile) {
                $errText = [System.IO.File]::ReadAllText($errFile, (Get-ToolkitOemEncoding))
            }
        } catch {}
        if (-not [string]::IsNullOrEmpty($LogPath)) {
            try {
                $logLines = New-Object System.Collections.Generic.List[string]
                $logLines.Add('Command : ' + $FilePath + ' ' + $argString)
                $logLines.Add('Started : ' + $started.ToLocalTime().ToString('yyyy-MM-dd HH:mm:ss'))
                foreach ($l in $lines) { $logLines.Add($l) }
                if ($errText.Trim().Length -gt 0) { $logLines.Add('--- stderr ---'); $logLines.Add($errText.TrimEnd()) }
                $logLines.Add('ExitCode: ' + $exitCode)
                [System.IO.File]::AppendAllLines($LogPath, [string[]]$logLines.ToArray(), (New-Object System.Text.UTF8Encoding($false)))
            } catch {}
        }
        foreach ($f in @($outFile, $errFile)) {
            try { Remove-Item -LiteralPath $f -Force -ErrorAction SilentlyContinue } catch {}
        }
        $st.Label = $prevLabel
        if ($lastPercent -lt 0) { $st.Percent = $prevPercent }
    }

    $errLines = @()
    if ($errText.Trim().Length -gt 0) {
        $errLines = @($errText -split "`r?`n" | Where-Object { $_.Trim().Length -gt 0 })
        if (-not $Quiet) {
            foreach ($e in $errLines) { Write-Host ('  ' + $e) -ForegroundColor Yellow }
        }
    }
    $duration = [DateTime]::UtcNow - $started
    return [PSCustomObject]@{
        ExitCode    = $exitCode
        Output      = [string[]]$lines.ToArray()
        ErrorOutput = [string[]]$errLines
        LastPercent = $lastPercent
        Duration    = $duration
        DurationText = (Format-ToolkitDuration -Duration $duration)
    }
}
# <<< COMPONENT components/shared/Toolkit-Activity.ps1

# >>> COMPONENT components/shared/Toolkit-MemoryCheck.ps1
# ============================================================================
# Component : Toolkit-MemoryCheck
# Version   : 1.0.1
# Requires  : Windows PowerShell 5.1 or PowerShell 7.x, Set-StrictMode 2.0 safe
# Depends on: nothing (read-only)
# Purpose   : Free-RAM check before a tool starts heavy work. It WARNS and
#             returns an object; it never blocks or exits. The caller decides
#             what to do with the result.
#               Get-ToolkitMemoryStatus - available / total physical memory and
#                                         available commit, in MB
#               Test-ToolkitFreeMemory  - compare with a minimum (and optional
#                                         recommended) value and print one line
#
# Data source: Win32_OperatingSystem (FreePhysicalMemory = physical memory
# "currently unused and available", TotalVisibleMemorySize, and
# FreeVirtualMemory = virtual memory currently unused and available). WMI
# reports all three in kilobytes. Fallbacks: Get-WmiObject (Windows PowerShell 5.1) and
# Microsoft.VisualBasic.Devices.ComputerInfo.
#
# Thresholds are per tool. The values in README.md are toolkit guidance from
# testing, not Microsoft-published requirements (Windows 11 itself requires
# 4 GB of installed RAM).
# ============================================================================
Set-StrictMode -Version 2.0

function Get-ToolkitMemoryStatus {
    [CmdletBinding()]
    param()
    $result = [ordered]@{
        FreeMB        = -1
        TotalMB       = -1
        FreePercent   = -1
        CommitFreeMB  = -1
        Source        = ''
        Error         = ''
    }

    $os = $null
    try {
        $os = Get-CimInstance -ClassName Win32_OperatingSystem -OperationTimeoutSec 20 -ErrorAction Stop
        $result.Source = 'Win32_OperatingSystem (CIM)'
    } catch {
        $result.Error = $_.Exception.Message
        if (Get-Command -Name Get-WmiObject -ErrorAction SilentlyContinue) {
            try {
                $os = Get-WmiObject -Class Win32_OperatingSystem -ErrorAction Stop
                $result.Source = 'Win32_OperatingSystem (WMI)'
                $result.Error = ''
            } catch {
                $result.Error = $_.Exception.Message
            }
        }
    }

    if ($null -ne $os) {
        try {
            $result.FreeMB  = [int64][Math]::Floor([double]$os.FreePhysicalMemory / 1024)
            $result.TotalMB = [int64][Math]::Floor([double]$os.TotalVisibleMemorySize / 1024)
            $p = $os.PSObject.Properties['FreeVirtualMemory']
            if ($null -ne $p -and $null -ne $p.Value) {
                $result.CommitFreeMB = [int64][Math]::Floor([double]$p.Value / 1024)
            }
        } catch {
            $result.Error = $_.Exception.Message
            $result.FreeMB = -1
        }
    }

    if ($result.FreeMB -lt 0 -or $result.TotalMB -le 0) {
        try {
            Add-Type -AssemblyName Microsoft.VisualBasic -ErrorAction Stop
            $ci = New-Object Microsoft.VisualBasic.Devices.ComputerInfo
            $result.FreeMB  = [int64][Math]::Floor([double]$ci.AvailablePhysicalMemory / 1MB)
            $result.TotalMB = [int64][Math]::Floor([double]$ci.TotalPhysicalMemory / 1MB)
            $result.Source  = 'Microsoft.VisualBasic.Devices.ComputerInfo'
            $result.Error   = ''
        } catch {
            if ([string]::IsNullOrEmpty($result.Error)) { $result.Error = $_.Exception.Message }
        }
    }

    if ($result.FreeMB -ge 0 -and $result.TotalMB -gt 0) {
        $result.FreePercent = [int][Math]::Round(100.0 * $result.FreeMB / $result.TotalMB)
    }
    return [PSCustomObject]$result
}

function Test-ToolkitFreeMemory {
    [CmdletBinding()]
    param(
        [Parameter(Mandatory = $true)]
        [ValidateRange(64, 1048576)]
        [int]$MinimumMB,

        [Parameter(Mandatory = $false)]
        [ValidateRange(0, 1048576)]
        [int]$RecommendedMB = 0,

        [Parameter(Mandatory = $false)]
        [string]$Purpose = 'this tool',

        [Parameter(Mandatory = $false)]
        [switch]$Quiet
    )
    $st = Get-ToolkitMemoryStatus
    $rec = [Math]::Max($RecommendedMB, $MinimumMB)

    $level = 'OK'
    $met = $true
    $msg = ''
    if ($st.FreeMB -lt 0) {
        $level = 'Unknown'
        $why = ([string]$st.Error -split "`r?`n")[0]
        $msg = 'Free memory could not be read (' + $why + '); continuing without the memory check.'
    } elseif ($st.TotalMB -lt $MinimumMB) {
        $level = 'BelowMinimum'
        $met = $false
        $msg = 'This PC has ' + $st.TotalMB + ' MB of RAM in total, less than the ' + $MinimumMB + ' MB that ' + $Purpose + ' needs. It may run very slowly or fail.'
    } elseif ($st.FreeMB -lt $MinimumMB) {
        $level = 'BelowMinimum'
        $met = $false
        $msg = 'Only ' + $st.FreeMB + ' MB of ' + $st.TotalMB + ' MB RAM is free; ' + $Purpose + ' needs at least ' + $MinimumMB + ' MB. Close other programs (browsers, games, virtual machines) or restart, then run it again.'
    } elseif ($st.FreeMB -lt $rec) {
        $level = 'Low'
        $msg = [string]$st.FreeMB + ' MB of ' + $st.TotalMB + ' MB RAM is free, below the ' + $rec + ' MB recommended for ' + $Purpose + '. It will run but may be slow.'
    } else {
        $msg = [string]$st.FreeMB + ' MB of ' + $st.TotalMB + ' MB RAM is free (minimum ' + $MinimumMB + ' MB).'
    }

    if (-not $Quiet) {
        switch ($level) {
            'OK'           { Write-Host ('[PASS] Memory: ' + $msg) -ForegroundColor Green }
            'Low'          { Write-Host ('[WARN] Memory: ' + $msg) -ForegroundColor Yellow }
            'BelowMinimum' { Write-Host ('[WARN] Memory: ' + $msg) -ForegroundColor Yellow }
            default        { Write-Host ('[INFO] Memory: ' + $msg) -ForegroundColor Gray }
        }
    }

    return [PSCustomObject]@{
        FreeMB        = $st.FreeMB
        TotalMB       = $st.TotalMB
        CommitFreeMB  = $st.CommitFreeMB
        MinimumMB     = $MinimumMB
        RecommendedMB = $rec
        Met           = $met
        Level         = $level
        Message       = $msg
        Source        = $st.Source
    }
}
# <<< COMPONENT components/shared/Toolkit-MemoryCheck.ps1

# >>> COMPONENT components/shared/Toolkit-Log.ps1
# ============================================================================
# Component : Toolkit-Log
# Version   : 1.1.1
# Requires  : Windows PowerShell 5.1 or PowerShell 7.x, Set-StrictMode 2.0 safe
# Depends on: nothing
# Purpose   : Very verbose run log kept in a folder next to the script, never shown
#             in the terminal. Opt-out with $env:TOOLKIT_NO_LOG = '1' (/NoLog).
#             Folder: <PreferredDir>\logs (the script's own folder) and nowhere else;
#             when it cannot be written, logging is off and one warning line says so.
#             Per run: <Prefix>_Debug_<computer>_<time>.log (every trace line) and
#             <Prefix>_Transcript_<computer>_<time>.log (what the terminal showed).
#             The newest 20 runs per prefix are kept, older ones are deleted.
#               Initialize-ToolkitLog   - create the log, write the environment
#                                         snapshot, start the transcript, return the path
#               Write-ToolkitLog        - console line (Write-Host, colored) + log line
#               Write-ToolkitDebugOnly  - log line only (kept for older callers)
#               Write-ToolkitTrace      - log line only, with a category and the time
#                                         since the run started: Write-ToolkitTrace 'REG' '...'
#               Write-ToolkitError      - log an error record in full (type, message,
#                                         inner exceptions, script stack); log only
#               Get-ToolkitLogPath      - the current debug log path ('' when logging is off)
#               Stop-ToolkitLog         - footer with exit code and duration + Stop-Transcript
#             Call Stop-ToolkitLog BEFORE Exit-ToolkitAltBuffer so the replayed
#             output is not written to the transcript a second time.
# Source    : Write-ToolkitLog.ps1 from the Audit Mode / Sysprep repo, v3.1.0.
#             1.0.1: Start-Transcript uses -LiteralPath (a folder name with [ or ] is
#             read as a wildcard with -Path).
#             1.1.0: script-folder-only logging, environment snapshot, Write-ToolkitTrace,
#             Write-ToolkitError, rotation. The %PUBLIC% and %TEMP% fallbacks are gone.
# ============================================================================
Set-StrictMode -Version 2.0

$script:ToolkitLogPath        = ''
$script:ToolkitTranscriptPath = ''
$script:ToolkitTranscriptOn   = $false
$script:ToolkitLogStartUtc    = [DateTime]::UtcNow
$script:ToolkitUtf8NoBom      = New-Object System.Text.UTF8Encoding($false)
$script:ToolkitLogKeepRuns    = 20

function Add-ToolkitLogLine {
    param([string]$Level, [string]$Message)
    if ([string]::IsNullOrWhiteSpace($script:ToolkitLogPath)) { return }
    try {
        $ts = (Get-Date).ToString('yyyy-MM-dd HH:mm:ss.fff')
        $line = '[' + $ts + '] '
        if (-not [string]::IsNullOrEmpty($Level)) { $line += '[' + $Level + '] ' }
        [System.IO.File]::AppendAllText($script:ToolkitLogPath, ($line + $Message + [Environment]::NewLine), $script:ToolkitUtf8NoBom)
    } catch {}
}

function Remove-ToolkitOldLogs {
    # Runs before the new log exists: keep one fewer so the total after this run is the limit.
    param([string]$Dir, [string]$Prefix)
    try {
        foreach ($kind in @('_Debug_', '_Transcript_')) {
            $files = @(Get-ChildItem -LiteralPath $Dir -Filter ($Prefix + $kind + '*.log') -File -ErrorAction Stop | Sort-Object LastWriteTime -Descending)
            if ($files.Count -gt ($script:ToolkitLogKeepRuns - 1)) {
                foreach ($f in @($files | Select-Object -Skip ($script:ToolkitLogKeepRuns - 1))) {
                    try { [System.IO.File]::Delete($f.FullName) } catch {}
                }
            }
        }
    } catch {}
}

function Write-ToolkitEnvironmentSnapshot {
    # Everything a support engineer asks for first, written once at the start of the log.
    # Every read is guarded: a failing read becomes a line, never an error.
    $snap = {
        param([string]$Name, [scriptblock]$Read)
        $v = ''
        try { $v = [string](& $Read) } catch { $v = '(unavailable: ' + $_.Exception.Message + ')' }
        Add-ToolkitLogLine 'ENV' ($Name.PadRight(16) + ': ' + $v)
    }
    & $snap 'Tool' { $env:TOOL_NAME + ' ' + $env:TOOL_VERSION + ' (' + $env:TOOLKIT_LAUNCHER_VERSION + ')' }
    & $snap 'Script' { $env:SCRIPT_PATH }
    & $snap 'Arguments' { $env:TK_FWD + ' ' + $env:TOOLKIT_TOOL_ARGS }
    & $snap 'Process' { 'PID ' + $PID + ' | ' + [Diagnostics.Process]::GetCurrentProcess().ProcessName + ' | 64BitProcess=' + [Environment]::Is64BitProcess + ' | 64BitOS=' + [Environment]::Is64BitOperatingSystem }
    & $snap 'PowerShell' { $PSVersionTable.PSVersion.ToString() + ' (' + $PSVersionTable.PSEdition + ') CLR ' + [Environment]::Version }
    & $snap 'Language mode' { $ExecutionContext.SessionState.LanguageMode }
    & $snap 'Execution policy' { (Get-ExecutionPolicy -List | ForEach-Object { [string]$_.Scope + '=' + [string]$_.ExecutionPolicy }) -join ', ' }
    & $snap 'Culture' { [Globalization.CultureInfo]::CurrentCulture.Name + ' | UI ' + [Globalization.CultureInfo]::CurrentUICulture.Name + ' | OEM CP ' + [Console]::OutputEncoding.CodePage }
    & $snap 'User' { $env:USERDOMAIN + '\' + $env:USERNAME + ' | SID ' + [Security.Principal.WindowsIdentity]::GetCurrent().User.Value }
    & $snap 'Elevated' { (New-Object Security.Principal.WindowsPrincipal([Security.Principal.WindowsIdentity]::GetCurrent())).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator) }
    & $snap 'Console' { 'WT_SESSION=' + $(if ($env:WT_SESSION) { 'yes' } else { 'no' }) + ' | input redirected=' + [Console]::IsInputRedirected + ' | output redirected=' + [Console]::IsOutputRedirected + ' | window ' + $Host.UI.RawUI.WindowSize.Width + 'x' + $Host.UI.RawUI.WindowSize.Height }
    & $snap 'Windows' {
        $k = Get-ItemProperty -LiteralPath 'HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion' -ErrorAction Stop
        [string]$k.ProductName + ' ' + [string]$k.DisplayVersion + ' build ' + [string]$k.CurrentBuildNumber + '.' + [string]$k.UBR + ' (' + [string]$k.EditionID + ', ' + [string]$k.InstallationType + ')'
    }
    & $snap 'Memory' {
        $os = Get-CimInstance -ClassName Win32_OperatingSystem -ErrorAction Stop
        'free ' + [math]::Round($os.FreePhysicalMemory / 1024) + ' MB of ' + [math]::Round($os.TotalVisibleMemorySize / 1024) + ' MB | last boot ' + $os.LastBootUpTime
    }
    & $snap 'System drive' {
        $d = New-Object System.IO.DriveInfo($env:SystemDrive)
        $env:SystemDrive + ' free ' + [math]::Round($d.AvailableFreeSpace / 1GB, 1) + ' GB of ' + [math]::Round($d.TotalSize / 1GB, 1) + ' GB (' + $d.DriveFormat + ')'
    }
    & $snap 'Log folder' { [System.IO.Path]::GetDirectoryName($script:ToolkitLogPath) }
    & $snap 'Environment' {
        (Get-ChildItem Env: | Where-Object { $_.Name -like 'TOOLKIT_*' -or $_.Name -like 'TOOL_*' -or $_.Name -in @('SCRIPT_DIR', 'PS5_EXE', 'PROCESSOR_ARCHITECTURE', 'PROCESSOR_ARCHITEW6432') } | Sort-Object Name | ForEach-Object { $_.Name + '=' + $_.Value }) -join ' | '
    }
    & $snap 'Modules' { (Get-Module | ForEach-Object { $_.Name + ' ' + $_.Version }) -join ', ' }
}

function Initialize-ToolkitLog {
    param(
        [Parameter(Mandatory = $false)]
        [string]$PreferredDir = '',
        [Parameter(Mandatory = $false)]
        [string]$Prefix = 'Toolkit',
        [Parameter(Mandatory = $false)]
        [string]$FallbackFolderName = ''
    )
    # $FallbackFolderName is accepted so existing callers keep working; it is no longer used.
    $script:ToolkitLogStartUtc = [DateTime]::UtcNow
    if ($env:TOOLKIT_NO_LOG -eq '1') {
        $script:ToolkitLogPath = ''
        return ''
    }
    if ([string]::IsNullOrWhiteSpace($PreferredDir)) { $PreferredDir = [string]$env:SCRIPT_DIR }
    if ([string]::IsNullOrWhiteSpace($PreferredDir)) { $PreferredDir = (Get-Location).Path }

    $logDir = Join-Path $PreferredDir 'logs'
    try {
        if (-not (Test-Path -LiteralPath $logDir)) {
            [void][System.IO.Directory]::CreateDirectory($logDir)
        }
        $probe = Join-Path $logDir ('.write_test_' + [Guid]::NewGuid().ToString('N'))
        [System.IO.File]::WriteAllText($probe, 'ok', $script:ToolkitUtf8NoBom)
        Remove-Item -LiteralPath $probe -Force -ErrorAction SilentlyContinue
    } catch {
        $script:ToolkitLogPath = ''
        Write-Host ('[WARN] Logging is off: the folder ' + $logDir + ' cannot be written (' + $_.Exception.Message + '). Copy the script to a writable folder to keep a log.') -ForegroundColor Yellow
        return ''
    }

    $stamp = (Get-Date).ToString('yyyyMMdd_HHmmss')
    $comp  = if ([string]::IsNullOrWhiteSpace($env:COMPUTERNAME)) { 'LOCALHOST' } else { $env:COMPUTERNAME }
    Remove-ToolkitOldLogs -Dir $logDir -Prefix $Prefix
    $script:ToolkitLogPath        = Join-Path $logDir ($Prefix + '_Debug_' + $comp + '_' + $stamp + '.log')
    $script:ToolkitTranscriptPath = Join-Path $logDir ($Prefix + '_Transcript_' + $comp + '_' + $stamp + '.log')

    $header = @(
        '============================================================================',
        ('Session Start : ' + (Get-Date).ToString('yyyy-MM-dd HH:mm:ss zzz')),
        ('Computer      : ' + $comp),
        ('Debug log     : very verbose, written here only, never shown in the terminal'),
        '============================================================================'
    )
    try {
        [System.IO.File]::WriteAllLines($script:ToolkitLogPath, $header, $script:ToolkitUtf8NoBom)
    } catch {
        $script:ToolkitLogPath = ''
        return ''
    }
    Write-ToolkitEnvironmentSnapshot

    try {
        Start-Transcript -LiteralPath $script:ToolkitTranscriptPath -Force -ErrorAction Stop | Out-Null
        $script:ToolkitTranscriptOn = $true
    } catch {
        $script:ToolkitTranscriptOn = $false
        Add-ToolkitLogLine 'WARN' ('Transcript did not start: ' + $_.Exception.Message)
    }

    return $script:ToolkitLogPath
}

function Get-ToolkitLogPath {
    return $script:ToolkitLogPath
}

function Write-ToolkitDebugOnly {
    param(
        [Parameter(Mandatory = $false)]
        [AllowEmptyString()]
        [string]$Message = ''
    )
    Add-ToolkitLogLine 'DEBUG' $Message
}

function Write-ToolkitTrace {
    # Log only. Category is a short upper-case word (CMD, REG, WMI, STEP, NET ...); the
    # number is milliseconds since the run started, so slow steps stand out.
    param(
        [Parameter(Mandatory = $true, Position = 0)]
        [string]$Category,
        [Parameter(Mandatory = $false, Position = 1)]
        [AllowEmptyString()]
        [string]$Message = ''
    )
    if ([string]::IsNullOrWhiteSpace($script:ToolkitLogPath)) { return }
    $ms = [int64]([DateTime]::UtcNow - $script:ToolkitLogStartUtc).TotalMilliseconds
    Add-ToolkitLogLine 'TRACE' ('+' + $ms + 'ms ' + $Category + ' ' + $Message)
}

function Write-ToolkitError {
    # Log only: the whole error, so the terminal can stay short.
    param(
        [Parameter(Mandatory = $true, Position = 0)]
        $ErrorRecord,
        [Parameter(Mandatory = $false, Position = 1)]
        [string]$Context = ''
    )
    if ([string]::IsNullOrWhiteSpace($script:ToolkitLogPath)) { return }
    try {
        $ex = $null
        if ($ErrorRecord -is [System.Management.Automation.ErrorRecord]) { $ex = $ErrorRecord.Exception } else { $ex = $ErrorRecord }
        Add-ToolkitLogLine 'ERROR' ($Context + ' ' + $ex.GetType().FullName + ': ' + $ex.Message)
        if ($ErrorRecord -is [System.Management.Automation.ErrorRecord]) {
            Add-ToolkitLogLine 'ERROR' ('  at ' + $ErrorRecord.InvocationInfo.PositionMessage.Replace([Environment]::NewLine, ' | '))
            if ($ErrorRecord.ScriptStackTrace) { Add-ToolkitLogLine 'ERROR' ('  stack ' + $ErrorRecord.ScriptStackTrace.Replace([Environment]::NewLine, ' | ')) }
        }
        $inner = $ex.InnerException
        $depth = 0
        while ($null -ne $inner -and $depth -lt 8) {
            Add-ToolkitLogLine 'ERROR' ('  inner ' + $inner.GetType().FullName + ': ' + $inner.Message)
            $inner = $inner.InnerException
            $depth++
        }
    } catch {}
}

function Write-ToolkitLog {
    param(
        [Parameter(Mandatory = $false, Position = 0)]
        [AllowEmptyString()]
        [string]$Message = '',
        [Parameter(Mandatory = $false, Position = 1)]
        [string]$Color = 'White'
    )
    try {
        if ([string]::IsNullOrEmpty($Message)) {
            Write-Host ''
        } else {
            Write-Host $Message -ForegroundColor $Color
        }
    } catch {
        Write-Host $Message
    }
    Add-ToolkitLogLine '' $Message
}

function Stop-ToolkitLog {
    param(
        [Parameter(Mandatory = $false)]
        [int]$ExitCode = 0
    )
    if (-not [string]::IsNullOrWhiteSpace($script:ToolkitLogPath)) {
        $secs = [math]::Round(([DateTime]::UtcNow - $script:ToolkitLogStartUtc).TotalSeconds, 1)
        Add-ToolkitLogLine '' ('Session End | ExitCode=' + $ExitCode + ' | ' + $secs + ' s')
    }
    if ($script:ToolkitTranscriptOn) {
        try { Stop-Transcript | Out-Null } catch {}
        $script:ToolkitTranscriptOn = $false
    }
}
# <<< COMPONENT components/shared/Toolkit-Log.ps1

# >>> COMPONENT components/shared/Toolkit-BitLockerStatus.ps1
# ============================================================================
# Component : Toolkit-BitLockerStatus
# Version   : 1.1.1
# Requires  : Windows PowerShell 5.1 or PowerShell 7.x, Set-StrictMode 2.0 safe,
#             Administrator for full detail (Win32_EncryptableVolume)
# Depends on: nothing (read-only; it never suspends or changes BitLocker)
# Purpose   : One shared, read-only BitLocker state for a volume, so every tool
#             gives the same answer before a reboot, firmware, Secure Boot or
#             Sysprep step.
#               Get-ToolkitBitLockerState [-MountPoint C:]
#             Sources, first that answers wins:
#               1. Win32_EncryptableVolume (root\CIMV2\Security\
#                  MicrosoftVolumeEncryption): GetProtectionStatus,
#                  GetConversionStatus, GetKeyProtectors, GetKeyProtectorType,
#                  GetSuspendCount. Needs Administrator.
#               2. Get-BitLockerVolume (BitLocker module, Windows PowerShell 5.1
#                  and PowerShell 7 on editions that include BitLocker).
#             manage-bde text is not parsed: it is translated on non-English
#             Windows, which made earlier copies misread the state.
#
#   Result fields
#     MountPoint, Found, ProtectionOn ($true/$false/$null), Protection
#     (On | Off | Suspended | Unknown), ConversionStatus (FullyDecrypted,
#     FullyEncrypted, EncryptionInProgress, DecryptionInProgress,
#     EncryptionPaused, DecryptionPaused, Unknown), EncryptionPercent,
#     SuspendCount (reboots left before protection resumes, -1 unknown),
#     KeyProtectors (TPM, TpmPin, TpmStartupKey, TpmPinStartupKey,
#     RecoveryPassword, ExternalKey, PublicKey, Passphrase, TpmCertificate,
#     CngProtector), HasRecoveryPassword, HasPreBootPin, RequiresBootInput
#     (1.1.0: $true when a PIN, startup key or passphrase protector means
#     someone must be present at the next boot), Source, Error
# Source    : Merged from Get-BitLockerStatusFromCim / -FromModule (Secure Boot),
#             Get-SystemDriveBitLockerSummary (DiskCheck),
#             Get-FixedVolumeBitLockerState (Audit Mode) and
#             Test-BitLockerPreBootPin (System Repair Toolkit).
#             1.1.1: "Suspended" is reported only for a FULLY encrypted volume.
#             GetProtectionStatus returns PROTECTION OFF for a partially
#             encrypted volume too (encryption still running or paused), so a
#             volume being encrypted was wrongly shown as Suspended.
#             Resolve-ToolkitBitLockerProtection holds the rule (tested offline).
# ============================================================================
Set-StrictMode -Version 2.0

function ConvertTo-ToolkitKeyProtectorName {
    param([int]$Type)
    switch ($Type) {
        1 { return 'TPM' }
        2 { return 'ExternalKey' }
        3 { return 'RecoveryPassword' }
        4 { return 'TpmPin' }
        5 { return 'TpmStartupKey' }
        6 { return 'TpmPinStartupKey' }
        7 { return 'PublicKey' }
        8 { return 'Passphrase' }
        9 { return 'TpmCertificate' }
        10 { return 'CngProtector' }
        default { return 'Unknown' }
    }
}

function Resolve-ToolkitBitLockerProtection {
    # Protection label from the raw values. GetProtectionStatus is OFF for a partially
    # encrypted volume and when the key is in the clear (protectors disabled = suspended),
    # so only a fully encrypted volume with protectors and protection off is Suspended.
    param(
        $ProtectionOn,
        [string]$ConversionStatus = 'Unknown',
        [int]$KeyProtectorCount = 0
    )
    if ($ProtectionOn -eq $true) { return 'On' }
    if ($ProtectionOn -eq $false) {
        if ($ConversionStatus -eq 'FullyEncrypted' -and $KeyProtectorCount -gt 0) { return 'Suspended' }
        return 'Off'
    }
    return 'Unknown'
}

function Get-ToolkitBitLockerState {
    [CmdletBinding()]
    param(
        [Parameter(Mandatory = $false)]
        [ValidatePattern('^[A-Za-z]:$')]
        [string]$MountPoint = $env:SystemDrive
    )
    $r = [ordered]@{
        MountPoint          = $MountPoint.ToUpperInvariant()
        Found               = $false
        ProtectionOn        = $null
        Protection          = 'Unknown'
        ConversionStatus    = 'Unknown'
        EncryptionPercent   = -1
        SuspendCount        = -1
        KeyProtectors       = [string[]]@()
        HasRecoveryPassword = $false
        HasPreBootPin       = $false
        RequiresBootInput   = $false
        Source              = ''
        Error               = ''
    }
    $convNames = @('FullyDecrypted', 'FullyEncrypted', 'EncryptionInProgress', 'DecryptionInProgress', 'EncryptionPaused', 'DecryptionPaused')

    # 1. Win32_EncryptableVolume
    $vol = $null
    try {
        $filter = "DriveLetter='" + $r.MountPoint + "'"
        $vol = @(Get-CimInstance -Namespace 'root\CIMV2\Security\MicrosoftVolumeEncryption' -ClassName Win32_EncryptableVolume -Filter $filter -OperationTimeoutSec 30 -ErrorAction Stop) | Select-Object -First 1
    } catch {
        $r.Error = $_.Exception.Message
    }
    if ($null -ne $vol) {
        $r.Found = $true
        $r.Source = 'Win32_EncryptableVolume'
        try {
            $ps = Invoke-CimMethod -InputObject $vol -MethodName GetProtectionStatus -ErrorAction Stop
            if ($ps.ReturnValue -eq 0) {
                if ([int]$ps.ProtectionStatus -eq 1) { $r.ProtectionOn = $true; $r.Protection = 'On' }
                elseif ([int]$ps.ProtectionStatus -eq 0) { $r.ProtectionOn = $false; $r.Protection = 'Off' }
            }
        } catch {}
        try {
            $cs = Invoke-CimMethod -InputObject $vol -MethodName GetConversionStatus -ErrorAction Stop
            if ($cs.ReturnValue -eq 0) {
                $c = [int]$cs.ConversionStatus
                if ($c -ge 0 -and $c -lt $convNames.Count) { $r.ConversionStatus = $convNames[$c] }
                $r.EncryptionPercent = [int]$cs.EncryptionPercentage
            }
        } catch {}
        try {
            $sc = Invoke-CimMethod -InputObject $vol -MethodName GetSuspendCount -ErrorAction Stop
            if ($sc.ReturnValue -eq 0) { $r.SuspendCount = [int]$sc.SuspendCount }
        } catch {}
        try {
            $kp = Invoke-CimMethod -InputObject $vol -MethodName GetKeyProtectors -ErrorAction Stop
            $names = New-Object System.Collections.Generic.List[string]
            if ($kp.ReturnValue -eq 0) {
                foreach ($id in @($kp.VolumeKeyProtectorID)) {
                    if ([string]::IsNullOrEmpty([string]$id)) { continue }
                    try {
                        $kt = Invoke-CimMethod -InputObject $vol -MethodName GetKeyProtectorType -Arguments @{ VolumeKeyProtectorID = [string]$id } -ErrorAction Stop
                        if ($kt.ReturnValue -eq 0) { $names.Add((ConvertTo-ToolkitKeyProtectorName -Type ([int]$kt.KeyProtectorType))) }
                    } catch {}
                }
            }
            $r.KeyProtectors = [string[]]$names.ToArray()
        } catch {}
    } else {
        # 2. BitLocker module
        try {
            if (Get-Command -Name Get-BitLockerVolume -ErrorAction SilentlyContinue) {
                $bv = Get-BitLockerVolume -MountPoint $r.MountPoint -ErrorAction Stop
                if ($null -ne $bv) {
                    $r.Found = $true
                    $r.Source = 'Get-BitLockerVolume'
                    $r.Error = ''
                    $prot = [string]$bv.ProtectionStatus
                    if ($prot -eq 'On') { $r.ProtectionOn = $true; $r.Protection = 'On' }
                    elseif ($prot -eq 'Off') { $r.ProtectionOn = $false; $r.Protection = 'Off' }
                    $vs = [string]$bv.VolumeStatus
                    if ($convNames -contains $vs) { $r.ConversionStatus = $vs }
                    try { $r.EncryptionPercent = [int]$bv.EncryptionPercentage } catch {}
                    $names = New-Object System.Collections.Generic.List[string]
                    foreach ($k in @($bv.KeyProtector)) {
                        if ($null -eq $k) { continue }
                        switch ([string]$k.KeyProtectorType) {
                            'Tpm'                      { $names.Add('TPM') }
                            'TpmPin'                   { $names.Add('TpmPin') }
                            'TpmStartupKey'            { $names.Add('TpmStartupKey') }
                            'TpmPinStartupKey'         { $names.Add('TpmPinStartupKey') }
                            'RecoveryPassword'         { $names.Add('RecoveryPassword') }
                            'NumericalPassword'        { $names.Add('RecoveryPassword') }
                            'ExternalKey'              { $names.Add('ExternalKey') }
                            'Password'                 { $names.Add('Passphrase') }
                            'TpmNetworkKey'            { $names.Add('TpmCertificate') }
                            'AdAccountOrGroup'         { $names.Add('CngProtector') }
                            default                    { $names.Add([string]$k.KeyProtectorType) }
                        }
                    }
                    $r.KeyProtectors = [string[]]$names.ToArray()
                }
            }
        } catch {
            if ([string]::IsNullOrEmpty($r.Error)) { $r.Error = $_.Exception.Message }
        }
    }

    $r.HasRecoveryPassword = (@($r.KeyProtectors) -contains 'RecoveryPassword')
    $r.HasPreBootPin = ((@($r.KeyProtectors) -contains 'TpmPin') -or (@($r.KeyProtectors) -contains 'TpmPinStartupKey'))
    foreach ($kpName in @('TpmPin', 'TpmStartupKey', 'TpmPinStartupKey', 'ExternalKey', 'Passphrase')) {
        if (@($r.KeyProtectors) -contains $kpName) { $r.RequiresBootInput = $true }
    }
    $r.Protection = Resolve-ToolkitBitLockerProtection -ProtectionOn $r.ProtectionOn -ConversionStatus $r.ConversionStatus -KeyProtectorCount (@($r.KeyProtectors).Count)
    return [PSCustomObject]$r
}
# <<< COMPONENT components/shared/Toolkit-BitLockerStatus.ps1

# >>> COMPONENT components/Check-PhysicalDisks.ps1
# ============================================================================
# Component : Check-PhysicalDisks
# Version   : 3.5.0
# Requires  : Windows PowerShell 5.1 or PowerShell 7.x, Set-StrictMode 2.0 safe
# Depends on: components/shared/Toolkit-Log.ps1 (Write-ToolkitDebugOnly)
# Purpose   : List physical disks (Get-PhysicalDisk) and classify their health.
#             Read-only.
# ============================================================================
Set-StrictMode -Version 2.0

function Get-DcPhysicalDiskSummary {
    [object[]]$physDisks = @()
    try {
        $physDisks = @(Get-PhysicalDisk -ErrorAction Stop | Sort-Object -Property DeviceId)
    } catch {
        Write-ToolkitDebugOnly ('[WARN] Get-PhysicalDisk failed: ' + $_.Exception.Message)
    }
    return $physDisks
}

function Get-DcDiskHealthLevel {
    # HealthStatus is Healthy, Warning, Unhealthy or Unknown. Only Unhealthy is
    # critical; Unknown (common on USB bridges and some RAID controllers) is a warning.
    param([string]$HealthStatus)
    switch ($HealthStatus) {
        'Healthy'   { return 'OK' }
        'Unhealthy' { return 'Critical' }
        default     { return 'Warning' }
    }
}
# <<< COMPONENT components/Check-PhysicalDisks.ps1

# >>> COMPONENT components/Check-StorageReliability.ps1
# ============================================================================
# Component : Check-StorageReliability
# Version   : 3.5.0
# Requires  : Windows PowerShell 5.1 or PowerShell 7.x, Set-StrictMode 2.0 safe
# Depends on: components/shared/Toolkit-SafeHelpers.ps1, Toolkit-Log.ps1
# Purpose   : Read the storage reliability counters (Get-StorageReliabilityCounter)
#             for one physical disk: temperature, wear, uncorrected read and
#             write errors, power-on hours. Read-only. Many USB and RAID
#             controllers do not report these counters.
# ============================================================================
Set-StrictMode -Version 2.0

function Get-DcDiskReliabilitySummary {
    param([Parameter(Mandatory = $true)]$PhysicalDisk)
    try {
        $rel = Get-StorageReliabilityCounter -PhysicalDisk $PhysicalDisk -ErrorAction Stop
        return [PSCustomObject]@{
            Supported    = $true
            Temperature  = Get-ToolkitSafeProperty -InputObject $rel -PropertyName 'Temperature' -DefaultValue 'N/A'
            Wear         = Get-ToolkitSafeProperty -InputObject $rel -PropertyName 'Wear' -DefaultValue 'N/A'
            ReadErrors   = Get-ToolkitSafeProperty -InputObject $rel -PropertyName 'ReadErrorsUncorrected' -DefaultValue 'N/A'
            WriteErrors  = Get-ToolkitSafeProperty -InputObject $rel -PropertyName 'WriteErrorsUncorrected' -DefaultValue 'N/A'
            PowerOnHours = Get-ToolkitSafeProperty -InputObject $rel -PropertyName 'PowerOnHours' -DefaultValue 'N/A'
        }
    } catch {
        Write-ToolkitDebugOnly ('[DEBUG] Get-StorageReliabilityCounter skipped on disk ' + $PhysicalDisk.DeviceId + ': ' + $_.Exception.Message)
        return [PSCustomObject]@{ Supported = $false; Temperature = 'N/A'; Wear = 'N/A'; ReadErrors = 'N/A'; WriteErrors = 'N/A'; PowerOnHours = 'N/A' }
    }
}

function Get-DcDiskReliabilityLevel {
    # Uncorrected read/write errors are critical. Wear at 80 percent or more, or a
    # temperature of 65 C or more, is a warning. Values that are not numbers are ignored.
    param($Reliability)
    $num = { param($v) ([string]$v -match '^\d+$') }
    if ((& $num $Reliability.ReadErrors) -and [int64]$Reliability.ReadErrors -gt 0) { return 'Critical' }
    if ((& $num $Reliability.WriteErrors) -and [int64]$Reliability.WriteErrors -gt 0) { return 'Critical' }
    if ((& $num $Reliability.Wear) -and [int]$Reliability.Wear -ge 80) { return 'Warning' }
    if ((& $num $Reliability.Temperature) -and [int]$Reliability.Temperature -ge 65) { return 'Warning' }
    return 'OK'
}
# <<< COMPONENT components/Check-StorageReliability.ps1

# >>> COMPONENT components/Check-VolumesDirtyBit.ps1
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

function Invoke-DcVolumeDirtyNativeQuery {
    [CmdletBinding()]
    param([Parameter(Mandatory = $true)][string]$VolumePath)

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
    [DiskCheck.VolumeDirtyNative]::Query($VolumePath)
}

function Get-DcVolumeDirtyBitNative {
    # Returns $true, $false, or $null when the volume cannot be queried.
    param([string]$DriveLetter)
    $dl = ([string]$DriveLetter).Trim().TrimEnd('\')
    if ($dl -notmatch '^[A-Za-z]:$') { return $null }
    try {
        $r = Invoke-DcVolumeDirtyNativeQuery -VolumePath ('\\.\' + $dl.ToUpperInvariant())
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
# <<< COMPONENT components/Check-VolumesDirtyBit.ps1

# >>> COMPONENT components/Check-BitLockerStatus.ps1
# ============================================================================
# Component : Check-BitLockerStatus
# Version   : 3.5.0
# Requires  : Windows PowerShell 5.1 or PowerShell 7.x, Set-StrictMode 2.0 safe
# Depends on: components/shared/Toolkit-BitLockerStatus.ps1 (Get-ToolkitBitLockerState)
# Purpose   : One readable line about BitLocker / device encryption on a volume
#             for the report. The state comes from the shared, read-only
#             Get-ToolkitBitLockerState (Win32_EncryptableVolume first, then
#             Get-BitLockerVolume), so every toolkit gives the same answer and
#             no translated manage-bde text is parsed. Read-only.
# ============================================================================
Set-StrictMode -Version 2.0

function Get-DcSystemDriveBitLockerSummary {
    param([string]$MountPoint = $env:SystemDrive)
    $b = Get-ToolkitBitLockerState -MountPoint $MountPoint
    if (-not $b.Found) {
        $why = ''
        if (-not [string]::IsNullOrEmpty([string]$b.Error)) { $why = ' (' + [string]$b.Error + ')' }
        Write-ToolkitDebugOnly ('[DEBUG] BitLocker state not available for ' + $MountPoint + $why)
        return ($MountPoint + ' BitLocker status not available' + $why)
    }
    $protText = switch ([string]$b.Protection) {
        'On'        { 'protection on' }
        'Off'       { 'protection off' }
        'Suspended' { 'protection suspended' }
        default     { 'protection unknown (volume locked?)' }
    }
    $text = $MountPoint + ' BitLocker ' + $protText + ', ' + [string]$b.ConversionStatus
    if ([int]$b.EncryptionPercent -ge 0) { $text += ', ' + [int]$b.EncryptionPercent + ' percent encrypted' }
    if ([int]$b.SuspendCount -gt 0) { $text += ', resumes after ' + [int]$b.SuspendCount + ' restart(s)' }
    return $text
}
# <<< COMPONENT components/Check-BitLockerStatus.ps1

# >>> COMPONENT components/Check-StorageEvents.ps1
# ============================================================================
# Component : Check-StorageEvents
# Version   : 3.5.0
# Requires  : Windows PowerShell 5.1 or PowerShell 7.x, Set-StrictMode 2.0 safe
# Depends on: components/shared/Toolkit-Log.ps1 (Write-ToolkitDebugOnly)
# Purpose   : Critical, error and warning events from the storage drivers and
#             the file system in the System log for the last N days. Each
#             provider is queried on its own, so a provider that does not exist
#             on this PC, or a busy provider, cannot hide the others. Read-only.
# ============================================================================
Set-StrictMode -Version 2.0

# Storage stack providers in the System log. Ntfs events come from both the classic
# "Ntfs" source and "Microsoft-Windows-Ntfs".
$script:DiskHealthEventProviders = @('disk', 'Ntfs', 'Microsoft-Windows-Ntfs', 'stornvme', 'storahci', 'storport', 'volsnap')

function Get-DcRecentStorageIoEvents {
    param(
        [int]$Days = 14,
        [int]$MaxPerProvider = 200
    )
    $since = (Get-Date).AddDays(-$Days)
    $all = [System.Collections.Generic.List[object]]::new()
    foreach ($p in $script:DiskHealthEventProviders) {
        $filter = @{ LogName = 'System'; ProviderName = $p; Level = @(1, 2, 3); StartTime = $since }
        try {
            foreach ($e in @(Get-WinEvent -FilterHashtable $filter -MaxEvents $MaxPerProvider -ErrorAction Stop)) { $all.Add($e) }
        } catch {
            # "No events were found" and "no provider" both land here; neither is a problem.
            Write-ToolkitDebugOnly ('[DEBUG] ' + $p + ': ' + $_.Exception.Message)
        }
    }
    return @($all)
}
# <<< COMPONENT components/Check-StorageEvents.ps1

# >>> COMPONENT components/Invoke-OnlineChkdsk.ps1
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
# <<< COMPONENT components/Invoke-OnlineChkdsk.ps1

# >>> COMPONENT components/DiskHealth-Main.ps1
# ============================================================================
# Component : DiskHealth-Main
# Version   : 3.5.0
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
    $env:LOG_FILE = [string](Initialize-ToolkitLog -PreferredDir $env:SCRIPT_DIR -Prefix 'SafeDiskHealthCheck')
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
        $dep = Test-ToolkitDependencies -ToolName 'Safe Disk Health Check' -MinimumBuild 10240 -Admin 'Required' `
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
# <<< COMPONENT components/DiskHealth-Main.ps1

Invoke-DcTool
