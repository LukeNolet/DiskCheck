import { ExternalLink, Printer } from 'lucide-react';

const COMPONENT_ROWS = [
  {
    file: 'Check-PhysicalDisks.ps1',
    fn: 'Get-PhysicalDiskSummary',
    responsibility:
      'Queries Get-PhysicalDisk with natural numeric DeviceId sorting and inspects HealthStatus plus OperationalStatus arrays (Predictive Failure, Degraded, Lost Communication).',
  },
  {
    file: 'Check-StorageReliability.ps1',
    fn: 'Get-DiskReliabilitySummary',
    responsibility:
      'Reads SMART Temperature, TemperatureMax, Wear %, UInt64 Uncorrected Read/Write Errors, and Power-On Hours; returns N/A instead of fabricated 0 on unsupported controllers.',
  },
  {
    file: 'Check-VolumesDirtyBit.ps1',
    fn: 'Get-FixedVolumeDirtySummary',
    responsibility:
      'Computes raw-byte Free Space %, safely skips 0-capacity locked/RAW volumes, and combines locale-independent Win32_Volume.DirtyBitSet with stderr-safe fsutil dirty query fallback.',
  },
  {
    file: 'Check-BitLockerStatus.ps1',
    fn: 'Get-SystemDriveBitLockerSummary',
    responsibility:
      'Queries locale-independent Win32_EncryptableVolume CIM (ProtectionStatus + GetConversionStatus) with manage-bde -status fallback; flags suspended/paused encryption.',
  },
  {
    file: 'Check-StorageEvents.ps1',
    fn: 'Get-RecentStorageIoEvents',
    responsibility:
      'Executes server-side XPath FilterXml across disk, Ntfs, Microsoft-Windows-Ntfs, stornvme, storahci, volsnap, and WHEA-Logger (Levels 1–3, 14 days); separates query errors from clean 0-event results.',
  },
  {
    file: 'Invoke-OnlineChkdsk.ps1',
    fn: 'Invoke-SafeOnlineChkdskScan',
    responsibility:
      'Normalizes DriveLetter, verifies NTFS via Win32_Volume + DriveInfo fallback, guards chkdsk /scan 2>&1 against stderr termination, and decodes Microsoft Learn exit codes 0–3.',
  },
];

const OFFICIAL_SOURCES = [
  {
    label: 'Microsoft Learn — chkdsk Command-Line Reference (/scan NTFS Online Spot-Verify)',
    url: 'https://learn.microsoft.com/windows-server/administration/windows-commands/chkdsk',
  },
  {
    label: 'Microsoft Learn — Get-PhysicalDisk (Storage Module)',
    url: 'https://learn.microsoft.com/powershell/module/storage/get-physicaldisk',
  },
  {
    label: 'Microsoft Learn — Get-StorageReliabilityCounter (SMART Telemetry)',
    url: 'https://learn.microsoft.com/powershell/module/storage/get-storagereliabilitycounter',
  },
  {
    label: 'Microsoft Learn — fsutil dirty Command Reference',
    url: 'https://learn.microsoft.com/windows-server/administration/windows-commands/fsutil-dirty',
  },
  {
    label: 'Microsoft Learn — Win32_EncryptableVolume & manage-bde -status Reference',
    url: 'https://learn.microsoft.com/windows/win32/secprov/win32-encryptablevolume',
  },
  {
    label: 'Microsoft Learn — Get-WinEvent FilterXml & Windows Hardware Error Architecture (WHEA)',
    url: 'https://learn.microsoft.com/powershell/module/microsoft.powershell.diagnostics/get-winevent',
  },
];

