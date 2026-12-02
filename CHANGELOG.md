# Changelog

All notable changes to the Safe Disk Health Check are listed here, newest first.

## [Unreleased]

### Added
- Only PowerShell and Windows Terminal published by Microsoft are used: a valid Microsoft Authenticode
  signature, or for Store apps the package with publisher id `8wekyb3d8bbwe`; anything else is ignored with a
  warning. Windows Terminal from the Microsoft Store is found (alias, `where.exe`, package folder).
  PowerShell preview is supported only when no stable PowerShell 7 exists: it warns and asks (default:
  fall back to Windows PowerShell 5.1); new `/AllowPreview` switch skips the question; non-interactive
  runs fall back. Synced from Powershell-sub-components- 1.10.1.

### Fixed
- A run that stops because it is not elevated (`/NonInteractive`, or a declined or timed-out UAC question) now
  writes `logs\Launcher_Debug.log` and prints one `[ABORTED]` line pointing to it, instead of writing no log and
  printing several lines. Synced from Powershell-sub-components- 1.11.1 (launcher block). Needs only the
  signed-in user.
- PowerShell 7 installed from the Microsoft Store (MSIX, under `WindowsApps`) was reported as not
  installed, and the launcher ignored it and ran Windows PowerShell 5.1, because only the MSI path
  `%ProgramFiles%\PowerShell\7\pwsh.exe` was checked. The launcher block now tries the MSI path, the
  Store execution alias, `where.exe` on the alias folder and the Store package folder; the shared
  `Toolkit-DependencyCheck` 1.2.0 also tries `Get-Command pwsh` and `Get-AppxPackage`, and reports where
  PowerShell 7 was found (`MSI`, `PATH`, `Store`). The install advice no longer adds
  `--installer-type wix` (it would add a second copy next to the Store one). Synced from
  Powershell-sub-components- 1.9.2.

### Changed
- Every previously empty `catch` in the tool modules now writes a debug line (function name and error message) to the log in the script folder, so swallowed errors are visible when diagnosing. No change to what the script does or shows.


## [3.5.0] - 2026-12-02

### Changed
- Logging is in the `logs` folder next to the script only (no `%PUBLIC%` fallback), very
  detailed (environment snapshot, commands, errors with stack), not shown in the terminal;
  the last 20 runs are kept.
- The dependency check states the Administrator need with the shared `-Admin 'Required'`
  mode (same behavior).
- Shared components, launcher (elevated Windows Terminal opened directly, one window hop
  fewer), verify tools and workflow synced to Powershell-sub-components- 1.9.0; PowerShell
  5.1 syntax lint added to CI.

## [3.4.0] - 2026-12-01

Modular build and dependency check (Powershell-sub-components 1.6.0).

### Added
- **Dependency check at start.** Before step 1 the tool checks the Windows build (10240
  or later), Administrator, PowerShell 5.1 or later in FullLanguage mode, `Get-CimInstance`,
  `Get-WinEvent`, `chkdsk.exe` and `fsutil.exe`, and warns when `Get-PhysicalDisk` or
  `Get-StorageReliabilityCounter` is missing or PowerShell runs as 32-bit on 64-bit Windows.
  Every problem has an `Action:` line. It also says whether PowerShell 7 is installed and
  supported, and whether and how it can be installed safely. A blocker ends the run with
  exit code `1`. New shared component `Toolkit-DependencyCheck` 1.0.0.
- **`Invoke-DcChecks`, a host entry.** The six checks moved out of the session code into
  `Invoke-DcChecks`, which returns `Tool`, `ExitCode`, `Result`, `Critical` and `Warnings`
  and never prompts or exits. `Invoke-DcTool` is the standalone run. A later Event
  Viewer build or all-in-one script can run the disk checks inside its own session.
- Pester tests for `Invoke-DcChecks` (healthy result, critical disk gives exit code 2).

### Changed
- **Every function uses the `Dc` prefix** (`Get-PhysicalDiskSummary` is now
  `Get-DcPhysicalDiskSummary`, `Invoke-DiskHealthCheck` is now `Invoke-DcTool`, and so on),
  declared as `functionPrefix` in `toolkit.json` and enforced by the shared
  `verify-toolkit.mjs` check 9, so these modules cannot clash with another tool's
  functions in a combined script. Behaviour and output are unchanged.
- Shared files re-synced from Powershell-sub-components 1.6.0: `tools/verify-toolkit.mjs`
  (composability check).

### Fixed
- **Session output kept at the end of a PowerShell 7 run.** Shared
  `Toolkit-ScrollbackReplay` 1.1.1 (Powershell-sub-components- 1.4.1) is synced into
  `components/shared/` and every launcher. Under PowerShell 7 the no-scroll screen's `Write-Host`
  capture recorded nothing (`.Contains()` on `$PSBoundParameters` cannot be called
  there), so when the run ended and the screen was left, the replay of the session was
  empty and the output disappeared from the window; the crash-safe replay file was
  empty too.

## [3.3.0] - 2026-12-01

Final re-audit.

### Fixed
- **Dirty bit readable on every display language.** When `Win32_Volume` does not report
  `DirtyBitSet`, the check asked `fsutil dirty query` and could only read its English
  text, so on other languages the dirty bit showed as "not verified" (a warning). It now
  asks the file system directly with `FSCTL_IS_VOLUME_DIRTY` first (new
  `Get-VolumeDirtyBitNative`; source shown as `FSCTL`), and the English `fsutil` text
  is only the last resort.
- **Shared launcher (Powershell-sub-components 1.3.6): the exit code survives UAC.** Started
  without Administrator rights, the first window used to end with `0` as soon as the
  elevated window opened. It now waits for the elevated run and ends with its exit code
  (Ctrl+C there gives `1`). After a hand-off to Windows Terminal the code cannot be read
  and `0` is returned; add `/NoWT` when a script needs it.
- **Temporary files after Ctrl+C.** Answering `Y` to "Terminate batch job (Y/N)?" left
  `tk_paused_*` / `tk_replay_*` files in `%TEMP%`; each run now deletes the toolkit's own
  temp files that are more than a day old. `Toolkit-Activity` 1.0.3 waits up to 3 seconds
  for a program stopped by Ctrl+C before deleting its `tk_proc_*` output files.

## [3.2.0] - 2026-12-01

### Fixed
- **Steps 3 and 5 stopped the whole check with "Argument types do not match".**
  `Get-FixedVolumeDirtySummary` and `Get-RecentStorageIoEvents` built their result with
  `New-Object System.Collections.Generic.List[object]` and returned `@($list)`. That list
  comes back wrapped in a PSObject, and `@()` on it throws in Windows PowerShell 5.1 and
  PowerShell 7 alike, so the volume, storage event and chkdsk steps never ran. Both now use
  `[System.Collections.Generic.List[object]]::new()`. Found by the new Pester tests.
- **No false "critical: 0% free" for volumes without a size.** A locked BitLocker data
  drive or an unformatted volume reports no capacity, which was counted as 0 percent free
  and made the whole check exit `2`. Free space is now "not readable" and a warning
  (new `Get-VolumeHealthLevel`).
- `tools/sync-components.mjs` had lost its "Source of truth" header lines compared with
  the shared repository; copied again unchanged.

### Added
- **Pester tests:** `tests/DiskCheck.Tests.ps1` (Pester 5, every call that would read or change the PC
  is mocked) and `tests/Invoke-PesterTests.ps1`, which finds or installs Pester 5 and
  exits with the number of failures. The new `.github/workflows/pester-tests.yml` runs them
  on Windows with Windows PowerShell 5.1 (64-bit and 32-bit) and PowerShell 7.
- README: every report line and how it is graded, what `chkdsk /scan` may do online,
  the web viewer and tests; Sources add Microsoft Learn `fsutil dirty` wording.
- `tools/check-shared-drift.mjs` from Powershell-sub-components 1.3.4, run by the
  updated `verify-toolkit.yml`: CI checks out the shared repository and fails if any
  shared component, the launcher block, a check script, the workflow or
  `.gitattributes` differs from it.

### Changed
- **Shared components from Powershell-sub-components 1.3.5:** `tools/launcher-block.cmd`
  (LAUNCHER v1 fixes: an unreadable PowerShell exit code is no longer reported as `0`,
  Ctrl+C maps to exit `1`), `Toolkit-Activity` 1.0.2, `Toolkit-SessionGuards` 1.0.1 and
  `Toolkit-Log` 1.0.1 (transcript works in folders whose name contains `[` or `]`), `Toolkit-BitLockerStatus` 1.1.1 (a volume that is still encrypting is no
  longer reported as Suspended),
  copied unchanged and re-embedded with `node tools/sync-components.mjs` and
  `node tools/sync-launcher.mjs`.
- `.gitattributes` replaced with the shared copy (adds the language-bar comment).

