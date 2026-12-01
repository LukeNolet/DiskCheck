import { ToolkitFile } from '../types/audit';
import {
  ORIGINAL_INVOKE_CMD,
  ORIGINAL_CHECK_PHYSICAL_DISKS,
  ORIGINAL_CHECK_STORAGE_RELIABILITY,
  ORIGINAL_CHECK_VOLUMES_DIRTY_BIT,
  ORIGINAL_CHECK_BITLOCKER,
  ORIGINAL_CHECK_STORAGE_EVENTS,
  ORIGINAL_INVOKE_ONLINE_CHKDSK,
  ORIGINAL_README,
  ORIGINAL_CHANGELOG_EXCERPT,
  ORIGINAL_COMMIT_ENTRY,
} from './originalFiles';
import {
  FIXED_INVOKE_CMD,
  FIXED_CHECK_PHYSICAL_DISKS,
  FIXED_CHECK_STORAGE_RELIABILITY,
  FIXED_CHECK_VOLUMES_DIRTY_BIT,
  FIXED_CHECK_BITLOCKER,
  FIXED_CHECK_STORAGE_EVENTS,
  FIXED_INVOKE_ONLINE_CHKDSK,
  FIXED_README,
  FIXED_CHANGELOG_EXCERPT,
  FIXED_COMMIT_ENTRY,
} from './fixedFiles';

export const TOOLKIT_FILES: ToolkitFile[] = [
  {
    id: 'invoke-cmd',
    path: 'Invoke-SafeDiskHealthCheck.cmd',
    label: 'Invoke-SafeDiskHealthCheck.cmd',
    group: 'orchestrator',
    language: 'cmd',
    lineEndings: 'crlf',
    summary:
      'Main 6-stage orchestrator: added standalone shared/ fallback, root-drive safety, /Help switch, OperationalStatus check, UInt64 SMART parsing, independent threshold scoring, critical Event Log escalation, and v2.3.83 sync.',
    originalContent: ORIGINAL_INVOKE_CMD,
    fixedContent: FIXED_INVOKE_CMD,
  },
  {
    id: 'check-storage-events',
    path: 'components/Check-StorageEvents.ps1',
    label: 'Check-StorageEvents.ps1',
    group: 'components',
    language: 'powershell',
    lineEndings: 'crlf',
    summary:
      'Replaced post-query Where-Object provider filtering with server-side XPath FilterXml (including Microsoft-Windows-Ntfs and Levels 1-3) so high-volume System events cannot crowd out genuine disk/WHEA errors; separated NoMatchingEventsFound from real query errors.',
    originalContent: ORIGINAL_CHECK_STORAGE_EVENTS,
    fixedContent: FIXED_CHECK_STORAGE_EVENTS,
  },
  {
    id: 'invoke-online-chkdsk',
    path: 'components/Invoke-OnlineChkdsk.ps1',
    label: 'Invoke-OnlineChkdsk.ps1',
    group: 'components',
    language: 'powershell',
    lineEndings: 'crlf',
    summary:
      'Guarded chkdsk.exe 2>&1 against ErrorActionPreference=Stop stderr termination, added DriveLetter validation and DriveInfo fallback for NTFS detection, and mapped official Microsoft Learn exit codes 0-3.',
    originalContent: ORIGINAL_INVOKE_ONLINE_CHKDSK,
    fixedContent: FIXED_INVOKE_ONLINE_CHKDSK,
  },
  {
    id: 'check-volumes-dirty',
    path: 'components/Check-VolumesDirtyBit.ps1',
    label: 'Check-VolumesDirtyBit.ps1',
    group: 'components',
    language: 'powershell',
    lineEndings: 'crlf',
    summary:
      'Guarded fsutil.exe 2>&1 against stderr termination, computed FreePct from raw bytes before rounding, avoided false 0% alerts on locked/RAW volumes, and wired fsutil dirty query as an active fallback/cross-check.',
    originalContent: ORIGINAL_CHECK_VOLUMES_DIRTY_BIT,
    fixedContent: FIXED_CHECK_VOLUMES_DIRTY_BIT,
  },
  {
    id: 'check-bitlocker',
    path: 'components/Check-BitLockerStatus.ps1',
    label: 'Check-BitLockerStatus.ps1',
    group: 'components',
    language: 'powershell',
    lineEndings: 'crlf',
    summary:
      'Added locale-independent Win32_EncryptableVolume CIM primary query with GetConversionStatus and stderr-safe manage-bde fallback; detects suspended/paused encryption states.',
    originalContent: ORIGINAL_CHECK_BITLOCKER,
    fixedContent: FIXED_CHECK_BITLOCKER,
  },
  {
    id: 'check-storage-reliability',
    path: 'components/Check-StorageReliability.ps1',
    label: 'Check-StorageReliability.ps1',
    group: 'components',
    language: 'powershell',
    lineEndings: 'crlf',
    summary:
      'Returned N/A instead of fabricated 0 when uncorrected error counters are unsupported, added TemperatureMax telemetry, and used StrictMode-safe Get-SafeProp for DeviceId logging.',
    originalContent: ORIGINAL_CHECK_STORAGE_RELIABILITY,
    fixedContent: FIXED_CHECK_STORAGE_RELIABILITY,
  },
  {
    id: 'check-physical-disks',
    path: 'components/Check-PhysicalDisks.ps1',
    label: 'Check-PhysicalDisks.ps1',
    group: 'components',
    language: 'powershell',
    lineEndings: 'crlf',
    summary:
      'Fixed lexicographical DeviceId string sort ("0", "1", "10", "2") to natural numeric sorting (0, 1, 2, ..., 10).',
    originalContent: ORIGINAL_CHECK_PHYSICAL_DISKS,
    fixedContent: FIXED_CHECK_PHYSICAL_DISKS,
  },
  {
    id: 'readme-md',
    path: 'doc/README.md',
    label: 'README.md',
    group: 'docs',
    language: 'markdown',
    lineEndings: 'lf',
    summary:
      'Synchronized documentation to v2.3.83, added standalone shared/ fallback notes, /Help switch, component details, and full Exit Code legend (0, 1, 2).',
    originalContent: ORIGINAL_README,
    fixedContent: FIXED_README,
  },
  {
    id: 'changelog-md',
    path: 'doc/CHANGELOG.md',
    label: 'CHANGELOG.md',
    group: 'docs',
    language: 'markdown',
    lineEndings: 'lf',
    summary:
      'Added v2.3.83 release notes and fixed the copy-pasted Secure Boot header on line 322 to reference the Safe Disk & Storage Health Audit module.',
    originalContent: ORIGINAL_CHANGELOG_EXCERPT,
    fixedContent: FIXED_CHANGELOG_EXCERPT,
  },
  {
    id: 'commit-entry-txt',
    path: 'CHANGELOG_COMMIT_ENTRY.txt',
    label: 'CHANGELOG_COMMIT_ENTRY.txt',
    group: 'docs',
    language: 'text',
    lineEndings: 'lf',
    summary:
      'Updated conventional commit summary for v2.3.83 covering all code and documentation remediations.',
    originalContent: ORIGINAL_COMMIT_ENTRY,
    fixedContent: FIXED_COMMIT_ENTRY,
  },
];

export function getToolkitFileById(id: string): ToolkitFile | undefined {
  return TOOLKIT_FILES.find((f) => f.id === id);
}