export function ReferenceGuideView() {
  return (
    <div className="space-y-6">
      <div className="flex flex-wrap items-start justify-between gap-4">
        <div>
          <h1 className="text-2xl font-bold tracking-tight text-slate-900">
            Windows 11 Safe Disk &amp; Storage Health Audit — Guide (v2.3.83)
          </h1>
          <p className="mt-1 text-xs text-slate-500">
            Target: Windows 10 &amp; Windows 11 · Read-Only / Non-Destructive · PowerShell 7.x / 5.1
            StrictMode 2.0 · Release v2.3.83
          </p>
        </div>
        <button
          type="button"
          onClick={() => window.print()}
          className="no-print inline-flex items-center gap-2 px-4 py-2 text-xs font-medium text-slate-700 bg-white border border-slate-200 rounded-md hover:bg-slate-50 transition-colors whitespace-nowrap shrink-0 focus-visible:outline-2 focus-visible:outline-blue-700"
        >
          <Printer className="w-4 h-4 text-slate-500" aria-hidden="true" />
          Print / Save PDF
        </button>
      </div>

      {/* Technician Summary */}
      <section className="bg-white border border-slate-200 rounded-lg p-6 space-y-3">
        <h2 className="text-sm font-semibold text-slate-900">Technician Summary</h2>
        <p className="text-sm text-slate-700 leading-relaxed">
          <strong className="font-semibold text-slate-900">What it is:</strong> A 6-stage, strictly
          non-destructive storage and filesystem health auditor modularized under{' '}
          <code className="font-mono text-xs text-slate-900 bg-slate-100 px-1 py-0.5 rounded">
            disk-health/components/
          </code>{' '}
          with automatic standalone fallback if{' '}
          <code className="font-mono text-xs text-slate-900 bg-slate-100 px-1 py-0.5 rounded">
            ../shared/
          </code>{' '}
          is absent. Inspects Physical Disk health and operational status, Self-Monitoring,
          Analysis, and Reporting Technology (SMART) Storage Reliability Counters, fixed volume
          free space and New Technology File System (NTFS) dirty bits, locale-independent BitLocker
          status, 14-day Storage and Windows Hardware Error Architecture (WHEA) Event Viewer logs,
          and an NTFS-verified online Check Disk (
          <code className="font-mono text-xs text-slate-900 bg-slate-100 px-1 py-0.5 rounded">
            chkdsk /scan
          </code>
          ).
        </p>
        <p className="text-sm text-slate-700 leading-relaxed">
          <strong className="font-semibold text-slate-900">When technicians use it:</strong> Run
          before Deployment Image Servicing and Management (DISM) or System File Checker (SFC)
          repairs, Operating System (OS) feature upgrades, or when investigating freezes and
          suspected Non-Volatile Memory Express (NVMe) or Solid-State Drive (SSD) wear. Never locks
          or dismounts the OS volume.
        </p>
      </section>

      {/* Component Inventory */}
      <section className="bg-white border border-slate-200 rounded-lg overflow-hidden">
        <div className="px-6 py-4 border-b border-slate-200">
          <h2 className="text-sm font-semibold text-slate-900">
            Component Inventory (disk-health/components/) &amp; CLI Usage
          </h2>
        </div>
        <div className="overflow-x-auto">
          <table className="w-full text-left border-collapse text-sm">
            <thead>
              <tr className="bg-slate-50 border-b border-slate-200 text-xs font-semibold text-slate-600">
                <th className="py-3 px-4">File</th>
                <th className="py-3 px-4">Function</th>
                <th className="py-3 px-4">Responsibility (Updated v2.3.83)</th>
              </tr>
            </thead>
            <tbody className="divide-y divide-slate-200 text-xs">
              {COMPONENT_ROWS.map((row) => (
                <tr key={row.file} className="hover:bg-slate-50/70">
                  <td className="py-3 px-4 font-mono text-slate-900 whitespace-nowrap align-top">
                    {row.file}
                  </td>
                  <td className="py-3 px-4 font-mono text-blue-800 whitespace-nowrap align-top">
                    {row.fn}
                  </td>
                  <td className="py-3 px-4 text-slate-700 leading-relaxed">{row.responsibility}</td>
                </tr>
              ))}
            </tbody>
          </table>
        </div>
        <div className="px-6 py-4 bg-slate-50 border-t border-slate-200">
          <pre className="font-mono text-xs text-slate-800 overflow-x-auto leading-6">
{`:: Interactive run, unattended CI/RMM run, or help summary
:: Exit 0 = Healthy/Warn | Exit 1 = Runtime/UAC Error | Exit 2 = Critical Storage/NTFS Alert
disk-health\\Invoke-SafeDiskHealthCheck.cmd
disk-health\\Invoke-SafeDiskHealthCheck.cmd /NonInteractive /ForcePS5 /NoLog
disk-health\\Invoke-SafeDiskHealthCheck.cmd /?`}
          </pre>
        </div>
      </section>

      {/* Scalable Vector Execution Flowchart (matching upgraded v2.3.83 pipeline) */}
      <section className="bg-white border border-slate-200 rounded-lg p-6 space-y-4">
        <h2 className="text-sm font-semibold text-slate-900">
          High-Level Execution Flowchart (v2.3.83)
        </h2>
        <div className="overflow-x-auto">
          <svg
            viewBox="0 0 880 570"
            className="w-full max-w-4xl mx-auto h-auto"
            role="img"
            aria-label="High-level 6-stage execution flowchart for Invoke-SafeDiskHealthCheck.cmd v2.3.83"
          >
            <defs>
              <marker
                id="arrow"
                viewBox="0 0 10 10"
                refX="8"
                refY="5"
                markerWidth="6"
                markerHeight="6"
                orient="auto-start-reverse"
              >
                <path d="M 0 1 L 10 5 L 0 9 z" fill="#475569" />
              </marker>
            </defs>

            {/* Start node */}
            <rect x="210" y="16" width="460" height="54" rx="27" fill="#EFF6FF" stroke="#1D4ED8" strokeWidth="1.5" />
            <text x="440" y="39" textAnchor="middle" fontSize="12.5" fontWeight="600" fill="#0F172A">
              Start: disk-health\Invoke-SafeDiskHealthCheck.cmd (v2.3.83)
            </text>
            <text x="440" y="57" textAnchor="middle" fontSize="11" fill="#334155">
              Parse Switches (/?) -&gt; Signed UAC -&gt; Auto WT -&gt; Load shared/ (or Fallback) &amp; components/
            </text>

            <line x1="440" y1="70" x2="440" y2="96" stroke="#475569" strokeWidth="1.5" markerEnd="url(#arrow)" />

            {/* Step 1 & 2 */}
            <rect x="175" y="98" width="530" height="52" rx="8" fill="#F8FAFC" stroke="#94A3B8" strokeWidth="1.25" />
            <text x="440" y="120" textAnchor="middle" fontSize="12" fontWeight="600" fill="#0F172A">
              Step 1/6 &amp; Step 2/6: Physical Disks &amp; SMART Reliability Counters
            </text>
            <text x="440" y="138" textAnchor="middle" fontSize="11" fill="#475569">
              Numeric DeviceId Sort + OperationalStatus + UInt64 SMART Errors, Wear &amp; TempMax
            </text>

            <line x1="440" y1="150" x2="440" y2="176" stroke="#475569" strokeWidth="1.5" markerEnd="url(#arrow)" />

            {/* Step 3 & 4 */}
            <rect x="175" y="178" width="530" height="52" rx="8" fill="#F8FAFC" stroke="#94A3B8" strokeWidth="1.25" />
            <text x="440" y="200" textAnchor="middle" fontSize="12" fontWeight="600" fill="#0F172A">
              Step 3/6 &amp; Step 4/6: Volumes, NTFS Dirty Bit &amp; BitLocker CIM
            </text>
            <text x="440" y="218" textAnchor="middle" fontSize="11" fill="#475569">
              Raw-Byte Free % + Win32_Volume/fsutil Dirty Bit + Locale-Independent BitLocker CIM
            </text>

            <line x1="440" y1="230" x2="440" y2="256" stroke="#475569" strokeWidth="1.5" markerEnd="url(#arrow)" />

            {/* Step 5 */}
            <rect x="175" y="258" width="530" height="52" rx="8" fill="#F8FAFC" stroke="#94A3B8" strokeWidth="1.25" />
            <text x="440" y="280" textAnchor="middle" fontSize="12" fontWeight="600" fill="#0F172A">
              Step 5/6: 14-Day Server-Side XPath Event Viewer Storage &amp; WHEA Scan
            </text>
            <text x="440" y="298" textAnchor="middle" fontSize="11" fill="#475569">
              FilterXml (Levels 1-3): disk, Ntfs, Microsoft-Windows-Ntfs, stornvme, storahci, volsnap, WHEA
            </text>

            <line x1="440" y1="310" x2="440" y2="334" stroke="#475569" strokeWidth="1.5" markerEnd="url(#arrow)" />

            {/* Decision 1: NTFS? */}
            <polygon points="440,336 575,374 440,412 305,374" fill="#FFFBEB" stroke="#D97706" strokeWidth="1.5" />
            <text x="440" y="370" textAnchor="middle" fontSize="11.5" fontWeight="600" fill="#0F172A">
              System Drive == NTFS?
            </text>
            <text x="440" y="386" textAnchor="middle" fontSize="10.5" fill="#475569">
              (CIM + DriveInfo fallback)
            </text>

            {/* No -> Skip chkdsk */}
            <line x1="575" y1="374" x2="656" y2="374" stroke="#475569" strokeWidth="1.5" markerEnd="url(#arrow)" />
            <text x="615" y="366" textAnchor="middle" fontSize="11" fontWeight="600" fill="#475569">
              No
            </text>
            <rect x="658" y="346" width="196" height="56" rx="8" fill="#F8FAFC" stroke="#94A3B8" strokeWidth="1.25" />
            <text x="756" y="370" textAnchor="middle" fontSize="11.5" fontWeight="600" fill="#0F172A">
              Skip chkdsk /scan
            </text>
            <text x="756" y="387" textAnchor="middle" fontSize="10.5" fill="#475569">
              NTFS-only per Microsoft Learn
            </text>

            {/* Yes -> Step 6 */}
            <line x1="440" y1="412" x2="440" y2="436" stroke="#475569" strokeWidth="1.5" markerEnd="url(#arrow)" />
            <text x="456" y="427" fontSize="11" fontWeight="600" fill="#15803D">
              Yes
            </text>
            <rect x="200" y="438" width="480" height="44" rx="8" fill="#EFF6FF" stroke="#1D4ED8" strokeWidth="1.25" />
            <text x="440" y="458" textAnchor="middle" fontSize="11.5" fontWeight="600" fill="#0F172A">
              Step 6/6: Non-Destructive Online chkdsk %SystemDrive% /scan (stderr-safe)
            </text>
            <text x="440" y="473" textAnchor="middle" fontSize="10.5" fill="#334155">
              Decodes Exit Codes 0–3 &amp; BitLocker Recovery Key Precaution
            </text>

            {/* Bottom outcomes */}
            <line x1="320" y1="482" x2="210" y2="508" stroke="#15803D" strokeWidth="1.5" markerEnd="url(#arrow)" />
            <line x1="560" y1="482" x2="670" y2="508" stroke="#DC2626" strokeWidth="1.5" markerEnd="url(#arrow)" />

            <rect x="44" y="510" width="330" height="48" rx="24" fill="#F0FDF4" stroke="#16A34A" strokeWidth="1.5" />
            <text x="209" y="531" textAnchor="middle" fontSize="12" fontWeight="600" fill="#166534">
              Healthy / Minor Warnings (Exit 0)
            </text>
            <text x="209" y="547" textAnchor="middle" fontSize="10.5" fill="#166534">
              Stop Debug Log · Wait ENTER · Restore Guards
            </text>

            <rect x="506" y="510" width="330" height="48" rx="24" fill="#FEF2F2" stroke="#DC2626" strokeWidth="1.5" />
            <text x="671" y="531" textAnchor="middle" fontSize="12" fontWeight="600" fill="#991B1B">
              Critical Storage Alert (Exit 2)
            </text>
            <text x="671" y="547" textAnchor="middle" fontSize="10.5" fill="#991B1B">
              Recommend Backup + chkdsk /f · Restore Guards
            </text>
          </svg>
        </div>
      </section>

      {/* Official Sources */}
      <section className="bg-white border border-slate-200 rounded-lg p-6 space-y-3">
        <h2 className="text-sm font-semibold text-slate-900">
          Official Sources &amp; Documentation References
        </h2>
        <ul className="space-y-2 text-sm">
          {OFFICIAL_SOURCES.map((src) => (
            <li key={src.url}>
              <a
                href={src.url}
                target="_blank"
                rel="noopener noreferrer"
                className="inline-flex items-center gap-1.5 text-blue-700 hover:underline"
              >
                {src.label}
                <ExternalLink className="w-3.5 h-3.5 shrink-0" aria-hidden="true" />
              </a>
            </li>
          ))}
        </ul>
      </section>
    </div>
  );
}
