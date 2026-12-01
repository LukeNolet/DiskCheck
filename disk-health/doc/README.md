# Windows 11 Safe Disk & Storage Health Audit (`v2.4.0`)

Non-destructive 6-stage Windows 10/11 storage and NTFS health verification module using shared sub-components copied verbatim from `LukeNolet/Powershell-sub-components-` into `disk-health/shared/` and modular `disk-health/components/*.ps1`. The `disk-health/` folder is self-contained: copy it anywhere and run the `.cmd`.

## Folder Structure

* `Invoke-SafeDiskHealthCheck.cmd` — Standalone 6-stage orchestrator (signed `System32\cmd.exe` UAC, automatic elevated Windows Terminal handoff, Session Guards, silent high-verbose debug log)
* `shared/` — shared sub-components v1.0.0, copied verbatim (do not edit here; change them in the sub-components repo and copy again): `Toolkit-SafeHelpers.ps1`, `Toolkit-Log.ps1`, `Toolkit-ScrollbackReplay.ps1`, `Toolkit-SessionGuards.ps1`
* `components/` — 6 modular PowerShell components (`Check-PhysicalDisks.ps1`, `Check-StorageReliability.ps1`, `Check-VolumesDirtyBit.ps1`, `Check-BitLockerStatus.ps1`, `Check-StorageEvents.ps1`, `Invoke-OnlineChkdsk.ps1` with NTFS-only `/scan` gate)
* `doc/Windows11_DiskHealth_Guide.pdf` — Consolidated Technician Reference Guide (with vector execution flowchart & official sources)
* `doc/CHANGELOG.md` — Synchronized historic changelog (`v2.2.0`–`v2.4.0`)

## Switches

`/ForcePS5`, `/NoLog`, `/NoWT`, `/AllowScroll`, `/NonInteractive`

The window does not scroll into empty space while the audit runs. When it finishes, fails or is stopped with Ctrl+C, normal scrolling comes back and the full session output is printed again so you can scroll up, select and copy it. `/AllowScroll` turns this off. Logs go to `disk-health\logs\` (or `%PUBLIC%\Documents\SafeDiskHealthCheck-Logs`); `/NoLog` turns them off.

## Exit Codes

* `0` — Healthy, or warnings only
* `1` — Runtime error, missing file, or UAC elevation declined
* `2` — Critical physical disk, SMART, low free space, NTFS dirty bit, or `chkdsk /scan` failure
