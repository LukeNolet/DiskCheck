import { useMemo, useState } from 'react';
import { Check, Copy, Download, FileCode2, FileText } from 'lucide-react';
import { ToolkitFile } from '../types/audit';
import { computeLineDiff, getDiffStats } from '../utils/diff';
import { downloadSingleFixedFile } from '../utils/exportPackage';

interface FileInspectorViewProps {
  files: ToolkitFile[];
  selectedFileId: string;
  onSelectFile: (fileId: string) => void;
}

type CodeViewMode = 'diff' | 'fixed' | 'original';

export function FileInspectorView({
  files,
  selectedFileId,
  onSelectFile,
}: FileInspectorViewProps) {
  const [viewMode, setViewMode] = useState<CodeViewMode>('diff');
  const [changesOnly, setChangesOnly] = useState(false);
  const [copiedId, setCopiedId] = useState<string | null>(null);

  const activeFile = useMemo(
    () => files.find((f) => f.id === selectedFileId) ?? files[0],
    [files, selectedFileId]
  );

  const fileDiffMeta = useMemo(() => {
    const map = new Map<string, { added: number; removed: number }>();
    for (const f of files) {
      const stats = getDiffStats(computeLineDiff(f.originalContent, f.fixedContent));
      map.set(f.id, { added: stats.added, removed: stats.removed });
    }
    return map;
  }, [files]);

  const diffLines = useMemo(
    () => computeLineDiff(activeFile.originalContent, activeFile.fixedContent),
    [activeFile]
  );

  const diffStats = useMemo(() => getDiffStats(diffLines), [diffLines]);

  const visibleDiffLines = useMemo(() => {
    if (!changesOnly) return diffLines;
    // Keep changed lines plus 2 lines of surrounding context
    const keep = new Set<number>();
    diffLines.forEach((line, idx) => {
      if (line.type !== 'context') {
        for (let k = Math.max(0, idx - 2); k <= Math.min(diffLines.length - 1, idx + 2); k++) {
          keep.add(k);
        }
      }
    });
    return diffLines.filter((_, idx) => keep.has(idx));
  }, [diffLines, changesOnly]);

  const sourceLines = useMemo(() => {
    const raw = viewMode === 'original' ? activeFile.originalContent : activeFile.fixedContent;
    return raw.replace(/\r\n/g, '\n').split('\n');
  }, [activeFile, viewMode]);

  const handleCopy = async () => {
    try {
      await navigator.clipboard.writeText(activeFile.fixedContent);
      setCopiedId(activeFile.id);
      setTimeout(() => setCopiedId((prev) => (prev === activeFile.id ? null : prev)), 2000);
    } catch {
      // Fallback copy via textarea
      const el = document.createElement('textarea');
      el.value = activeFile.fixedContent;
      document.body.appendChild(el);
      el.select();
      document.execCommand('copy');
      document.body.removeChild(el);
      setCopiedId(activeFile.id);
      setTimeout(() => setCopiedId((prev) => (prev === activeFile.id ? null : prev)), 2000);
    }
  };

  const groups: Array<{ id: ToolkitFile['group']; title: string }> = [
    { id: 'orchestrator', title: 'Orchestrator' },
    { id: 'components', title: 'Components (components/)' },
    { id: 'docs', title: 'Documentation' },
  ];

  return (
    <div className="space-y-5">
      <div>
        <h1 className="text-2xl font-bold tracking-tight text-slate-900">
          Patched Source &amp; Line-by-Line Diffs
        </h1>
        <p className="mt-1 text-sm text-slate-600">
          Compare every uploaded v2.3.81/82 file against its fixed v2.3.83 replacement, copy clean
          PowerShell/CMD output, or download individual files with Windows CRLF line endings preserved.
        </p>
      </div>

      <div className="grid grid-cols-1 xl:grid-cols-[315px_minmax(0,1fr)] gap-5 items-start">
        {/* File tree selector */}
        <div className="bg-white border border-slate-200 rounded-lg p-3 space-y-4">
          {groups.map((group) => {
            const groupFiles = files.filter((f) => f.group === group.id);
            return (
              <div key={group.id}>
                <p className="px-2 pb-1.5 text-xs font-semibold text-slate-500">
                  {group.title}
                </p>
                <div className="space-y-0.5">
                  {groupFiles.map((file) => {
                    const isSelected = file.id === activeFile.id;
                    const meta = fileDiffMeta.get(file.id);
                    const Icon = file.group === 'docs' ? FileText : FileCode2;
                    return (
                      <button
                        key={file.id}
                        type="button"
                        aria-current={isSelected ? 'true' : undefined}
                        onClick={() => onSelectFile(file.id)}
                        className={`w-full flex items-center justify-between gap-2 px-2 py-2 rounded-md text-left text-xs transition-colors focus-visible:outline-2 focus-visible:outline-blue-700 ${
                          isSelected
                            ? 'bg-blue-50 text-blue-800 font-semibold'
                            : 'text-slate-700 hover:bg-slate-100'
                        }`}
                      >
                        <span className="flex items-center gap-1.5 min-w-0">
                          <Icon className="w-3.5 h-3.5 shrink-0 opacity-70" aria-hidden="true" />
                          <span className="font-mono text-[11.5px] truncate">{file.label}</span>
                        </span>
                        {meta && (
                          <span className="font-mono text-[11px] tabular-nums shrink-0 flex items-center gap-1">
                            <span className="text-emerald-700">+{meta.added}</span>
                            <span className="text-red-700">-{meta.removed}</span>
                          </span>
                        )}
                      </button>
                    );
                  })}
                </div>
              </div>
            );
          })}
        </div>

        {/* Code & Diff Panel */}
        <div className="bg-white border border-slate-200 rounded-lg overflow-hidden min-w-0">
          {/* File header */}
          <div className="px-5 py-4 border-b border-slate-200 space-y-3">
            <div className="space-y-1.5">
              <div className="flex flex-wrap items-center justify-between gap-3">
                <h2 className="font-mono text-sm font-semibold text-slate-900 truncate">
                  disk-health/{activeFile.path}
                </h2>
                <div className="flex items-center gap-2 shrink-0">
                  <button
                    type="button"
                    onClick={handleCopy}
                    className="inline-flex items-center gap-1.5 px-3 py-1.5 text-xs font-medium text-slate-700 bg-white border border-slate-200 rounded-md hover:bg-slate-50 transition-colors whitespace-nowrap shrink-0 focus-visible:outline-2 focus-visible:outline-blue-700"
                  >
                    {copiedId === activeFile.id ? (
                      <>
                        <Check className="w-3.5 h-3.5 text-emerald-600" aria-hidden="true" />
                        Copied
                      </>
                    ) : (
                      <>
                        <Copy className="w-3.5 h-3.5 text-slate-500" aria-hidden="true" />
                        Copy Fixed File
                      </>
                    )}
                  </button>
                  <button
                    type="button"
                    onClick={() => void downloadSingleFixedFile(activeFile)}
                    className="inline-flex items-center gap-1.5 px-3 py-1.5 text-xs font-medium text-slate-700 bg-white border border-slate-200 rounded-md hover:bg-slate-50 transition-colors whitespace-nowrap shrink-0 focus-visible:outline-2 focus-visible:outline-blue-700"
                  >
                    <Download className="w-3.5 h-3.5 text-slate-500" aria-hidden="true" />
                    Download
                  </button>
                </div>
              </div>
              <p className="text-xs text-slate-600 leading-relaxed">
                {activeFile.summary}
              </p>
            </div>

            {/* Sub-toolbar */}
            <div className="flex flex-wrap items-center justify-between gap-3 pt-1">
              <div className="inline-flex items-center p-1 bg-slate-100 rounded-lg">
                {(
                  [
                    { id: 'diff', label: 'Unified Diff' },
                    { id: 'fixed', label: 'Fixed Source (v2.3.83)' },
                    { id: 'original', label: 'Original Uploaded' },
                  ] as const
                ).map((mode) => (
                  <button
                    key={mode.id}
                    type="button"
                    aria-pressed={viewMode === mode.id}
                    onClick={() => setViewMode(mode.id)}
                    className={`px-3 py-1.5 text-xs font-medium rounded-md transition-colors whitespace-nowrap shrink-0 focus-visible:outline-2 focus-visible:outline-blue-700 ${
                      viewMode === mode.id
                        ? 'bg-white text-slate-900 shadow-xs'
                        : 'text-slate-600 hover:text-slate-900'
                    }`}
                  >
                    {mode.label}
                  </button>
                ))}
              </div>

              <div className="flex items-center gap-4 text-xs text-slate-500 font-mono tabular-nums">
                {viewMode === 'diff' && (
                  <label className="inline-flex items-center gap-2 font-sans text-xs text-slate-600 cursor-pointer select-none">
                    <input
                      type="checkbox"
                      checked={changesOnly}
                      onChange={(e) => setChangesOnly(e.target.checked)}
                      className="rounded border-slate-300 text-blue-700 focus:ring-blue-600"
                    />
                    Changed hunks only
                  </label>
                )}
                <span>
                  <span className="text-emerald-700 font-medium">+{diffStats.added}</span>
                  {' / '}
                  <span className="text-red-700 font-medium">-{diffStats.removed}</span>
                </span>
                <span>{activeFile.lineEndings.toUpperCase()}</span>
              </div>
            </div>
          </div>

          {/* Code viewport */}
          <div className="overflow-x-auto max-h-[620px] overflow-y-auto bg-slate-950 text-slate-100">
            {viewMode === 'diff' ? (
              <table className="w-full border-collapse font-mono text-xs leading-6">
                <tbody>
                  {visibleDiffLines.map((line, index) => {
                    const rowClass =
                      line.type === 'added'
                        ? 'bg-emerald-950/60 text-emerald-100'
                        : line.type === 'removed'
                        ? 'bg-red-950/60 text-red-200'
                        : 'text-slate-300';
                    const marker =
                      line.type === 'added' ? '+' : line.type === 'removed' ? '-' : ' ';
                    const markerClass =
                      line.type === 'added'
                        ? 'text-emerald-400'
                        : line.type === 'removed'
                        ? 'text-red-400'
                        : 'text-slate-600';
                    return (
                      <tr key={index} className={rowClass}>
                        <td className="w-11 px-2.5 text-right select-none text-slate-500 tabular-nums border-r border-slate-800/80">
                          {line.oldLineNumber ?? ''}
                        </td>
                        <td className="w-11 px-2.5 text-right select-none text-slate-500 tabular-nums border-r border-slate-800/80">
                          {line.newLineNumber ?? ''}
                        </td>
                        <td className={`w-6 text-center select-none font-semibold ${markerClass}`}>
                          {marker}
                        </td>
                        <td className="pr-4 whitespace-pre">{line.text || ' '}</td>
                      </tr>
                    );
                  })}
                </tbody>
              </table>
            ) : (
              <table className="w-full border-collapse font-mono text-xs leading-6">
                <tbody>
                  {sourceLines.map((line, idx) => (
                    <tr key={idx} className="hover:bg-slate-900/70">
                      <td className="w-12 px-3 text-right select-none text-slate-500 tabular-nums border-r border-slate-800/80">
                        {idx + 1}
                      </td>
                      <td className="pl-4 pr-4 whitespace-pre text-slate-200">{line || ' '}</td>
                    </tr>
                  ))}
                </tbody>
              </table>
            )}
          </div>
        </div>
      </div>
    </div>
  );
}