## [3.1.0] - 2026-12-01

### Changed
- **BitLocker line uses the shared `Toolkit-BitLockerStatus`** (copied into
  `components/shared/` and embedded). `Get-SystemDriveBitLockerSummary` is now a short
  formatter over `Get-ToolkitBitLockerState`. The old fallback that printed English-only
  `manage-bde -status` lines is gone; the shared check falls back to `Get-BitLockerVolume`
  instead, works in every display language, and also reports a suspended state and how
  many restarts remain before protection resumes.
- README opening names SSD, NVMe and hard drives; Sources add `Get-PhysicalDisk`,
  `Get-WinEvent` and `Get-BitLockerVolume` (Microsoft Learn).

### Changed (shared components 1.3.1)
- Shared components refreshed from Powershell-sub-components 1.3.1 and re-embedded with
  `tools/sync-components.mjs`: Toolkit-SafeHelpers 1.1.0 (registry reads use the 64-bit
  view, so a 32-bit PowerShell host sees the real `CurrentVersion` and servicing keys),
  Toolkit-Activity 1.0.1 (79-column status line when the host reports no width),
  Toolkit-Confirm 1.0.1 (title and taskbar show "waiting for input" during the typed
  confirmation), Toolkit-MemoryCheck 1.0.1 (comment wording matched to Microsoft Learn).

## [3.0.0] - 2026-12-01

