import { useMemo, useState } from 'react';
import { ChevronDown, ChevronRight, ExternalLink, Search } from 'lucide-react';
import { AuditFinding, Severity } from '../types/audit';

interface FindingsViewProps {
  findings: AuditFinding[];
  onInspectFile: (fileId: string) => void;
}

const SEVERITY_LABEL: Record<Severity, string> = {
  critical: 'Critical',
  high: 'High',
  medium: 'Medium',
};

const SEVERITY_TEXT_CLASS: Record<Severity, string> = {
  critical: 'text-red-700',
  high: 'text-amber-700',
  medium: 'text-slate-700',
};

export function FindingsView({ findings, onInspectFile }: FindingsViewProps) {
  const [severityFilter, setSeverityFilter] = useState<'all' | Severity>('all');
  const [searchQuery, setSearchQuery] = useState('');
  const [expandedId, setExpandedId] = useState<string | null>(findings[0]?.id ?? null);

  const counts = useMemo(() => {
    return {
      total: findings.length,
      critical: findings.filter((f) => f.severity === 'critical').length,
      high: findings.filter((f) => f.severity === 'high').length,
      medium: findings.filter((f) => f.severity === 'medium').length,
    };
  }, [findings]);

  const filtered = useMemo(() => {
    const q = searchQuery.trim().toLowerCase();
    return findings.filter((f) => {
      if (severityFilter !== 'all' && f.severity !== severityFilter) return false;
      if (!q) return true;
      return (
        f.id.toLowerCase().includes(q) ||
        f.title.toLowerCase().includes(q) ||
        f.filePath.toLowerCase().includes(q) ||
        f.category.toLowerCase().includes(q) ||
        f.rootCause.toLowerCase().includes(q) ||
        f.fixApplied.toLowerCase().includes(q)
      );
    });
  }, [findings, severityFilter, searchQuery]);

  return (
    <div className="space-y-6">
      <div className="space-y-2">
        <h1 className="text-2xl font-bold tracking-tight text-slate-900 text-balance">
          Remediation Summary for Windows 11 Safe Disk Health Audit
        </h1>
        <p className="text-sm text-slate-600 max-w-3xl leading-relaxed">
          All 11 attached toolkit artifacts were audited against PowerShell 5.1/7.x StrictMode 2.0,
          Windows Event Log XPath filtering, and Microsoft Learn storage specifications. Every
          defect below is patched in the v2.3.83 release package.
        </p>
      </div>

      {/* Key metrics strip — mathematically clean hairline grid on 2x2 mobile & 4x1 desktop */}
      <div className="grid grid-cols-2 lg:grid-cols-4 gap-px bg-slate-200 border border-slate-200 rounded-lg overflow-hidden">
        <div className="p-5 bg-white">
          <p className="text-xs font-medium text-slate-500">Verified Fixes Applied</p>
          <p className="mt-1.5 text-2xl font-bold text-slate-900 font-mono tabular-nums">
            {counts.total}
          </p>
          <p className="mt-1 text-xs text-slate-500">Across 10 toolkit files</p>
        </div>
        <div className="p-5 bg-white">
          <p className="text-xs font-medium text-slate-500">Critical Defects Fixed</p>
          <p className="mt-1.5 text-2xl font-bold text-red-700 font-mono tabular-nums">
            {counts.critical}
          </p>
          <p className="mt-1 text-xs text-slate-500">Crashes &amp; silent false passes</p>
        </div>
        <div className="p-5 bg-white">
          <p className="text-xs font-medium text-slate-500">High Severity Fixed</p>
          <p className="mt-1.5 text-2xl font-bold text-amber-700 font-mono tabular-nums">
            {counts.high}
          </p>
          <p className="mt-1 text-xs text-slate-500">Localization, dirty bit &amp; SMART</p>
        </div>
        <div className="p-5 bg-white">
          <p className="text-xs font-medium text-slate-500">Medium &amp; Doc Sync</p>
          <p className="mt-1.5 text-2xl font-bold text-slate-900 font-mono tabular-nums">
            {counts.medium}
          </p>
          <p className="mt-1 text-xs text-slate-500">Sorting, /Help &amp; v2.3.83 sync</p>
        </div>
      </div>

      {/* Filter & Search Toolbar */}
      <div className="flex flex-col sm:flex-row sm:items-center justify-between gap-3">
        <div
          role="group"
          aria-label="Filter findings by severity"
          className="inline-flex items-center p-1 bg-slate-200/70 rounded-lg self-start"
        >
          {(
            [
              { id: 'all', label: `All (${counts.total})` },
              { id: 'critical', label: `Critical (${counts.critical})` },
              { id: 'high', label: `High (${counts.high})` },
              { id: 'medium', label: `Medium (${counts.medium})` },
            ] as const
          ).map((opt) => {
            const active = severityFilter === opt.id;
            return (
              <button
                key={opt.id}
                type="button"
                aria-pressed={active}
                onClick={() => setSeverityFilter(opt.id)}
                className={`px-3 py-1.5 text-xs font-medium rounded-md transition-colors whitespace-nowrap shrink-0 tabular-nums focus-visible:outline-2 focus-visible:outline-blue-700 ${
                  active
                    ? 'bg-white text-slate-900 shadow-xs'
                    : 'text-slate-600 hover:text-slate-900'
                }`}
              >
                {opt.label}
              </button>
            );
          })}
        </div>

        <div className="relative w-full sm:w-80">
          <label htmlFor="findings-search" className="sr-only">
            Search audit findings
          </label>
          <Search
            className="w-4 h-4 text-slate-400 absolute left-3 top-1/2 -translate-y-1/2 pointer-events-none"
            aria-hidden="true"
          />
          <input
            id="findings-search"
            type="search"
            value={searchQuery}
            onChange={(e) => setSearchQuery(e.target.value)}
            placeholder="Filter by file, bug ID, or keyword..."
            className="w-full h-10 pl-9 pr-3 text-sm bg-white border border-slate-200 rounded-lg text-slate-900 placeholder:text-slate-400 focus:outline-none focus:border-blue-600 focus:ring-2 focus:ring-blue-600/15"
          />
        </div>
      </div>

      {/* Findings List */}
      <div className="bg-white border border-slate-200 rounded-lg divide-y divide-slate-200">
        {filtered.length === 0 ? (
          <div className="p-10 text-center space-y-3">
            <p className="text-sm font-medium text-slate-900">No findings match the current filter.</p>
            <p className="text-xs text-slate-500">
              Clear your search query or switch back to all severities to view all {counts.total} resolved issues.
            </p>
            <button
              type="button"
              onClick={() => {
                setSeverityFilter('all');
                setSearchQuery('');
              }}
              className="px-4 py-2 text-xs font-medium text-blue-700 border border-slate-200 rounded-md hover:bg-slate-50 transition-colors"
            >
              Reset Filters
            </button>
          </div>
        ) : (
          filtered.map((finding) => {
            const isExpanded = expandedId === finding.id;
            return (
              <div key={finding.id} className="transition-colors">
                <div className="flex flex-col sm:flex-row sm:items-center justify-between gap-3 px-5 py-4 hover:bg-slate-50/80">
                  <button
                    type="button"
                    aria-expanded={isExpanded}
                    onClick={() => setExpandedId(isExpanded ? null : finding.id)}
                    className="flex items-start gap-3 text-left flex-1 min-w-0 focus-visible:outline-2 focus-visible:outline-blue-700 rounded"
                  >
                    {isExpanded ? (
                      <ChevronDown className="w-4 h-4 mt-1 text-slate-400 shrink-0" aria-hidden="true" />
                    ) : (
                      <ChevronRight className="w-4 h-4 mt-1 text-slate-400 shrink-0" aria-hidden="true" />
                    )}
                    <span className="min-w-0 flex-1">
                      <span className="flex flex-wrap items-center gap-x-2 gap-y-0.5 text-xs">
                        <span className="font-mono font-semibold text-slate-900 tabular-nums">
                          {finding.id}
                        </span>
                        <span aria-hidden="true" className="text-slate-300">·</span>
                        <span className={`font-semibold ${SEVERITY_TEXT_CLASS[finding.severity]}`}>
                          {SEVERITY_LABEL[finding.severity]}
                        </span>
                        <span aria-hidden="true" className="text-slate-300">·</span>
                        <span className="text-slate-500">{finding.category}</span>
                        <span aria-hidden="true" className="text-slate-300">·</span>
                        <span className="font-mono text-slate-600 truncate">{finding.filePath}</span>
                      </span>
                      <span className="block mt-1 text-sm font-semibold text-slate-900">
                        {finding.title}
                      </span>
                    </span>
                  </button>

                  <div className="flex items-center gap-3 pl-7 sm:pl-0 shrink-0">
                    <span className="text-xs font-medium text-emerald-700 whitespace-nowrap">
                      Fixed in v2.3.83
                    </span>
                    <button
                      type="button"
                      onClick={() => onInspectFile(finding.fileId)}
                      aria-label={`Inspect diff for ${finding.id} in ${finding.filePath}`}
                      className="px-3 py-1.5 text-xs font-medium text-slate-700 bg-white border border-slate-200 rounded-md hover:border-slate-300 hover:bg-slate-50 transition-colors whitespace-nowrap shrink-0 focus-visible:outline-2 focus-visible:outline-blue-700"
                    >
                      Inspect Diff
                    </button>
                  </div>
                </div>

                {isExpanded && (
                  <div className="px-5 pb-5 pt-2 pl-12 bg-slate-50/60 border-t border-slate-100 space-y-4">
                    <div className="grid grid-cols-1 lg:grid-cols-3 gap-5 text-sm">
                      <div>
                        <h3 className="text-xs font-semibold text-slate-500 mb-1">
                          Root Cause ({finding.lineRef})
                        </h3>
                        <p className="text-slate-700 leading-relaxed">{finding.rootCause}</p>
                      </div>
                      <div>
                        <h3 className="text-xs font-semibold text-slate-500 mb-1">
                          Operational Impact
                        </h3>
                        <p className="text-slate-700 leading-relaxed">{finding.impact}</p>
                      </div>
                      <div>
                        <h3 className="text-xs font-semibold text-emerald-800 mb-1">
                          Fix Applied (v2.3.83)
                        </h3>
                        <p className="text-slate-800 leading-relaxed">{finding.fixApplied}</p>
                      </div>
                    </div>

                    <div className="flex flex-wrap items-center justify-between gap-3 pt-2 border-t border-slate-200/70 text-xs">
                      <a
                        href={finding.referenceUrl}
                        target="_blank"
                        rel="noopener noreferrer"
                        className="inline-flex items-center gap-1.5 text-blue-700 hover:underline font-medium"
                      >
                        {finding.referenceLabel}
                        <ExternalLink className="w-3.5 h-3.5" aria-hidden="true" />
                      </a>
                      <button
                        type="button"
                        onClick={() => onInspectFile(finding.fileId)}
                        className="text-blue-700 font-medium hover:underline"
                      >
                        Open {finding.filePath} in Diff Viewer →
                      </button>
                    </div>
                  </div>
                )}
              </div>
            );
          })
        )}
      </div>
    </div>
  );
}
