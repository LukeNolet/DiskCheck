# Safe Disk Health Check for Windows 10 and Windows 11

![OS](https://img.shields.io/badge/OS-Windows%2010%20%7C%20Windows%2011-0078D4?logo=windows)
![PowerShell](https://img.shields.io/badge/PowerShell-5.1%20%7C%207-5391FE?logo=powershell)
![Release](https://img.shields.io/badge/Release-v3.3.0-blue)
![License](https://img.shields.io/badge/License-MIT-green)

A read-only disk and storage health check for Windows, written in PowerShell, for SSD,
NVMe and hard drives. It looks at physical disk health, the drive reliability counters (temperature, wear, uncorrected errors), free
space and the NTFS dirty bit on each fixed volume, BitLocker, recent storage driver
and file system events, and runs an online `chkdsk /scan` on the Windows drive. It
then gives one plain verdict. It never formats, partitions or repairs a disk offline and
never schedules a restart check; the only thing it starts is the online `chkdsk /scan`
described below.

Use it before a Windows repair or feature update, or when a PC freezes, gets slow or
logs disk errors.

## How to run it

Download `Invoke-SafeDiskHealthCheck.cmd` from the repository root and double-click it.
It is one self-contained file and asks for administrator rights itself.

```
Invoke-SafeDiskHealthCheck.cmd [/NonInteractive] [/NoLog] [/NoWT] [/AllowScroll] [/ForcePS5] [/?]
```

| Switch | Effect |
| :--- | :--- |
| `/NonInteractive` | No prompts or pauses (for scripts and remote tools) |
| `/NoLog` | Do not write a log file |
| `/NoWT` | Stay in the current console instead of reopening in Windows Terminal |
| `/AllowScroll` | Keep normal scrollback during the run |
| `/ForcePS5` | Use Windows PowerShell 5.1 even when PowerShell 7 is installed |
| `/AllowPreview` | Use PowerShell 7 preview (pre-release) without asking when no stable PowerShell 7 exists |
| `/?` | Show usage |

## Before the checks: dependency check

<details>
<summary>Before the checks: dependency check (click to expand)</summary>

Before step 1 the tool checks that this PC can run it, using the shared
`Toolkit-DependencyCheck` component, and prints one line per problem with an
`Action:` line that says what to do:

| Item | Result when missing | Action shown |
| :--- | :--- | :--- |
| Windows 10 or later (build 10240+) | Stops, exit `1` | Use a supported Windows version |
| Administrator | Stops, exit `1` | Run as administrator |
| PowerShell 5.1 or later, FullLanguage mode | Stops, exit `1` | Update Windows / ask the administrator to allow the tool |
| `Get-CimInstance`, `Get-WinEvent`, `chkdsk.exe`, `fsutil.exe` | Stops, exit `1` | `/ForcePS5` under PowerShell 7, otherwise repair Windows |
| `Get-PhysicalDisk`, `Get-StorageReliabilityCounter` | Warning; the disk and counter steps report nothing | none needed |
| 32-bit PowerShell on 64-bit Windows | Warning | Start from the `.cmd`, which opens 64-bit PowerShell |
| Server Core | Information | Copy the log to a PC with a desktop |
| PowerShell 7 | Information, or a warning when the installed 7.x is out of support | Whether it can be installed safely on this PC, and the exact command (`winget install --id Microsoft.PowerShell --source winget` on Windows 10/11). It is optional: the tool runs on Windows PowerShell 5.1. PowerShell 7 counts as installed whether it came from the MSI or the Microsoft Store: the launcher and the check look at the MSI path, the Store alias and package, and `pwsh` on `PATH`, and the report says which one was found. Only PowerShell and Windows Terminal published by Microsoft are used (valid Microsoft signature, or the Microsoft Store package from publisher id `8wekyb3d8bbwe`); anything else is ignored with a warning. PowerShell **preview** is used only when no stable PowerShell 7 exists: the tool warns and asks first (default: Windows PowerShell 5.1), `/AllowPreview` skips the question, and a non-interactive run falls back to 5.1. |

One file covers every supported Windows version, so DiskCheck has no separate
compatibility edition.

</details>

## What it checks

| Step | Check | Critical | Warning |
| :--- | :--- | :--- | :--- |
| 1 | Physical disks (`Get-PhysicalDisk`) | Health `Unhealthy` | Health `Warning` or `Unknown`, or no disks listed |
| 2 | Reliability counters (`Get-StorageReliabilityCounter`) | Any uncorrected read or write errors | Wear 80% or more, temperature 65 C or more |
| 3 | Fixed volumes with a drive letter (`Win32_Volume`; dirty bit from `DirtyBitSet`, else `FSCTL_IS_VOLUME_DIRTY` asked of the file system (any display language), else `fsutil dirty query` (English output only)) | Dirty bit set, or less than 10% free | Less than 15% free, dirty bit could not be read, or free space could not be read (a locked BitLocker data drive or an unformatted volume has no size) |
| 4 | BitLocker (shared `Toolkit-BitLockerStatus`: `Win32_EncryptableVolume`, then `Get-BitLockerVolume`) | | (information only) |
| 5 | System log, last 14 days: critical, error and warning events from disk, Ntfs, stornvme, storahci, storport, volsnap | | Any such event |
| 6 | `chkdsk C: /scan` (NTFS only, volume stays online; skipped with an `[INFO]` line on other file systems) | Exit `3`: errors need an offline repair, or the disk could not be checked, or any other code | Exit `1` (errors found and fixed) or `2` (cleanup done or pending) |

What each line on screen shows:

* **Step 1:** one line per disk: number, name, media and bus type, size, `Health=` and `Status=`.
* **Step 2:** temperature (C), wear (%), uncorrected read and write errors and power-on hours,
  or "the controller does not report reliability counters".
* **Step 3:** drive letter, file system, free GB of total GB (%), and the dirty bit
  (`clear`, `SET (chkdsk will run at restart)` or `not verified`). The debug log names
  where the dirty bit came from: `Win32_Volume`, `FSCTL` or `fsutil`.
* **Step 4:** protection (on, off, suspended, unknown), conversion status, percent
  encrypted and, when suspended, the restarts left before protection resumes.
* **Step 5:** the number of events, then up to ten groups `source, event ID : count, last date`.
* **Step 6:** chkdsk exit code, its meaning and how long it took. On exit `3` it adds the
  advice to back up and run `chkdsk C: /f` yourself.
* **Verdict:** `[CRITICAL] N critical finding(s) and M warning(s)` (exit `2`),
  `[WARN] No critical findings, M warning(s)` or `[PASS] ...` (exit `0`).

About `chkdsk /scan`: Microsoft Learn describes it as an online scan for NTFS. Exit `1`
means chkdsk found and fixed errors while the volume stayed online; anything that needs the
volume locked is left for an offline `chkdsk /f`, which this tool never runs.

Many USB enclosures and RAID controllers do not report reliability counters; the check
says so instead of guessing.

**If it reports a critical finding:** back up your data first. For a file system
finding, run `chkdsk C: /f` yourself afterwards and restart. The tool does not do this
for you.

## Exit codes

<details>
<summary>Exit codes (click to expand)</summary>

| Code | Meaning |
| :--- | :--- |
| `0` | Healthy, or warnings only |
| `1` | Error while checking, not administrator, UAC declined, or the dependency check found a blocker |
| `2` | At least one critical finding |

In a `/NonInteractive` run without Administrator rights (no UAC question is possible), and when
the UAC question is declined or times out, the launcher writes `logs\Launcher_Debug.log` next
to the script (else `%TEMP%`; one file, overwritten; no computer, user or path names) and
prints one line: `[ABORTED] Not running as Administrator. Log: <path>`; exit code `1`.

When the script was started without Administrator rights and you accept the UAC prompt,
the first window waits for the elevated window and ends with the same exit code (Ctrl+C in
the elevated window gives `1`). If the elevated window hands the run to Windows Terminal,
that code cannot be read and the first window ends with `0`; add `/NoWT` when a script or
scheduled task needs the real code. Each run also deletes the toolkit's own temporary files
in `%TEMP%` (`tk_paused_*`, `tk_replay_*`, `tk_proc_*`) that are more than a day old, which
Ctrl+C followed by "Terminate batch job (Y/N)? Y" can leave behind.

</details>

## Logs, running indicator and memory

<details>
<summary>Logs, running indicator and memory (click to expand)</summary>

* **Logs:** `logs\` next to the script only, never shown in the terminal: a very detailed debug log (environment snapshot, commands with exit codes and durations, errors with stack) plus a transcript; the last 20 runs are kept. If the script folder is not writable the script runs without a log.
* **Running indicator:** `[HH:mm:ss] Step N of 6` lines, a window title such as
  `[/ RUNNING 01:42 6/6 37%] Disk health check - Online chkdsk C: /scan`, and Windows
  Terminal taskbar progress. During `chkdsk /scan` the percent follows chkdsk's own output.
* **Memory:** a warning appears if less than 256 MB of RAM is free (512 MB recommended).
  The check still runs.
* **Window:** the screen does not scroll into empty space while it runs. At the end the
  full output is printed again so you can scroll up and copy it (`/AllowScroll` turns this off).

</details>

## Repository layout

<details>
<summary>Repository layout (click to expand)</summary>

| Path | What it is |
| :--- | :--- |
| `Invoke-SafeDiskHealthCheck.cmd` | The tool. Standalone; the PowerShell inside is generated from `components\` |
| `components\*.ps1` | The checks, one job per file. Edit these, then run `node tools/sync-components.mjs`. Every function uses the `Dc` prefix (`functionPrefix` in `toolkit.json`, enforced by `tools/verify-toolkit.mjs`), so these files can be embedded next to other tools' modules |
| `components\DiskHealth-Main.ps1` | Two entry points. `Invoke-DcTool` is the standalone run (log, session guards, dependency check, running indicator, then the checks). `Invoke-DcChecks` runs the six checks only and returns `Tool`, `ExitCode`, `Result`, `Critical` and `Warnings`, so a host script (Event Viewer, a future all-in-one script) can run the disk checks inside its own session. See [ARCHITECTURE.md](https://github.com/LukeNolet/Powershell-sub-components-/blob/main/docs/ARCHITECTURE.md) |
| `components\shared\*.ps1` | Verbatim copies of [Powershell-sub-components](https://github.com/LukeNolet/Powershell-sub-components-). Do not edit here |
| `docs\Windows11_DiskHealth_Guide.pdf` | Technician guide |
| `tests\DiskCheck.Tests.ps1`, `tests\Invoke-PesterTests.ps1` | Pester 5 unit tests (disks, volumes, chkdsk and fsutil mocked; on Windows one read-only FSCTL dirty-bit query of the system drive runs). Run `powershell -NoProfile -ExecutionPolicy Bypass -File tests\Invoke-PesterTests.ps1` |
| `src\`, `index.html` | React/Vite viewer app: findings, simulator, file inspector with the original and fixed files, reference guide. `npm run dev` starts it |
| `tools\` | Launcher sync, component sync and verification scripts |

Every pull request runs `tools/verify-toolkit.mjs` (ASCII, CRLF, shared launcher block,
versions), `tools/sync-components.mjs --check`, and `tools/Test-ToolkitLaunchers.ps1` on
Windows with Windows PowerShell 5.1 (64-bit and 32-bit) and PowerShell 7, and
`.github/workflows/pester-tests.yml` runs the Pester tests on the same three. `npm test`
runs static checks on the tool (every embedded component exists, every called toolkit
function is defined, no repair switches, ASCII and CRLF).

</details>

## Sources

<details>
<summary>Sources (click to expand)</summary>

- [chkdsk](https://learn.microsoft.com/en-us/windows-server/administration/windows-commands/chkdsk) - Microsoft Learn: `/scan` is NTFS only and runs online; exit codes 0 to 3; `/f` needs the volume locked.
- [Install PowerShell 7 on Windows](https://learn.microsoft.com/en-us/powershell/scripting/install/installing-powershell-on-windows) - Microsoft Learn: PowerShell 7 installs side by side with Windows PowerShell 5.1, x64 and Arm64 packages, and the winget and MSI commands the dependency check shows.
- [PowerShell Support Lifecycle](https://learn.microsoft.com/en-us/powershell/scripting/install/powershell-support-lifecycle) - Microsoft Learn: which PowerShell 7 releases are still supported, used for the dependency check's PowerShell 7 advice.
- [fsutil dirty](https://learn.microsoft.com/en-us/windows-server/administration/windows-commands/fsutil-dirty) - Microsoft Learn: `fsutil dirty query`, its "is dirty" / "is not dirty" output, and what the dirty bit means.
- [FSCTL_IS_VOLUME_DIRTY](https://learn.microsoft.com/en-us/windows/win32/api/winioctl/ni-winioctl-fsctl_is_volume_dirty) - Microsoft Learn: the control code that returns the dirty flag (`VOLUME_IS_DIRTY`) of a volume handle, used when `Win32_Volume` does not report it.
- [Win32_EncryptableVolume class](https://learn.microsoft.com/en-us/windows/win32/secprov/win32-encryptablevolume) - Microsoft Learn: BitLocker `ProtectionStatus` and `ConversionStatus` values.
- [Get-PhysicalDisk](https://learn.microsoft.com/en-us/powershell/module/storage/get-physicaldisk) - Microsoft Learn: `HealthStatus` and `OperationalStatus` of each physical disk.
- [Get-WinEvent](https://learn.microsoft.com/en-us/powershell/module/microsoft.powershell.diagnostics/get-winevent) - Microsoft Learn: storage and file system events with `-FilterHashtable`.
- [Get-BitLockerVolume](https://learn.microsoft.com/en-us/powershell/module/bitlocker/get-bitlockervolume) - Microsoft Learn: BitLocker state when `Win32_EncryptableVolume` is not available.
- [Get-StorageReliabilityCounter](https://learn.microsoft.com/en-us/powershell/module/storage/get-storagereliabilitycounter) - Microsoft Learn: temperature, errors, wear and power-on time counters.

</details>

## License

MIT, see [LICENSE](LICENSE).