### Changed (breaking)
- **One standalone file in the repository root.** `Invoke-SafeDiskHealthCheck.cmd` now carries every component inside it, so it runs on its own after a single download. `disk-health/` is gone: the PowerShell source is in `components/` (shared toolkit copies in `components/shared/`), the guide PDF is in `docs/`, this changelog is in the root. `tools/sync-components.mjs` copies `components/` into the `.cmd` and CI checks they match.
- Logs now go to `logs\` next to the script (or `%PUBLIC%\Documents\SafeDiskHealthCheck-Logs`).

### Added
- Running indicator from the shared `Toolkit-Activity` component: `[HH:mm:ss] Step N of 6` lines, a window-title heartbeat with elapsed time, and taskbar progress. During `chkdsk /scan` the indicator follows chkdsk's own percent output, so the window never looks frozen.
- Free-memory warning at start (256 MB minimum, 512 MB recommended). It never blocks.
- `LICENSE` (MIT), `GEMINI.md` for AI assistants, a Sources section in the README.
- 32-bit Windows PowerShell 5.1 run in the Windows CI job.

### Fixed
- **Storage events could be missed.** The old query asked for event IDs 1, 7, 17, 18, 19, 51, 55, 98, 129, 153 and 157 from every source with a 250-event cap and then filtered by source, so common ID 1 and 7 events from other sources could fill the cap. Each storage source (disk, Ntfs, Microsoft-Windows-Ntfs, stornvme, storahci, storport, volsnap) is now queried on its own for critical, error and warning levels. Ntfs events from `Microsoft-Windows-Ntfs` were not matched before. WHEA processor and PCI Express events are no longer counted as disk events.
- **chkdsk exit codes:** any non-zero code was "critical". Now `0` no errors, `1` fixed and `2` cleanup pending are warnings, `3` (errors need an offline repair, or the disk could not be checked) is critical, as documented by Microsoft.
- **Unknown disk health** was counted as critical; only `Unhealthy` is critical now, `Unknown` is a warning.
- **Dirty bit fallback:** `fsutil dirty query` ran but its result was never used. It is now used when `Win32_Volume.DirtyBitSet` is not reported. An unverified dirty bit is a warning.
- **BitLocker** status now comes from `Win32_EncryptableVolume` (works in every display language); `manage-bde -status` text is only a fallback.
- Uncorrected read/write error counts that a controller does not report are shown as `N/A` instead of `0`.
- The exit code is returned through `$global:TOOLKIT_EXIT_CODE` like every other toolkit script.
- Native tools are started from `[Environment]::SystemDirectory`, which is correct under 32-bit and 64-bit PowerShell.

### Removed
- `disk-health/`, `CHANGELOG_COMMIT_ENTRY.txt` and the stale hashed copies in `public/assets/aistudio/`.

## [2.4.0] - 2026-12-01

### Changed (Shared Sub-Components & Runnable From a Clone)
- **Runnable layout:** The launcher, components and docs now live in `disk-health/` under their real names (previously only hashed web-app copies in `public/assets/aistudio/`). The launcher no longer needs a `..\shared\` folder outside `disk-health/`; the previous `Toolkit-Common.ps1`, `Toolkit-DebugLog.ps1` and `Toolkit-SessionGuards.ps1` were never in any repository, so v2.3.81 stopped at startup with `Missing required shared component`.
- **Shared sub-components v1.0.0:** Copied verbatim from `LukeNolet/Powershell-sub-components-` into `disk-health/shared/` and loaded in dependency order (`Toolkit-SafeHelpers`, `Toolkit-Log`, `Toolkit-ScrollbackReplay`, `Toolkit-SessionGuards`). Renamed calls: `Get-SafeProp` -> `Get-ToolkitSafeProperty`, `Write-ToolkitUI` -> `Write-ToolkitLog`, `Write-ToolkitDebug` -> `Write-ToolkitDebugOnly`, `Initialize-/Stop-ToolkitDebugLog` -> `Initialize-/Stop-ToolkitLog`, `Enter-/Exit-RepairSessionGuards` -> `Enter-/Exit-ToolkitSessionGuards`, `Set-RepairTaskbarProgress` -> `Set-ToolkitTaskbarProgress`. `Update-RepairProgressBar` has no shared equivalent and is now a local `Update-DiskHealthProgress` (window title + taskbar progress).
- **No-scroll with copyable output:** The audit runs in the alternate screen buffer. At finish, error or Ctrl+C the `finally` block closes the log, restores QuickEdit and scrollback, replays the session output, then waits for ENTER/ESC (skipped with `/NonInteractive`). The wait now happens after the replay instead of before guard cleanup.
- **Native command safety:** `fsutil dirty query`, `chkdsk /scan` and `manage-bde -status` now run through `Invoke-ToolkitNativeCommand`, so stderr output cannot raise a terminating `NativeCommandError` under `ErrorActionPreference = 'Stop'`.

## [2.3.82] - 2026-11-30

### Documentation & AI Instructions Only (Zero Code Logic Changes)
- **Resolved README Drift Across All 6 Modules:** Updated `event-viewer-export/doc/README.md`, `secureboot/doc/README.md`, `audit/doc/README.md`, `repair/README.md`, `repair/doc/README.md`, and `disk-health/doc/README.md` to match the current `v2.3.82` architecture (`components/` layout, `0x5944`, `-rc 2`, Autopilot Pre-Provisioning `/oobe /shutdown`, signed UAC, automatic Windows Terminal handoff, and consolidated single-PDF guides).
- **Expanded `[AI_INSTRUCTIONS]` Text in `event-viewer-export/` (No Code Logic Modified):**
  - Added Section 6 listing every exported CSV (Excel-compatible), portable `.evtx`, and companion log file inside `EventViewer_Diagnostics_<STAMP>.zip` that the AI may request from the technician if it needs unfiltered rows or higher certainty.
  - Added Section 7 enforcing strict caution: prohibits blind code/command recommendations, requires labeling `[READ-ONLY VERIFICATION]` vs. `[SYSTEM-MODIFYING ACTION]` with explicit risk/prerequisite/rollback caveats, and instructs the AI to always advise technicians to verify findings independently and never run commands or scripts blindly.
- **Zero Code Modifications Verified:** Confirmed via SHA-256 hash comparison that every `.cmd` and `.ps1` file outside the `[AI_INSTRUCTIONS]` text lines in `event-viewer-export/` is byte-for-byte identical to `v2.3.81`, and archived `v2.3.81` into each module's `history/` folder.

## [2.3.81] - 2026-11-30

### Documentation Overhaul (Vector Flowcharts, Complete Sources & Strict Acronym Expansion)
- **Embedded Vector Flowcharts in All 6 Technical Guide PDFs:** Replaced text-only step lists with crisp, scalable vector (`SVG`) execution flowcharts featuring start/end nodes, process blocks, decision diamonds, Yes/No branch paths, and directional arrows across every module PDF and the root master guide.
- **Exhaustive Official Sources & References:** Included every official Microsoft Learn, Microsoft Support, Hardware Dev Center, and ElevenForum reference used by each module's scripts and fallback layers.
- **Strict Acronym Expansion & Zero Made-Up Acronyms:** Expanded every technical acronym on first use in every PDF and eliminated all informal/made-up abbreviations (e.g., replaced `Auto-WT`, `PFR`, `WU`, `MU`, `RAC`, `SB`, `EVD`, `CWD` with their proper full terms).
- **Synchronized Changelogs & History:** Updated all 6 `CHANGELOG.md` files to `v2.3.81` and archived `v2.3.80` into each module's `history/` folder.

## [2.3.80] - 2026-11-30

### Enhanced (Full-Detail Event Viewer AI Dossier & Time-Window Focus Instructions)
- **Full Event Detail & Complete Timestamps (`event-viewer-export/`):**
  - Removed truncation caps on `SECTION 3` (Deduplicated Noteworthy Events), `SECTION 4` (Full Chronological Event Timeline, sorted newest-first with bracketed `[CRITICAL-P0]`–`[LOW-P3]` tags), `SECTION 5B` (all PnP error devices), `SECTION 5C` (all Reliability Records), and `SECTION 5D` (all Crash Dumps) at Level 3, and expanded `SECTION 5G` CBS/DISM highlights to the last 40 real error lines.
  - Added individual occurrence `Timestamps` and `RecordIds` lists to every signature in `SECTION 3` and full `Detail:` lines + `Rec=` RecordId to every event in `SECTION 4`.
  - Added exact `Collected At` (`$collectedAtIso`) snapshot timestamps to all live point-in-time sections (`5A`, `5B`, `5F`, `5H`, `5I`).
- **Explicit Time-Window Focus & Filtering Rules in `[AI_INSTRUCTIONS]`:**
  - Defined exact `[TIME-FILTERABLE: YES]`, `[TIME-FILTERABLE: HYBRID]`, and `[TIME-FILTERABLE: NO — ALWAYS KEEP]` rules so you can run a full export (e.g., 30d or All Time) and prompt the AI to focus on any narrower window (such as "the past week").
  - Instructed the AI on what to filter strictly by timestamp (`SECTION 3`, `SECTION 4`, `5C`, `5D`, `5G`), what to highlight as recent change suspects while keeping baseline context (`5E` Windows Updates, `5J` Installed Programs), what cannot be time-filtered and must ALWAYS be kept (`SECTION 1`, `5A` SMART, `5B` PnP Errors, `5F` Secure Boot/WinRE, `5H` Driver Store, `5I` Signed Drivers), and to re-tally `SECTION 0`/`SECTION 2` counts from the filtered `SECTION 4` timeline.
- **Synchronized Changelogs, PDF Guide & History:** Updated `event-viewer-export/doc/Windows11_EventViewer_Diagnostics_Guide.pdf`, synced all 6 `CHANGELOG.md` files to `v2.3.80`, and archived `v2.3.79` into each module's `history/` folder.

## [2.3.79] - 2026-11-30

### Documentation Standardization (Single Consolidated Technical Guide PDF Per Module)
- **Strict 1-PDF-Per-Module Policy:** Consolidated multi-PDF module folders into **one** comprehensive technical guide PDF per module (removing duplicate per-script PDFs and retiring the legacy `repair/windows11_repair_guide.pdf`):
  - `event-viewer-export/doc/Windows11_EventViewer_Diagnostics_Guide.pdf`
  - `repair/doc/Windows11_SystemRepair_Guide.pdf`
  - `audit/doc/Windows11_AuditMode_Sysprep_Guide.pdf`
  - `disk-health/doc/Windows11_DiskHealth_Guide.pdf`
  - `secureboot/doc/Windows11_SecureBoot2023_Guide.pdf`
  - Plus `Toolkit_Architecture_Flow_Summary.pdf` at the toolkit root.
- **New Gold-Standard PDF Template:** Every module PDF now begins with an **Executive Technician Summary** followed by the complete structured reference layout: *Which Script Should I Use?*, *Key Capabilities*, *Quick Start & CLI Switches*, *Supported Windows Versions & Compatibility Fallback Layers*, *Pipeline & Collection Scope*, *Execution Flow Diagram*, and *Official Microsoft Learn & Vendor Documentation References*.
- **Synchronized Changelogs & History:** Updated all 6 `CHANGELOG.md` files to `v2.3.79` and archived `v2.3.78` into each module's `history/` folder.

## [2.3.78] - 2026-11-30

### Fixed, Standardized & Bundled
- **Fixed Event Viewer `ParseException` (`Unexpected token 'Title'` at line 1975):** Moved `try { $wh.Date.ToString(...) } catch { ... }` out of the `[PSCustomObject]@{ ... }` hashtable literal in `Invoke-EventViewerDiagnostics.cmd` and `-Compat.cmd` (PowerShell 5.1 does not allow bare `try/catch` expressions as hashtable values). Added automated static hashtable-expression checks across all scripts.
- **Standardized `components/` Folder Layout Across All Modules:**
  - Split `disk-health/Invoke-SafeDiskHealthCheck.cmd` into 6 modular components under `disk-health/components/` (`Check-PhysicalDisks.ps1`, `Check-StorageReliability.ps1`, `Check-VolumesDirtyBit.ps1`, `Check-BitLockerStatus.ps1`, `Check-StorageEvents.ps1`, `Invoke-OnlineChkdsk.ps1`).
  - Standardized `repair/scripts/` into `repair/components/` (`repair/components/lib/*.cmd` and `repair/components/steps/*.cmd`) with `repair/windows11_repair_modular.cmd` at the `repair/` root alongside `repair/windows11_repair.cmd`.
- **Auto Windows Terminal Handoff Added to `repair/windows11_repair.cmd`:** Updated `Invoke-TerminalSwitchPrompt` in `repair/windows11_repair.cmd` to auto-launch in Windows Terminal (`-w new`, `cmd.exe /c call`, maintaining elevation) while preserving its gold-standard core repair logic intact.
- **Applied All 6 Approved Microsoft Learn Audit Fixes:**
  - `secureboot/Update-SecureBoot.cmd`: Added UEFI `SetupMode != 0` hard gate, `HighConfidenceOptOut = 1` check, `MicrosoftUpdateManagedOptIn` telemetry, and `Win32_Battery` AC power warning before UEFI NVRAM writes.
  - `secureboot/Check-SecureBoot2023.cmd` & `Decode-SecureBootErrors.ps1`: Added `MicrosoftUpdateManagedOptIn` display.
  - `audit/Run-Sysprep.cmd` & `Check-OsAndAuditState.ps1`: Added `GeneralizationState` (`SysprepStatus`) telemetry and `Win32_Battery` AC power warning before Sysprep.
  - `disk-health/components/Invoke-OnlineChkdsk.ps1`: Added `FileSystem -eq 'NTFS'` check before invoking `chkdsk /scan` (NTFS-only per Microsoft Learn).
  - `repair/windows11_repair_modular.cmd`: Added key-flushed `ENTER` exit wait inside PowerShell `finally` *before* `Clear-RepairProgress` exits the No-Scroll alternate buffer.
  - `repair/components/lib/timed_prompts.cmd`: Added stale keyboard buffer flush (`while ([Console]::KeyAvailable)`) before `Read-TimedYesNo`, `Read-TimedIndex`, and `Wait-SkippableSeconds`.
- **Historical Build Archives Bundled Per Folder (`<module>/history/*.zip`):** Packaged every available historical build (`v2.3.52` through `v2.3.77`) as separate versioned `.zip` archives inside each module's `history/` directory.
- **Dedicated README-Template Technical PDF for Every Main Standalone Command (10 PDFs Total).**

## [2.3.77] - 2026-11-30

### Enhanced (Event Viewer AI Dossier, README-Template PDFs & Synced Changelogs)
- **Event Viewer AI Dossier & Inventory Expansion (`event-viewer-export/`):**
  - Added **ElevenForum (`elevenforum.com` / 11forums)** as an approved troubleshooting source alongside Microsoft Learn, Microsoft Support, Windows Hardware Dev Center, and OEM vendor documentation.
  - Added strict **OEM & WHQL-Only Driver Verification Policy** to `[AI_INSTRUCTIONS]`: directs the AI to verify every driver and software version against its official source, use the **PC/hardware manufacturer's official website** (matching Manufacturer/Model/SKU in `SECTION 1`) instead of generic drivers, and enforce **WHQL-signed drivers only**.
  - Expanded `SECTION 1` with System SKU, CPU (`Win32_Processor`), and GPU(s) (`Win32_VideoController` + DriverVersion) alongside Manufacturer, Model, BIOS, and full Windows 11 Build + UBR.
  - Expanded `SECTION 5E` to include **every installed Windows Update** (all `Get-HotFix` KBs with no 15-row cap + Windows Update Agent `Microsoft.Update.Session` installed history).
  - Added **`SECTION 5H` (Driver Store via `pnputil /enum-drivers` + `driver_store.csv`)**, **`SECTION 5I` (Hardware Identified & Signed Driver Versions via `Win32_PnPSignedDriver` + `hardware_signed_drivers.csv`)**, and **`SECTION 5J` (All Installed Programs via HKLM/WOW6432Node/HKCU `Uninstall` registry keys + `installed_programs.csv`, avoiding `Win32_Product`)**.
- **README-Template Technical PDFs (10 PDFs):** Upgraded all per-script and master Technical PDFs to follow the GitHub `README.md` template (Overview, Folder Structure, Key Features, Step-by-Step Instructions, Switches & Exit Codes, High-Level Flow, and clickable **Official Sources & References**).
- **Changelogs Synchronized Across All 6 Modules:** Synchronized `repair/CHANGELOG.md`, `repair/doc/CHANGELOG.md`, `event-viewer-export/doc/CHANGELOG.md`, `audit/doc/CHANGELOG.md`, `secureboot/doc/CHANGELOG.md`, and `disk-health/doc/CHANGELOG.md` to `v2.3.77`.
- **No Unapproved `.cmd` Changes:** Deep-audited all 30 `.cmd` files against Microsoft Learn; held all non-Event-Viewer code changes for operator approval and kept `repair/windows11_repair.cmd` byte-for-byte untouched.

## [2.3.76] - 2026-11-30

### Fixed & Added
- **Fixed `Split-Path -LiteralPath -Parent` Crash (`AmbiguousParameterSet`) in PowerShell 5.1:** Replaced `Split-Path -LiteralPath $ScriptDir -Parent` with `[System.IO.Path]::GetDirectoryName(...)` across `disk-health/Invoke-SafeDiskHealthCheck.cmd` and all other non-baseline `.cmd`/`.ps1` files.
- **Included `disk-health/Invoke-SafeDiskHealthCheck.cmd` in the Unified Bundle:** Full 6-stage read-only storage & NTFS audit (PhysicalDisk Health, SMART Storage Reliability Counters, Volume Free Space & Win32_Volume NTFS Dirty Bit, BitLocker Status, 14-day Storage/WHEA Event Viewer errors, and non-destructive online `chkdsk /scan`) with signed `cmd.exe /c call` UAC elevation, auto Windows Terminal handoff, `shared/` Session Guards + Sleep Guard, and silent high-verbose debug logs.
- **Added Technical Documentation PDF:** `disk-health/doc/Invoke-SafeDiskHealthCheck_Technical_Doc.pdf`.

## [2.3.75] - 2026-11-30

### Security & Autopilot / Intune Safety Overhaul (`audit/`)
- **Audited Against Official Microsoft Learn Autopilot, Intune & Sysprep Documentation:**
  - **Audit-Mode Hard Gate (Exit Code 2):** Both `RUN-IMMEDIATELY-NO-INTERNET-AUDIT-MODE-START.cmd` and `Run-Sysprep.cmd` now verify `ImageState = IMAGE_STATE_SPECIALIZE_RESEAL_TO_AUDIT` / `AuditBoot` and abort immediately before making any registry or system changes if accidentally launched on a live desktop PC.
  - **Entra ID & Intune MDM Hard Gate:** Added `Get-EntraAndMdmEnrollmentState` (`dsregcmd /status` + `HKLM:\SOFTWARE\Microsoft\Enrollments`) to block Sysprep on Entra ID joined or Intune-enrolled devices (per Microsoft Learn, Sysprep does not remove MDM/Entra IDs).
  - **Single-PC Updates/Drivers -> Autopilot Pre-Provisioning Mode (`/oobe /shutdown`):** Updated `Run-Sysprep.cmd` to offer `[1] Reseal to OOBE ONLY (/oobe /shutdown)` as the recommended mode for installing Windows Updates & OEM drivers in Audit Mode before 5x Win key Autopilot Pre-provisioning and sealing (preserving drivers and avoiding `0x80073cf2`), alongside `[2] Generalize + OOBE (/generalize /oobe /shutdown)` strictly for golden image capture to other hardware.
  - **Pending Reboot & Active Servicing Hard Gate:** Added `Get-PendingRebootAndServicingState` (CBS/WU/`pending.xml` + active `dism`/`TiWorker`/`TrustedInstaller`) so Sysprep never runs mid-update.
  - **Zero Intune Policy Tattooing:** Upgraded `Remove-StoreAutoDownloadLock` to delete `AutoDownload`, remove the empty `WindowsStore` policy key if no other values exist, and verify removal; added `Get-AutopilotPreProvisionReadiness` to check Autopilot Edition, TPM 2.0 (`Win32_Tpm.SpecVersion`), extra local users, WSUS/WU/Telemetry policy tattoos, WinRE status, and close any open Sysprep GUI window before invoking CLI `sysprep.exe`.
- **Preserved `repair/windows11_repair.cmd` Untouched:** Verified byte-for-byte identical (`86,426` bytes) to the user's baseline.

## [2.3.74] - 2026-11-30

### Enhanced
- **Expanded Official-Sources-Only `[AI_INSTRUCTIONS]` in Event Viewer AI Dossier (`event-viewer-export/`):**
  - Upgraded `[AI_INSTRUCTIONS]` in both `Invoke-EventViewerDiagnostics.cmd` and `Invoke-EventViewerDiagnostics-Compat.cmd` to strictly enforce official primary sources only (`learn.microsoft.com`, `support.microsoft.com`, Windows Hardware Dev Center, and official OEM/chipset/GPU/storage vendor documentation), explicitly prohibiting unverified forum guesses, third-party cleaners/driver boosters, or undocumented registry hacks.
  - Added explicit cross-section triage workflow (Steps A–F), official correlation rules (e.g., Kernel-Power 41 BugCheckCode=0 vs. non-zero + Event 6008 / `volmgr` 46; historical Secure Boot 1801 vs. resolved `UEFICA2023Status=Updated` + Event 1808), and a mandatory detailed output format requiring per-error official definitions, differential diagnosis + read-only verification commands, step-by-step copy-pasteable Windows 11 PowerShell 5.1/7.x resolutions with safety caveats (BitLocker `-rc 2`, System Restore point before Driver Verifier), and post-fix verification criteria.
- **Preserved `repair/windows11_repair.cmd` Untouched:** Verified byte-for-byte identical (`86,426` bytes) to the user's baseline.

## [2.3.73] - 2026-11-30

### Fixed & Updated
- **Restored `repair/windows11_repair.cmd` Byte-for-Byte Untouched:** Reverted accidental `v2.3.72` modifications so `repair/windows11_repair.cmd` is byte-for-byte identical (`86,426` bytes, SHA256 `a86b0e7df0032325...`) to the user's verified baseline.
- **Completed Alignment of Separate `.cmd` Sub-Components (`repair/scripts/`):**
  - Fixed `repair/scripts/steps/01_check_admin_dir.cmd`: restored proper `$script:UnsafeDir = $true` detection, interactive `Read-TimedYesNo` confirmation, log redirection to `%SystemRoot%\Logs`, and signed `cmd.exe /c call` UAC fallback.
  - Fixed `repair/scripts/steps/05_discover_media.cmd`: added full Windows 10/11 edition regex matching (`CoreSingleLanguage`, `ProfessionalWorkstation`, `EnterpriseS`, `IoTEnterpriseS`, etc.) and shared enablement-package servicing branch matching (`18362-18363`, `19041-19045`, `22621-22631`) matching `windows11_repair.cmd`.
- **Dedicated Technical PDF for Every Main Standalone Script (9 PDFs Total):**
  - Added dedicated `event-viewer-export/doc/Invoke-EventViewerDiagnostics-Compat_Technical_Doc.pdf` and updated all 8 per-script PDFs + master `Toolkit_Architecture_Flow_Summary.pdf` with Summary, Technical Instructions (Prerequisites, Switches, Outputs/Logs, Exit Codes), and High-Level Flow.

## [2.3.72] - 2026-11-30

### Overhauled & Unified (Complete Deep Audit)
- **Unified Shared Sub-Components (`shared/`):**
  - Created `shared/Toolkit-Common.ps1`, `shared/Toolkit-DebugLog.ps1`, and `shared/Toolkit-SessionGuards.ps1` as the canonical shared core for all 4 modules (with local fallback preserved for single-folder portability).
- **Zero Terminal Logging + High-Verbose File Debug Logging Across All Modules:**
  - Removed `[LOG]`, `[Watchdog]`, `[Console]`, and session-log-path clutter from terminal output across `repair/`, `event-viewer-export/`, `audit/`, and `secureboot/`.
  - Every script silently writes a high-verbosity UTF-8 No-BOM debug log (`*_Debug_<COMPUTER>_<STAMP>.log` with full environment header, step traces, registry/CIM reads, and exit codes) plus `Start-Transcript` (`*_Transcript_<COMPUTER>_<STAMP>.log`) to disk by default (opt-out via `/NoLog`).
- **Complete Deep Audit & Fix of `repair/windows11_repair.cmd` & `repair/scripts/`:**
  - Applied all 13 deep-audit fixes to `repair/windows11_repair.cmd`: WOW64 `Sysnative` guard, PS 7.x / 5.1 auto-detection, signed `cmd.exe /c call` UAC elevation (default Yes 60s, zero MOTW warning), Windows Terminal `-w new` `cmd.exe /c call` handoff (default Yes 15s), `/NoLog` & `/AllowScroll` flags, active `Enter-NoScrollBuffer` + `[SHIELD]` banner + 250 ms key-flushed `ENTER` exit pause, UTF-8 No-BOM notice/debug logs, and `[AllowEmptyString()]` on `Write-Log`/`Write-LogOnly`.
  - Aligned `repair/scripts/steps/02_os_info.cmd` (`ReleaseId` fallback, `OsBuildInt`/`OsFamily`), `07_check_wsus_ncsi.cmd` (dual NCSI fallback), and `08_check_power_disk.cmd` (`Invoke-DismImageOp -Operation 'StartComponentCleanup'` + real `Read-TimedYesNo` prompts).
- **Dedicated Per-Script Technical Documentation PDFs:**
  - Generated 8 technical PDF documents with high-level execution flows—one master architecture PDF plus one dedicated technical PDF for every executable script across all 4 modules.

## [2.3.71] - 2026-11-30

### Fixed
- **Eliminated "Open File - Security Warning" on UAC Elevation Across All 7 Non-Baseline Launchers:**
  - Matched `repair/windows11_repair.cmd`'s elevation mechanism by launching Microsoft-signed `C:\Windows\System32\cmd.exe` (`-FilePath $cmdExe -ArgumentList ('/c call ' + [char]34 + $env:SCRIPT_PATH + [char]34 + ...) -Verb RunAs`) instead of passing the downloaded `.cmd` file directly as `FilePath` (which triggered Windows Mark of the Web / `Zone.Identifier` "The publisher could not be verified" warnings).
  - Forwarded `/AllowScroll` through UAC elevation on `repair/scripts/`, `audit/`, and `secureboot/` launchers as well.
  - Preserved `repair/windows11_repair.cmd` byte-for-byte untouched.

## [2.3.70] - 2026-11-30

### Fixed & Overhauled (Deep-Level Audit Against Official Microsoft Documentation)
- **Preserved `repair/windows11_repair.cmd` Untouched:** Restored the user's verified `repair/windows11_repair.cmd` baseline byte-for-byte with zero modifications.
- **Overhauled Modular `repair/scripts/` Components to Match Baseline:**
  - Added `Invoke-DismImageOp` (`Repair-WindowsImage` -> `dism.exe` fallback), `Get-WindowsImageCompat` (`Get-WindowsImage` -> `dism.exe /Get-WimInfo` fallback), and `Get-ServiceStartTypeCompat` (Registry/CIM fallback) to `repair/scripts/lib/dism_errors.cmd`.
  - Upgraded `repair/scripts/lib/reboot_bitlocker.cmd` with `Win32_EncryptableVolume (CIM)` and `manage-bde.exe` BitLocker pre-boot PIN fallbacks.
  - Removed all leftover hardcoded `$ans = 'Y'` auto-mode artifacts across `repair/scripts/steps/*.cmd` (`01`, `03`, `04`, `05`, `07`, `08`, `09`), restoring interactive `Read-TimedYesNo` prompts and `Get-WindowsImageCompat` / `Invoke-DismImageOp` / `Get-ServiceStartTypeCompat` calls.
- **Fixed Event Viewer 0-Events & Missing Companion Digest Bugs (`event-viewer-export/`):**
  - **Root cause of `High-Signal Events Kept: 0` when `Total Raw Triaged Events: 103`:** In PowerShell 5.1 under `Set-StrictMode -Version 2.0`, `$null -ne $triage.Events` on a `List[object]` threw `Argument types do not match` inside `try/catch`, silently returning `@()`. Replaced with `[object]::ReferenceEquals(..., $null)` and direct `foreach` iteration so all triaged events are processed, noise-filtered, tagged with bracketed priority (`[CRITICAL-P0]`, `[HIGH-P1]`, `[MEDIUM-P2]`, `[LOW-P3]`), sorted, and written to `SECTION 3` & `SECTION 4`.
  - **Root cause of empty `5A`/`5B`/`5D`/`5F` companion sections:** Corrected all 4 mismatched filenames in the AI Dossier builder to match `Export-CompanionDiagnostics` (`storage_reliability_counters.csv`, `pnp_device_errors.csv`, `crash_dump_inventory.csv`, `secure_boot_servicing.csv`), and filtered benign `DummyPath-2BA51B78` / `DismInitializeInternal` API probe lines from `5G` DISM highlights so only real DISM/CBS errors appear.

## [2.3.69] - 2026-11-30

### Fixed & Upgraded
- **Repair Module Rebuilt from Verified Baseline (`repair/`):**
  - Rebuilt `repair/windows11_repair.cmd` directly from the verified Windows 10/11 baseline (`Invoke-DismImageOp`, `Get-WindowsImageCompat`, `Get-ServiceStartTypeCompat`, `Invoke-ScheduledReboot` with CIM + `manage-bde` BitLocker fallback, shared enablement-package branch detection, dual NCSI fallback, UTF-8 No-BOM notices, `[SHIELD]` Session Guards with No-Scroll + QuickEdit + SleepGuard, and verbose debug transcripts) and fixed the stray `try {` / `} } finally {` syntax error in `repair/scripts/windows11_repair.cmd`.
- **Secure Boot & Audit Exit-Too-Quickly + Color Coding (`secureboot/`, `audit/`):**
  - Replaced single-keypress `ReadKey` (which consumed buffered keys and immediately wiped the alternate No-Scroll buffer) with a 250 ms buffer-flush + explicit `ENTER` / `ESC` wait across all 4 modules so output stays visible until you press Enter.
  - Restored full color-coded section headers and pass/warn/fail status lines in `Check-SecureBoot2023.cmd` (Cyan headers, Green `[PASS]`/`True`/`Updated`/`0x00000000`, Yellow `[WARN]`/`NotStarted`, Red `[FAIL]`/`[ERROR]`, DarkCyan `[SHIELD]`/`[LOG]`).
- **Event Viewer Noise Filter, Bracketed Importance Sorting & `AI_INSTRUCTIONS` (`event-viewer-export/`):**
  - Added `Test-IsBenignAiNoise` to suppress benign Windows 11 chatter (DCOM 10016, DeviceSetupManager 131/200/201/202, SCM 7036, EventLog 6005/6006/6013, Kernel-General 16, Security-SPP 16384/16394, WUClient 19/43/44, UserModePowerService 12, Winlogon 7001/7002, Time-Service 129/134) from the AI report while preserving raw records in `.evtx` and CSV.
  - Added `Get-AiEventImportance` wrapping every included event in bracketed priority tags (`[CRITICAL-P0]`, `[HIGH-P1]`, `[MEDIUM-P2]`, `[LOW-P3]`) and sorting both `SECTION 3` (Deduplicated Noteworthy Events) and `SECTION 4` (Timeline) by importance rank first.
  - Expanded `[AI_INSTRUCTIONS]` at the top of `AI_Noteworthy_Events_Report.txt` with step-by-step triage and correlation guidance across `SECTION 0`–`SECTION 5`.

## [2.3.68] - 2026-11-30

### Added
- **All-in-One AI Diagnostic Dossier (`event-viewer-export/`):** Upgraded `AI_Noteworthy_Events_Report.txt` (single bundled file + single sidecar `AI_Noteworthy_Events_Report_<COMPUTER>_<STAMP>.txt` opened in Notepad) so an AI has everything needed to diagnose the system from one text file:
  - Expanded 8-signal **System Health Scorecard** (`SECTION 0`: Hardware/WHEA, Crashes/Dumps, Disk & Storage, PnP/Drivers, App Crashes/Hangs, Updates/Pending Reboots, Secure Boot 2023/TPM, BitLocker) and ranked **Top Root-Cause Suspects**.
  - Full **System Context** (`SECTION 1`, including Manufacturer/Model, BIOS, OS/Build, PowerShell 5.1/7.x Edition, Pending Reboots, and BitLocker status via `manage-bde`).
  - **Executive Event Counts & Top Error Providers** (`SECTION 2`), **Deduplicated Noteworthy Events** (`SECTION 3`), and **Recent Timeline** (`SECTION 4`).
  - New **Companion Diagnostics Digest** (`SECTION 5`) inlining actual Storage Reliability Counters, PnP Devices in Error/Degraded state, Reliability Records, Crash Dump Inventory, Installed Hotfixes, Secure Boot 2023 & WinRE status, and CBS `[SR]` / DISM error highlights.
- **PowerShell 5.1 & 7.x Compatibility:** Replaced `.Contains()` dictionary calls with PS 5.1/7.x-safe `@($statsMap.Keys) -contains`, used `UTF8Encoding($false)` (no BOM), and used native `Get-CimInstance` + `manage-bde.exe` so the toolkit runs cleanly in both Windows PowerShell 5.1 and PowerShell 7.x.

## [2.3.67] - 2026-11-30

### Fixed
- **Repair Script `$imgs` Typo & Notice Log UTF-8 BOM (`repair/`):**
  - Fixed `The variable '$imgs' cannot be retrieved because it has not been set` in `repair/windows11_repair.cmd` (L1128) and `repair/scripts/steps/05_discover_media.cmd` (L93) by correcting `$imgs` to `$images`.
  - Switched `Show-RepairNotice` (`repair/windows11_repair.cmd` and `repair/scripts/lib/notice_dialog.cmd`) to write UTF-8 without BOM (`UTF8Encoding($false)`) so `cmd.exe /c type` no longer displays `∩╗┐` garbage characters.
- **Secure Boot & Audit `Write-ToolkitLog` Empty-String Crash (`audit/`, `secureboot/`):**
  - Added `[AllowEmptyString()]` to `$Message` in `Write-ToolkitLog.ps1` (and `Write-Log`/`Write-LogOnly` in `repair/`), resolving `Cannot bind argument to parameter 'Message' because it is an empty string`.
- **Silenced Noisy `Import-Module` Console Spam & Unified Verbose Debug Transcripts (All 4 Modules):**
  - Replaced global `$VerbosePreference = 'Continue'` (which flooded the console with `VERBOSE: Importing function 'Enable-BitLocker'` and unapproved-verb warnings) with `$VerbosePreference = 'SilentlyContinue'` plus `-DisableNameChecking -Verbose:$false -WarningAction SilentlyContinue` on all `Import-Module` calls.
  - Unified `Start-Transcript` / `Stop-Transcript` verbose debug logging across all 4 modules (`audit/`, `secureboot/`, `repair/`, `event-viewer-export/`) by default (with `/NoLog` opt-out).
- **Unified Session Guards (No-Scroll Buffer, QuickEdit Anti-Pause, Sleep Guard & Shield Status) Across All 4 Modules:**
  - Enabled the Windows Terminal alternate no-scroll screen buffer (`ESC[?1049h`, opt-out via `/AllowScroll`) in `Enter-SessionGuards` / `Enter-RepairSessionGuards` across all 4 modules, with a `[SHIELD] Session Guards: Host=Windows Terminal (Shield Active) | QuickEdit=OFF (Anti-Pause) | SleepGuard=ON | NoScroll=ON` status banner and clean single-keypress pause before `ESC[?1049l` restoration.

## [2.3.66] - 2026-11-30

### Fixed
- **Windows Terminal Relaunch Quoting Bug (Paths with Spaces / Parentheses):** Fixed `cmd.exe /c ""%SCRIPT_PATH%" %WT_EXTRA%"` across all 8 top-level `.cmd` launchers (`event-viewer-export/`, `repair/`, `audit/`, `secureboot/`). Windows Terminal's `CommandLineToArgvW` collapsed `""` into an empty quote, leaving `%SCRIPT_PATH%` unquoted and causing `'C:\Users\...\Windows11-Toolkit-...' is not recognized as an internal or external command` whenever the extracted folder path contained spaces (such as `(1)`). Switched to `cmd.exe /c call "%SCRIPT_PATH%" %WT_EXTRA%` so paths with spaces and parentheses execute cleanly.

## [2.3.65] - 2026-11-29

### Fixed
- **Removed Remaining Auto-Mode / Everyday-Help Artifacts Across All 4 Modules:**
  - **`repair/scripts/lib/timed_prompts.cmd`:** Removed stray `Stop-DefaultToolkitLogging` and `Restore-ToolkitSleepGuard` calls injected inside `Read-TimedYesNo`'s `finally` block (which prematurely terminated logging and sleep guard after any prompt).
  - **`event-viewer-export/components/*.ps1`:** Stripped ~240 lines of duplicated auto-mode boilerplate (`Get-EventImportanceRating`, `Test-IsBenignEventNoise`, `Write-AiDetailedRatedReport`, `Show-TerminalOnlyErrorTranslations`, `ToolkitSleepGuard`, and duplicate `Restore-ToolkitSleepGuard` definitions) from all 8 component files.
  - **`event-viewer-export/Invoke-EventViewerDiagnostics*.cmd`:** Removed injected `ToolkitSleepGuard` / `Enable-ToolkitSleepGuard` (handled natively by `Session-Guards`) and removed unused `/AllowPS7` UAC argument emission.
  - **`repair/windows11_repair.cmd` & `repair/scripts/windows11_repair.cmd`:** Stripped injected `Start-DefaultToolkitLogging` / `Invoke-AutoFocusWindowsTerminal` / `ToolkitSleepGuard` boilerplate on top of native `Initialize-SessionLog` / `Enable-SleepGuard`.
  - **All Non-EventViewer Launchers (`repair/`, `audit/`, `secureboot/`):** Replaced leaked `EVD_*` / `NO_SCROLL` environment variables with clean `TOOLKIT_*` variables and removed `/AllowPS7` from UAC elevation commands so it never leaks into `WRAP_ARGS`.
- **Official Microsoft 2026 Secure Boot 2023 Documentation Alignment (`secureboot/`):**
  - Updated `AvailableUpdates` staging bitmask from `0x40` (DB-only) to `0x5944` (full 2023 DB + KEK + 2023-signed Boot Manager deployment per Microsoft Secure Boot servicing guidance).
  - Updated BitLocker PCR7 suspension from `manage-bde -protectors -disable -rc 0` (indefinite) to `-rc 2` (2 reboot cycles per Microsoft guidance).
  - Added `UEFICA2023ErrorEvent` diagnostics alongside `UEFICA2023Status` and `UEFICA2023Error`.

## [2.3.64] - 2026-11-29

### Fixed
- **StrictMode `.Count` Crash in Event Viewer (`Invoke-EventViewerDiagnostics.cmd`, `-Compat.cmd`):** Fixed `The property 'Count' cannot be found on this object` at `if ($evList.Count -eq 0)` caused by PowerShell 5.1 unwrapping `@()`/`PSCustomObject` from a `try/catch` expression under `Set-StrictMode -Version 2.0`. Wrapped `$evList`, `$groupedEvs`, and `$grpItems` in explicit `[object[]]@(...)` arrays.
- **Verbose Logging Output Enabled Across All 4 Modules:** Restored `$VerbosePreference = 'Continue'`, set default `TOOLKIT_NO_LOG=0` and `EVD_NO_LOG=0` (preserving `/NoLog` opt-out), and re-enabled `Start-Transcript` in `event-viewer-export/components/Common-Helpers.ps1`, `repair/windows11_repair.cmd`, and `repair/scripts/lib/logging.cmd`.

## [2.3.63] - 2026-11-29

### Fixed
- **Deep Audit & Full Module Standardization (`v2.3.63`):**
  - **`event-viewer-export/`:** Eliminated duplicate summary text/log exports (`diagnostics_summary.txt`, `EventViewerDiagnostics_Summary_*.log`, `AI_Summary_*.txt`) and undefined `$aiSumLines` strict-mode crash. `Invoke-EventViewerDiagnostics.cmd` and `Invoke-EventViewerDiagnostics-Compat.cmd` now output **one** unified AI-ready report (`AI_Noteworthy_Events_Report.txt` inside the diagnostic ZIP + one sidecar `AI_Noteworthy_Events_Report_<COMPUTER>_<STAMP>.txt` beside the ZIP, auto-opened in Notepad when interactive) containing the System Health Scorecard, Top Root-Cause Suspects, System Context, Executive/Triage Counts, Deduplicated Noteworthy Events, and Recent Timeline.
  - **`repair/`:** Removed stray duplicate `try {` in `repair/windows11_repair.cmd`, fixed invalid `Write-Host -WindowStyle Normal` and `-NoNewWindow -WindowStyle Normal` / missing backtick `Start-Process` calls, standardized top-level `.cmd` headers to match Event Viewer's `choice.exe` UAC (`Defaults to Yes in 60s`) + Windows Terminal (`Defaults to Yes in 15s`) prompts, and stripped corrupted line-1 `$VerbosePreference` + bogus `try/finally` wrappers from all 21 `repair/scripts/lib/*.cmd` and `repair/scripts/steps/*.cmd` modules.
  - **`audit/` & `secureboot/`:** Rebuilt all 4 truncated `.cmd` orchestrators (`RUN-IMMEDIATELY-NO-INTERNET-AUDIT-MODE-START.cmd`, `Run-Sysprep.cmd`, `Check-SecureBoot2023.cmd`, `Update-SecureBoot.cmd`) with Event Viewer-parity UAC + Windows Terminal prompts, `Enter-RepairSessionGuards` / `Exit-RepairSessionGuards` in `try/catch/finally`, and full calls into their `components/*.ps1` modules; stripped ~197 lines of duplicated boilerplate from all 16 `components/*.ps1` files.
  - **Changelogs:** Restored all historic `## [2.3.xx]` headings that had been overwritten by global version regexes and recorded every version from `2.3.39` through `2.3.63`.

## [2.3.62] - 2026-11-29

### Fixed
- Replaced `.PSObject.Properties['Events']` / `['Stats']` boolean-chain evaluation in `Invoke-EventViewerDiagnostics.cmd` and `-Compat.cmd` with direct `$null -ne` checks inside `try/catch` to resolve `Argument types do not match` under PowerShell 5.1 strict mode.

## [2.3.61] - 2026-11-29

### Fixed
- Replaced implicit collection-to-boolean checks on `$triage.Events` and `$triage.Stats` with explicit `$null -ne` comparisons in `event-viewer-export/`.

## [2.3.60] - 2026-11-29

### Fixed
- Removed duplicate `} catch { }` line in `Invoke-EventViewerDiagnostics.cmd` and `-Compat.cmd` that broke outer `try/catch/finally` nesting (`ParseException`).

## [2.3.59] - 2026-11-29

### Fixed
- Removed standalone `Export-EventViewer-For-AI.cmd` and replaced undefined `Get-Prop` calls in `Invoke-EventViewerDiagnostics.cmd` and `-Compat.cmd` with `.PSObject.Properties` checks.

## [2.3.58] - 2026-11-29

### Changed
- Added automatic Notepad launch for the exported AI summary file in `Invoke-EventViewerDiagnostics.cmd` and `-Compat.cmd`.

## [2.3.57] - 2026-11-29

### Added
- Added paste-ready `AI_Summary_<COMPUTER>_<STAMP>.txt` export and console printing to `Invoke-EventViewerDiagnostics.cmd` and `-Compat.cmd`.

## [2.3.56] - 2026-11-29

### Fixed
- Fixed `Set-StrictMode -Version 2.0` property lookup (`$triage.Events` instead of non-existent `$triage.Rows`) in `Noteworthy_Events_For_AI` report generation.

## [2.3.55] - 2026-11-29

### Added
- Added `Noteworthy_Events_For_AI.txt` staging and sidecar export to `Invoke-EventViewerDiagnostics.cmd` and `-Compat.cmd`.

## [2.3.54] - 2026-11-29

### Changed
- Added standalone summary log export alongside `diagnostics_summary.txt` in `event-viewer-export/`.

## [2.3.53] - 2026-11-29

### Added
- Temporarily added standalone `Export-EventViewer-For-AI.cmd` (later integrated directly into `Invoke-EventViewerDiagnostics.cmd` and removed in `v2.3.59`).

## [2.3.52] - 2026-11-29

### Changed
- Printed `diagnostics_summary.txt` lines to the console during `Invoke-EventViewerDiagnostics.cmd` runs.

## [2.3.51] - 2026-11-29

### Fixed
- Preserved `event-viewer-export/` byte-for-byte identical to `v2.3.38` while retaining `v2.3.50` fixes in `repair/`, `audit/`, and `secureboot/`.

## [2.3.50] - 2026-11-29

### Fixed
- Attempted repair of `try/finally` block balance in `repair/windows11_repair.cmd` (superseded by clean single `try/catch/finally` fix in `v2.3.63`).

## [2.3.49] - 2026-11-29

### Fixed
- Restored `function 'Y' {` back to `function Read-TimedYesNo {` in `repair/windows11_repair.cmd` and balanced `try/finally` braces.

## [2.3.48] - 2026-11-29

### Changed
- Applied `Invoke-EventViewerDiagnostics.cmd` UAC elevation (`choice.exe /D Y`) and Windows Terminal prompt blocks to non-EventViewer top-level `.cmd` launchers.

## [2.3.47] - 2026-11-29

### Fixed
- Reverted `v2.3.42`–`v2.3.46` `-EncodedCommand` wrapper changes to restore Windows Terminal handoff from `v2.3.38`.

## [2.3.46] - 2026-11-29

### Fixed
- Switched UAC elevation and payload execution to `-EncodedCommand` to avoid `Missing closing ')' in subexpression` parser errors.

## [2.3.39] - [2.3.45] - 2026-11-29

### Changed
- Iterative UAC elevation, `-Command` escaping, and brace-balancing attempts across `repair/`, `audit/`, and `secureboot/` while keeping `event-viewer-export/` frozen at `v2.3.38`.

## [2.3.38] - 2026-11-29

### Changed
- Disabled script/toolkit file logging by default across all scripts (`v2.3.38`) while keeping Windows Event Viewer collection intact, repaired launch/continuation lines across modules (`secureboot/`, `audit/`, `repair/`, `event-viewer-export/`), kept UAC default set to `Yes`, and kept `[1]` as Verbose Triage.

## [2.3.37] - 2026-11-29

### Fixed
- Enabled verbose logging by default across all scripts and components (`$VerbosePreference = 'Continue'` and default logging enabled), removed the out-of-scope `$exportedEvents` call in `Invoke-NativeCommand` that caused the error at `$glRes = Invoke-NativeCommand ...`, and kept UAC default set to `Yes` (`v2.3.37`).

## [2.3.36] - 2026-11-29

### Changed
- Set `[1]` to Verbose Triage (`Level 3`), `[2]` to Medium Triage (`Level 2`), and `[3]` to Summary Only (`Level 1`) in `event-viewer-export/` (`v2.3.36`) and kept UAC default set to `Yes` across scripts.

## [2.3.34] - 2026-11-29

### Fixed
- Fixed `$imp` (`The variable '$imp' cannot be retrieved because it has not been set`) in `Add-TriagedEvent` across `event-viewer-export/` (`v2.3.34`) by computing `$imp = Get-EventImportanceRating ...` outside the `[PSCustomObject]@{ ... }` literal.

## [2.3.33] - 2026-11-29

### Fixed
- Set UAC elevation default to `Yes` (`Y`) across all scripts and components (including `$ans = 'Y'` in `repair/windows11_repair.cmd`) and confirmed `[1]` is Verbose / Most Detailed (Level 3), `[2]` is Medium (Level 2), and `[3]` is Light (Level 1) in `event-viewer-export/` (`v2.3.33`).

## [2.3.32] - 2026-11-29

### Fixed
- Restored clean execution across `event-viewer-export/`, `secureboot/`, `audit/`, and `repair/` (`v2.3.32`): set Option 1 = Verbose / Most Detailed, Option 2 = Medium, Option 3 = Light; set UAC default to `Yes` (`Y`); included all exported diagnostic artifacts in `AI_Detailed_Rated_Events.txt` with importance ratings and noise filtering; and kept terminal-only error translations out of exports.

# Changelog

All notable changes to the Windows 11 UEFI Secure Boot 2023 Audit & Enrollment toolset are documented in this file.

## [2.3.19] - 2026-11-29

### Fixed
- Reverted `event-viewer-export/` terminal launch/prompt behavior back to the `v2.3.11` terminal-prompt model so Event Viewer runs cleanly without broken `param` / `$script:WtAutoLaunched` injection.
- Kept non-reverted features from `v2.3.12`–`v2.3.18`: (1) logging enabled by default across scripts/components (with `/NoLog` opt-out), (2) terminal-only common error translations in Event Viewer (`Write-Host` only, excluded from CSV/summary/ZIP exports), (3) `try/finally` sleep-guard restoration on exit/cancel/error, (4) `Set-StrictMode -Version 2.0` and zero `reagentc /getrecoverysettings` Wi-Fi password queries, (5) disabled `UnsafeDir` user-directory blocking/log redirection and guarded against duplicate Windows Terminal switches, and (6) safe `$lvlChoice` / `$winChoice` scalar unwrapping.

## [2.3.18] - 2026-11-29

### Fixed
- Applied the `v2.3.17` launch/elevation fix across every `.cmd` script in the toolkit so none inherit the `v2.3.12` early-launch/elevation bug: resolves `$ScriptPath` and `$ScriptDir` cleanly first, launches Windows Terminal once into focus (`-WindowStyle Normal` + `/NoWT`) with fallback if `wt.exe` is unavailable, and preserves `RunAs` UAC elevation.

## [2.3.17] - 2026-11-29

### Fixed
- Rebuilt `Check-SecureBoot2023.cmd` and standalone polyglot `.cmd` launchers on a clean, deterministic `#===PS1_START===` + `[ScriptBlock]::Create(...)` bootstrapper with safe `$ScriptPath` resolution, single-launch Windows Terminal handoff, automatic `RunAs` UAC elevation, color-coded status output, default logging, and `try/finally` sleep-guard restoration.

## [2.3.16] - 2026-11-29

### Fixed
- Fixed `Check-SecureBoot2023.cmd` and polyglot scripts crashing or exiting early on launch: resolved script path safely before `Invoke-AutoFocusWindowsTerminal` runs, restored automatic `RunAs` UAC elevation in `Invoke-ElevateIfNeeded`, and added fallback handling if Windows Terminal launch fails.

## [2.3.15] - 2026-11-29

### Changed
- Packaged release `v2.3.15` across all toolkit modules (`repair/`, `event-viewer-export/`, `audit/`, and `secureboot/`) preserving PS 5.1 / 7.x polyglots, `Set-StrictMode -Version 2.0`, guaranteed `try/finally` sleep/QuickEdit guard restoration, focused Windows Terminal launch, default logging, and terminal-only error translations.

## [2.3.14] - 2026-11-29

### Added
- Added terminal-only translations for common Windows, Event Log, DISM/CBS, and Windows Update error codes (`Get-TerminalErrorTranslation` / `Show-TerminalErrorTranslations`) printed via `Write-Host` in the terminal only and deliberately excluded from CSV exports, summary files, and diagnostic ZIP bundles.

## [2.3.13] - 2026-11-29

### Added
- Enabled logging by default (`Start-DefaultToolkitLogging`, `Write-DefaultToolkitLog`, and `Stop-DefaultToolkitLogging` with automatic log + transcript creation) across all standalone scripts, modular `scripts/lib/` and `scripts/steps/` files, and `components/*.ps1` modules while keeping `/NoLog` opt-out supported.

## [2.3.12] - 2026-11-29

### Changed
- Automatically launches Windows Terminal into focus (`-w 0` / `-WindowStyle Normal`, single launch per session) without backgrounding and removed interactive Yes/No prompts across all scripts and components.

## [2.3.11] - 2026-11-29

### Changed
- Standardized all standalone `.cmd` scripts, modular `scripts/lib/*.cmd` and `scripts/steps/*.cmd` files, and `components/*.ps1` modules on the PS 5.1 / 7.x polyglot pattern with `Set-StrictMode -Version 2.0` and guaranteed `try/finally` anti-sleep restoration (`Restore-ToolkitSleepGuard` / `SetThreadExecutionState ES_CONTINUOUS`) even on cancel or error.

## [2.3.10] - 2026-11-29

### Fixed
- Disabled user-writable directory write-protection/blocking in the bundled `repair/` scripts so running from user profile directories works without `UnsafeDir` prompts or log redirection, and prevented duplicate Windows Terminal switches during execution.

## [2.3.9] - 2026-11-29

### Added
- Bundled `windows11_repair_v1.10.1.zip` under `repair/` in the unified toolkit archive and synchronized version metadata to `v2.3.9`.

## [2.3.8] - 2026-11-29

### Fixed
- Restored `Green` / `Yellow` / `Red` / `Cyan` status colors in `Check-SecureBoot2023.cmd` and `Update-SecureBoot.cmd` by adding a `-Color` parameter to `Write-Log`.

## [2.3.7] - 2026-11-29

### Fixed
- Audited and verified all standalone `.cmd` scripts and `components/*.ps1` modules for `Set-StrictMode -Version 2.0` safety, pure-ASCII CRLF formatting, zero parenthesized `%ERRORLEVEL%` bugs, no `Write-Progress` blue box overlay, and zero WinRE Wi-Fi password queries.

## [2.3.6] - 2026-11-29

### Fixed
- Unwrapped array output from `Read-TimedChoice` before casting `$script:DetailLevel` to `[int]` and switching `$winChoice`, fixing `Cannot convert the "System.Object[]" value of type "System.Object[]" to type "System.Int32"`.

## [2.3.5] - 2026-11-29

### Fixed
- Suppressed the full-width `Write-Progress` blue box overlay (`$global:ProgressPreference = 'SilentlyContinue'`) so progress updates cleanly via the console window title and Windows Terminal `OSC 9;4` taskbar bar without covering output lines.

## [2.3.4] - 2026-11-29

### Fixed
- Rebuilt `Check-SecureBoot2023.cmd`, `Update-SecureBoot.cmd`, `RUN-IMMEDIATELY-NO-INTERNET-AUDIT-MODE-START.cmd`, and `Run-Sysprep.cmd` with the exact `windows11_repair.cmd` polyglot loader (`#===PS1_START===` + `[ScriptBlock]::Create(...)`) and PowerShell-side UAC elevation, eliminating `cmd.exe` quote-splitting errors.

## [2.3.2] - 2026-11-29

### Fixed
- Replaced inline UAC `Start-Process` command string with a short-lived ASCII script in `%TEMP%` (cleaned up in `finally`) so `cmd.exe` never splits `powershell.exe` arguments on spaces or quotes during elevation.

## [2.3.1] - 2026-11-29

### Fixed
- Simplified the `cmd.exe` User Account Control (UAC) elevation command line so `cmd.exe` never splits or mis-parses quotes around `powershell.exe` or `Set-StrictMode`.

## [2.3.0] - 2026-11-29

### Fixed
- Fixed `Check-SecureBoot2023.cmd` and `Update-SecureBoot.cmd` inline PowerShell quoting/parentheses so `powershell.exe` parses and executes cleanly without `MissingEndParenthesisInExpression` or `is not recognized` errors, and synchronized release to `v2.3.0`.

## [2.2.6] - 2026-11-29

### Added
- Adopted Windows 11 Repair guard logic (`Win32ConsoleGuard` / `Win32SleepGuard` QuickEdit anti-pause & sleep guard, `Write-Progress` + window title + `OSC 9;4` progress bar, and `/NoScroll` alternate screen buffer lock) across `Check-SecureBoot2023.cmd`, `Update-SecureBoot.cmd`, and `components/Repair-ConsoleProgress.ps1`.

## [2.2.5] - 2026-11-29

### Added
- Added post-elevation Windows Terminal (`wt.exe`) handoff prompt (15-second timeout, defaulting to `Yes`) to `Check-SecureBoot2023.cmd` and `Update-SecureBoot.cmd`, preserving `/NoWT`, `/ForcePS5`, and `/NoLog` across elevation and relaunch.

## [2.2.4] - 2026-11-29

### Fixed
- Fixed `cmd.exe` parse-time `%ERRORLEVEL%` expansion inside parenthesized `if` blocks during User Account Control (UAC) elevation (`Check-SecureBoot2023.cmd`, `Update-SecureBoot.cmd`) and BitLocker suspension (`Update-SecureBoot.cmd`) so pressing `Y` reliably triggers elevation and suspension.

## [2.2.3] - 2026-11-29

### Added
- Enabled timestamped session logging by default (`logs\Check-SecureBoot2023_<timestamp>.log` and `logs\Update-SecureBoot_<timestamp>.log` beside script, with fallback to `%PUBLIC%\Documents\Windows11-Toolkit-Logs` or `%TEMP%`).
- Added `/NoLog` opt-out switch (preserved across User Account Control (UAC) elevation) and `components/Write-ToolkitLog.ps1`.

## [2.2.2] - 2026-11-29

### Fixed
- Re-enabled `Set-StrictMode -Version 2.0` across `Check-SecureBoot2023.cmd`, `Update-SecureBoot.cmd`, and all `components/*.ps1` modules.
- Replaced unsafe direct `.PropertyName` access on uncreated Secure Boot registry values (`AvailableUpdates`, `HighConfidenceOptOut`, `UEFICA2023Status`, `UEFICA2023Error`) and `AntivirusProduct.displayName` with StrictMode 2.0-safe `Get-RegVal` / `PSObject.Properties[...]` helpers.

## [2.2.1] - 2026-11-29

### Changed
- Synchronized toolkit version to `v2.2.1` after Microsoft Learn compliance audit; retained PowerShell 7 -> 5.1 auto-detection, `/ForcePS5`, `manage-bde` BitLocker fallback, and `Set-StrictMode -Off`.

## [2.2.0] - 2026-11-29

### Added
- Automatic PowerShell 7 (`pwsh.exe`) detection with 64-bit Windows PowerShell 5.1 (`powershell.exe`) fallback and `/ForcePS5` Command-Line Interface (CLI) switch.
- Modular PowerShell component scripts under `components/`.
- Dedicated `doc/` folder and `CHANGELOG_COMMIT_ENTRY.txt` for manual Git commit history entry.

### Changed
- Disabled StrictMode (`Set-StrictMode -Off`) across both standalone `.cmd` scripts and all component modules.
- Standardized prompted User Account Control (UAC) elevation using `fltmc.exe` + `net session` fallback and clean `Start-Process -Verb RunAs` hashtable invocation.
