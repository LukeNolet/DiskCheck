# Windows 11 Safe Disk & Storage Health Audit (`v2.3.83`)

Non-destructive 6-stage Windows 10/11 storage and NTFS health verification module using the unified `shared/` toolkit core (`Toolkit-Common.ps1`, `Toolkit-DebugLog.ps1`, `Toolkit-SessionGuards.ps1`)—with built-in standalone fallback helpers when `disk-health/` is copied without `../shared/`—and modular `disk-health/components/*.ps1`.

## Folder Structure

* `Invoke-SafeDiskHealthCheck.cmd` — Standalone 6-stage orchestrator (signed `System32\cmd.exe` UAC, automatic elevated Windows Terminal handoff, Session Guards, silent high-verbose debug log, embedded `shared/` fallback)
* `components/` — 6 modular PowerShell components:
  * `Check-PhysicalDisks.ps1` — Numeric-sorted `Get-PhysicalDisk` inventory with `HealthStatus` + `OperationalStatus` checks
  * `Check-StorageReliability.ps1` — SMART `Get-StorageReliabilityCounter` with `UInt64` error parsing, `TemperatureMax` awareness, and clean `N/A` handling
  * `Check-VolumesDirtyBit.ps1` — Raw-byte free-space math, locked/RAW volume safety, and `Win32_Volume.DirtyBitSet` + `fsutil dirty query` fallback
  * `Check-BitLockerStatus.ps1` — Locale-independent `Win32_EncryptableVolume` CIM primary query with `manage-bde -status` fallback
  * `Check-StorageEvents.ps1` — Server-side XPath `FilterXml` 14-day scan across `disk`, `Ntfs`, `Microsoft-Windows-Ntfs`, `stornvme`, `storahci`, `volsnap`, and `Microsoft-Windows-WHEA-Logger` (Levels 1–3)
  * `Invoke-OnlineChkdsk.ps1` — Normalized NTFS gate (`Win32_Volume` + `DriveInfo` fallback), stderr-safe `chkdsk /scan`, and Microsoft Learn exit-code decoding
* `doc/Windows11_DiskHealth_Guide.pdf` — Consolidated Technician Reference Guide (with vector execution flowchart & official sources)
* `doc/CHANGELOG.md` — Synchronized historic changelog (`v2.2.0`–`v2.3.83`)
* `history/` — Individual archived `.zip` builds

## Switches

`/ForcePS5`, `/NoLog`, `/NoWT`, `/AllowScroll`, `/NonInteractive`, `/?` (`/Help`)

## Exit Codes

* `0` — Healthy or minor warnings only
* `1` — Runtime/prerequisite error or UAC elevation declined
* `2` — Critical physical disk, SMART, NTFS dirty bit, Event Log corruption/WHEA, or `chkdsk /scan` failure