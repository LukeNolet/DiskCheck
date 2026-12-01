import { AuditFinding } from '../types/audit';

export const AUDIT_FINDINGS: AuditFinding[] = [
  {
    id: 'DH-001',
    title: 'Event Viewer 250-event truncation crowds out real disk & WHEA errors',
    severity: 'critical',
    category: 'False Negative',
    fileId: 'check-storage-events',
    filePath: 'components/Check-StorageEvents.ps1',
    lineRef: 'Lines 7–10',
    rootCause:
      'Get-WinEvent -FilterHashtable filtered only by Event IDs (including 1, 17, 18, 19, 129) across ALL System providers with -MaxEvents 250 BEFORE piping to Where-Object for storage providers. High-volume Kernel-General (1), WindowsUpdateClient (19), and Time-Service (129) events fill the 250-event cap immediately, dropping older disk/NTFS/WHEA failures. Additionally, Microsoft-Windows-Ntfs did not match ^ntfs$.',
    impact:
      'Systems with real bad-block (disk 7), NTFS corruption (55/98), or fatal WHEA (18/20) events from earlier in the 14-day window silently reported "[PASS] 0 errors". Access/service errors in catch{} also returned @(), masking broken Event Log access as a pass.',
    fixApplied:
      'Replaced FilterHashtable + Where-Object with a server-side XPath FilterXml query filtering Provider (disk, Ntfs, Microsoft-Windows-Ntfs, stornvme, storahci, volsnap, Microsoft-Windows-WHEA-Logger), Level 1–3, storage Event IDs, and 14-day timediff directly in the Event Log service. Separated NoMatchingEventsFound from real query errors and escalated Level 1–2 bad-block, NTFS corruption, and fatal WHEA events to Critical (Exit 2).',
    referenceLabel: 'Microsoft Learn — Get-WinEvent FilterXml',
    referenceUrl: 'https://learn.microsoft.com/powershell/module/microsoft.powershell.diagnostics/get-winevent',
  },
  {
    id: 'DH-002',
    title: 'Standalone launch crashes when ../shared/ is absent or launched from drive root',
    severity: 'critical',
    category: 'Runtime Crash',
    fileId: 'invoke-cmd',
    filePath: 'Invoke-SafeDiskHealthCheck.cmd',
    lineRef: 'Lines 107–121',
    rootCause:
      'Invoke-SafeDiskHealthCheck.cmd unconditionally failed with exit 1 if ../shared/Toolkit-*.ps1 was missing—breaking single-folder portability despite CHANGELOG v2.3.72 promising local fallback. Launching from a root drive (e.g., D:\\) also caused GetDirectoryName to return $null, crashing Join-Path.',
    impact:
      'Running the disk-health folder standalone immediately aborted before Stage 1 with "Missing required shared component".',
    fixApplied:
      'Guarded $RootDir for drive-root execution and embedded full StrictMode-safe fallback helpers (Get-SafeProp, Write-ToolkitUI, Write-ToolkitDebug, debug log init/stop, Win32 sleep guard, OSC 9;4 taskbar progress, and key-flushed Wait-ToolkitExitKey) that activate only when ../shared/ is absent.',
    referenceLabel: 'Microsoft Learn — System.IO.Path.GetDirectoryName',
    referenceUrl: 'https://learn.microsoft.com/dotnet/api/system.io.path.getdirectoryname',
  },
  {
    id: 'DH-003',
    title: 'Native 2>&1 stderr output triggers unhandled terminating error under ErrorActionPreference=Stop',
    severity: 'critical',
    category: 'Runtime Crash',
    fileId: 'invoke-online-chkdsk',
    filePath: 'components/Invoke-OnlineChkdsk.ps1',
    lineRef: 'Line 14 (and Check-VolumesDirtyBit.ps1 Line 14)',
    rootCause:
      'The orchestrator sets $ErrorActionPreference = "Stop". In Windows PowerShell 5.1 (and PS 7.x with PSNativeCommandUseErrorActionPreference), merging stderr via 2>&1 emits an ErrorRecord whenever chkdsk.exe or fsutil.exe writes to stderr, causing an immediate terminating NativeCommandError before $LASTEXITCODE is checked.',
    impact:
      'A locked volume or stderr notice from chkdsk.exe or fsutil.exe aborted the entire audit with Exit Code 1 ("Unhandled disk health audit error") instead of completing the remaining stages.',
    fixApplied:
      'Wrapped chkdsk.exe, fsutil.exe, and manage-bde.exe invocations in try/finally blocks that temporarily set $ErrorActionPreference = "Continue", captured output + $LASTEXITCODE safely, and decoded official Microsoft Learn chkdsk exit codes (0, 1, 2, 3).',
    referenceLabel: 'Microsoft Learn — chkdsk Command-Line Reference',
    referenceUrl: 'https://learn.microsoft.com/windows-server/administration/windows-commands/chkdsk',
  },
  {
    id: 'DH-004',
    title: 'SMART UInt64 overflow risk, mutually exclusive thresholds, and fabricated 0 error counts',
    severity: 'critical',
    category: 'Logic & Telemetry',
    fileId: 'check-storage-reliability',
    filePath: 'components/Check-StorageReliability.ps1',
    lineRef: 'Lines 9–10 & Orchestrator Lines 174–184',
    rootCause:
      'MSFT_StorageReliabilityCounter exposes ReadErrorsUncorrected and WriteErrorsUncorrected as UInt64, but the orchestrator cast them to 32-bit [int] (risking OverflowException). The component also defaulted unsupported null error counters to 0, used mutually exclusive elseif branches (hiding high temperature when wear >= 80%), ignored TemperatureMax, and formatted N/A as "N/AC" and "N/A%".',
    impact:
      'Unsupported controllers falsely reported ReadErr=0/WriteErr=0, multi-symptom drives hid secondary thermal alerts, and 64-bit counter values > 2.14B crashed Stage 2.',
    fixApplied:
      'Parsed ReadErrors/WriteErrors using [uint64]::TryParse, returned N/A when counters are unsupported, added TemperatureMax awareness, evaluated Read/Write errors, Wear (>=80% warn / >=95% crit), and Temperature independently, and removed malformed units on N/A values.',
    referenceLabel: 'Microsoft Learn — Get-StorageReliabilityCounter',
    referenceUrl: 'https://learn.microsoft.com/powershell/module/storage/get-storagereliabilitycounter',
  },
  {
    id: 'DH-005',
    title: 'PhysicalDisk OperationalStatus (Predictive Failure / Degraded) ignored in Stage 1',
    severity: 'high',
    category: 'False Negative',
    fileId: 'invoke-cmd',
    filePath: 'Invoke-SafeDiskHealthCheck.cmd',
    lineRef: 'Lines 159–165',
    rootCause:
      'Stage 1 evaluated only HealthStatus and ignored OperationalStatus (which is an array on MSFT_PhysicalDisk and can contain "Predictive Failure", "Degraded", "Lost Communication", or "Stressed" while HealthStatus still reports "Healthy"). Direct $d.Size / 1GB also risked errors on uninitialized/null-size disks.',
    impact:
      'Drives reporting SMART Predictive Failure or Degraded operational status could be printed in Green and pass with Exit 0.',
    fixApplied:
      'Normalized OperationalStatus arrays with clean comma-joining, escalated Predictive Failure / Error / Lost Communication to Critical (Exit 2) and Degraded / Stressed to Warning, and guarded Size/properties via Get-SafeProp.',
    referenceLabel: 'Microsoft Learn — Get-PhysicalDisk',
    referenceUrl: 'https://learn.microsoft.com/powershell/module/storage/get-physicaldisk',
  },
  {
    id: 'DH-006',
    title: 'fsutil dirty query output discarded; locked/RAW volumes falsely alarm as 0% free',
    severity: 'high',
    category: 'Logic & Telemetry',
    fileId: 'check-volumes-dirty',
    filePath: 'components/Check-VolumesDirtyBit.ps1',
    lineRef: 'Lines 10–18 & Orchestrator Lines 191–195',
    rootCause:
      'Check-VolumesDirtyBit.ps1 executed fsutil.exe dirty query and wrote it to debug logs but never used it when Win32_Volume.DirtyBitSet returned $null or stale false. FreePct was computed from rounded GB instead of raw bytes, null-capacity locked BitLocker/RAW volumes defaulted to 0% (triggering Critical low space), and elseif hid low free space when DirtyBitSet was true.',
    impact:
      'Unverified dirty bits stayed unverified when fsutil had the answer, locked volumes triggered false critical disk-full alerts, and small partitions showed inaccurate free percentages.',
    fixApplied:
      'Computed FreePct from raw bytes before rounding, returned $null FreePct for 0-capacity/locked volumes, wired fsutil dirty query as an active fallback and dirty cross-check with DirtySource reporting, and evaluated DirtyBit and FreePct independently.',
    referenceLabel: 'Microsoft Learn — fsutil dirty Command Reference',
    referenceUrl: 'https://learn.microsoft.com/windows-server/administration/windows-commands/fsutil-dirty',
  },
  {
    id: 'DH-007',
    title: 'BitLocker status parser fails on non-English Windows 11 locales',
    severity: 'high',
    category: 'Localization',
    fileId: 'check-bitlocker',
    filePath: 'components/Check-BitLockerStatus.ps1',
    lineRef: 'Lines 6–12',
    rootCause:
      'Check-BitLockerStatus.ps1 parsed English-only manage-bde.exe text ("Protection Status:", "Percentage Encrypted:"), discarded stderr with 2>$null without checking $LASTEXITCODE, and never flagged suspended/paused encryption states.',
    impact:
      'On German, French, Spanish, Japanese, and other non-English Windows installations, Stage 4 printed "C: Status unavailable". Suspended BitLocker volumes went unflagged.',
    fixApplied:
      'Implemented locale-independent Win32_EncryptableVolume CIM queries (ProtectionStatus + GetConversionStatus) as primary with stderr-safe manage-bde fallback, flagged suspended/paused protection in Yellow, and added a recovery-key caution if offline chkdsk /f is recommended.',
    referenceLabel: 'Microsoft Learn — Win32_EncryptableVolume',
    referenceUrl: 'https://learn.microsoft.com/windows/win32/secprov/win32-encryptablevolume',
  },
  {
    id: 'DH-008',
    title: 'chkdsk /scan skips NTFS check on transient CIM errors and lacks DriveLetter validation',
    severity: 'high',
    category: 'False Negative',
    fileId: 'invoke-online-chkdsk',
    filePath: 'components/Invoke-OnlineChkdsk.ps1',
    lineRef: 'Lines 6–12',
    rootCause:
      'If Win32_Volume CIM query transiently failed, $fsType remained "Unknown" and chkdsk /scan was silently skipped. Unnormalized DriveLetter inputs ("C" or "C:\\") broke the WQL DriveLetter filter.',
    impact:
      'Online NTFS metadata verification could be silently skipped during WMI/CIM hiccups or non-standard drive inputs.',
    fixApplied:
      'Normalized and regex-validated DriveLetter (^[A-Za-z]:$) and added [System.IO.DriveInfo] fallback when Win32_Volume CIM fails so genuine NTFS volumes are verified reliably.',
    referenceLabel: 'Microsoft Learn — System.IO.DriveInfo.DriveFormat',
    referenceUrl: 'https://learn.microsoft.com/dotnet/api/system.io.driveinfo.driveformat',
  },
  {
    id: 'DH-009',
    title: 'Physical disks sort lexicographically ("0", "1", "10", "2") instead of numerically',
    severity: 'medium',
    category: 'Logic & Telemetry',
    fileId: 'check-physical-disks',
    filePath: 'components/Check-PhysicalDisks.ps1',
    lineRef: 'Line 7',
    rootCause:
      'Get-PhysicalDisk returns DeviceId as a String. Plain Sort-Object -Property DeviceId ordered Disk 10 and Disk 11 ahead of Disk 2 on multi-bay workstations and servers.',
    impact:
      'Disk ordering in Stages 1 and 2 did not match Disk Management / diskpart numeric order on machines with 10+ physical drives.',
    fixApplied:
      'Updated Sort-Object to parse DeviceId as an integer with a safe MaxValue fallback for non-numeric IDs.',
    referenceLabel: 'Microsoft Learn — Sort-Object',
    referenceUrl: 'https://learn.microsoft.com/powershell/module/microsoft.powershell.utility/sort-object',
  },
  {
    id: 'DH-010',
    title: 'Dead WRAP_ARGS collector, missing /Help switch, and ASCII payload read',
    severity: 'medium',
    category: 'Logic & Telemetry',
    fileId: 'invoke-cmd',
    filePath: 'Invoke-SafeDiskHealthCheck.cmd',
    lineRef: 'Lines 17–39 & Line 97',
    rootCause:
      'Unknown switches (e.g., typos like /NonInteractve or /?) were silently appended to an unused WRAP_ARGS variable and ignored, causing unintended interactive execution. Embedded payload extraction also used Encoding::ASCII instead of Encoding::UTF8.',
    impact:
      'Operators typing /? or misspelling /NonInteractive received no help or warning and accidentally triggered an interactive audit.',
    fixApplied:
      'Added /?, /Help, -Help, --help usage output (with full exit-code documentation), warned on unrecognized arguments, and switched embedded payload reading to Encoding::UTF8.',
    referenceLabel: 'Microsoft Learn — cmd.exe Command-Line Reference',
    referenceUrl: 'https://learn.microsoft.com/windows-server/administration/windows-commands/cmd',
  },
  {
    id: 'DH-011',
    title: 'Version mismatch between Invoke-SafeDiskHealthCheck.cmd (v2.3.81) and docs (v2.3.82)',
    severity: 'medium',
    category: 'Documentation Drift',
    fileId: 'readme-md',
    filePath: 'doc/README.md',
    lineRef: 'Orchestrator Lines 3 & 147 vs README / PDF / CHANGELOG',
    rootCause:
      'Invoke-SafeDiskHealthCheck.cmd still declared Version 2.3.81 in its header comment and console banner while README.md, CHANGELOG.md, CHANGELOG_COMMIT_ENTRY.txt, and the PDF guide declared v2.3.82. README also omitted Exit Code 1 and /Help.',
    impact:
      'Logs, terminal banners, and documentation reported conflicting release versions during audits.',
    fixApplied:
      'Synchronized every executable script, banner, README, CHANGELOG, commit entry, and Technician Reference Guide cleanly to v2.3.83 with full exit code and switch documentation.',
    referenceLabel: 'Semantic Versioning 2.0.0',
    referenceUrl: 'https://semver.org/',
  },
  {
    id: 'DH-012',
    title: 'Copy-pasted Secure Boot title header inside disk-health/doc/CHANGELOG.md',
    severity: 'medium',
    category: 'Documentation Drift',
    fileId: 'changelog-md',
    filePath: 'doc/CHANGELOG.md',
    lineRef: 'Line 322',
    rootCause:
      'Line 322 of disk-health/doc/CHANGELOG.md still read "All notable changes to the Windows 11 UEFI Secure Boot 2023 Audit & Enrollment toolset are documented in this file."',
    impact:
      'Module changelog referenced the wrong toolkit module.',
    fixApplied:
      'Corrected the changelog module description to reference the Windows 11 Safe Disk & Storage Health Audit module and recorded the full v2.3.83 release notes and commit message.',
    referenceLabel: 'Keep a Changelog 1.1.0',
    referenceUrl: 'https://keepachangelog.com/en/1.1.0/',
  },
];
