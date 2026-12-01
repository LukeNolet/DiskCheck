# Windows 11 Safe Disk & Storage Health Audit (`v2.3.82`)

Non-destructive 6-stage Windows 10/11 storage and NTFS health verification module using the unified `shared/` toolkit core (`Toolkit-Common.ps1`, `Toolkit-DebugLog.ps1`, `Toolkit-SessionGuards.ps1`) and modular `disk-health/components/*.ps1`.

## Folder Structure

* `Invoke-SafeDiskHealthCheck.cmd` — Standalone 6-stage orchestrator (signed `System32\cmd.exe` UAC, automatic elevated Windows Terminal handoff, Session Guards, silent high-verbose debug log)
* `components/` — 6 modular PowerShell components (`Check-PhysicalDisks.ps1`, `Check-StorageReliability.ps1`, `Check-VolumesDirtyBit.ps1`, `Check-BitLockerStatus.ps1`, `Check-StorageEvents.ps1`, `Invoke-OnlineChkdsk.ps1` with NTFS-only `/scan` gate)
* `doc/Windows11_DiskHealth_Guide.pdf` — Consolidated Technician Reference Guide (with vector execution flowchart & official sources)
* `doc/CHANGELOG.md` — Synchronized historic changelog (`v2.2.0`–`v2.3.82`)
* `history/` — Individual archived `.zip` builds

## Switches

`/ForcePS5`, `/NoLog`, `/NoWT`, `/AllowScroll`, `/NonInteractive`
