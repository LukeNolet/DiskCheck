import { TOOLKIT_FILES } from '../data/toolkitFiles';
import { ToolkitFile } from '../types/audit';
import { buildZipBlob, normalizeLineEndings } from './zipBuilder';

const V2383_CHANGELOG_HEADER = `## [2.3.83] - 2026-11-30

### Fixed (Deep Audit & Hardening Across Orchestrator and All 6 Components)
- **Eliminated Event Viewer 250-Event Crowding Bug (\`Check-StorageEvents.ps1\`):** Replaced post-query \`Where-Object\` provider filtering with a server-side XPath \`FilterXml\` query filtering \`Provider\` (including \`Microsoft-Windows-Ntfs\`), \`Level\` (1-3 Critical/Error/Warning), storage/WHEA Event IDs, and 14-day \`timediff(@SystemTime)\` directly in the Event Log engine so noisy \`Kernel-General\` (1) and \`WindowsUpdateClient\` (19) records can never crowd out genuine disk/NTFS/WHEA failures. Distinguished \`NoMatchingEventsFound\` from real query/access errors and promoted Level 1-2 bad-block, NTFS corruption, and fatal WHEA events to critical flags (Exit 2).
- **Fixed \`ErrorActionPreference = 'Stop'\` Native \`2>&1\` Crash (\`Check-VolumesDirtyBit.ps1\`, \`Invoke-OnlineChkdsk.ps1\`):** Guarded \`fsutil.exe\` and \`chkdsk.exe\` invocations with \`$ErrorActionPreference = 'Continue'\` inside \`try/finally\` so stderr lines no longer throw unhandled \`NativeCommandError\` exceptions.
- **Restored Standalone Portability & Root-Drive Safety (\`Invoke-SafeDiskHealthCheck.cmd\`):** Added embedded fallback helpers when \`../shared/\` is absent and guarded \`GetDirectoryName\` when launched from a drive root; added \`/?\` / \`/Help\` usage output and unrecognized-argument warnings.
- **Fixed SMART \`UInt64\` Overflow, Mutually-Exclusive Thresholds & Formatting (\`Check-StorageReliability.ps1\`, \`Invoke-SafeDiskHealthCheck.cmd\`):** Switched error parsing to \`[uint64]::TryParse\`, returned \`N/A\` instead of fabricated \`0\` for unsupported counters, added \`TemperatureMax\` awareness and independent Wear/Temp checks, and removed malformed \`N/AC\`/\`N/A%\` suffixes.
- **Locale-Independent BitLocker & Accurate Volume/Disk Checks (\`Check-BitLockerStatus.ps1\`, \`Check-VolumesDirtyBit.ps1\`, \`Check-PhysicalDisks.ps1\`):** Added \`Win32_EncryptableVolume\` CIM primary query with \`manage-bde\` fallback, raw-byte free-space percentage math, locked/RAW volume handling, \`fsutil\` dirty-bit fallback/cross-check, numeric \`DeviceId\` sorting, and \`OperationalStatus\` (\`Predictive Failure\`/\`Degraded\`) detection.
- **Synchronized Version Metadata & Removed Copy-Paste Drift:** Updated script header/banner from \`v2.3.81\` to \`v2.3.83\`, updated \`README.md\` and \`CHANGELOG_COMMIT_ENTRY.txt\`, and corrected the stray Secure Boot header inside \`disk-health/doc/CHANGELOG.md\`.

`;

async function resolveFullChangelog(fallbackContent: string): Promise<string> {
  try {
    const resp = await fetch('/assets/aistudio/CHANGELOG_86e62598.md');
    if (!resp.ok) return fallbackContent;
    const raw = await resp.text();
    const cleaned = raw.replace(
      'All notable changes to the Windows 11 UEFI Secure Boot 2023 Audit & Enrollment toolset are documented in this file.',
      'All notable changes to the Windows 11 Safe Disk & Storage Health Audit module are documented in this file.'
    );
    return V2383_CHANGELOG_HEADER + cleaned;
  } catch {
    return fallbackContent;
  }
}

function triggerBrowserDownload(blob: Blob, filename: string): void {
  const url = URL.createObjectURL(blob);
  const anchor = document.createElement('a');
  anchor.href = url;
  anchor.download = filename;
  document.body.appendChild(anchor);
  anchor.click();
  document.body.removeChild(anchor);
  setTimeout(() => URL.revokeObjectURL(url), 1000);
}

export async function downloadSingleFixedFile(file: ToolkitFile): Promise<void> {
  const content =
    file.id === 'changelog-md' ? await resolveFullChangelog(file.fixedContent) : file.fixedContent;
  const normalized = normalizeLineEndings(content, file.lineEndings);
  const blob = new Blob([normalized], { type: 'text/plain;charset=utf-8' });
  const filename = file.path.split('/').pop() ?? file.label;
  triggerBrowserDownload(blob, filename);
}

export async function downloadFixedToolkitZip(): Promise<void> {
  const entries = await Promise.all(
    TOOLKIT_FILES.map(async (file) => {
      const content =
        file.id === 'changelog-md' ? await resolveFullChangelog(file.fixedContent) : file.fixedContent;
      return {
        path: `disk-health/${file.path}`,
        content,
        lineEndings: file.lineEndings,
      };
    })
  );

  const zipBlob = buildZipBlob(entries);
  triggerBrowserDownload(zipBlob, 'disk-health_v2.3.83_fixed.zip');
}
