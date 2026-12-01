import {
  FileCode2,
  ShieldAlert,
  PlayCircle,
  BookOpen,
  X,
} from 'lucide-react';
import { ActiveTab } from '../types/audit';

interface SidebarProps {
  activeTab: ActiveTab;
  onSelectTab: (tab: ActiveTab) => void;
  findingsCount: number;
  filesCount: number;
  mobileOpen: boolean;
  onCloseMobile: () => void;
}

const NAV_ITEMS: Array<{
  id: ActiveTab;
  label: string;
  description: string;
  icon: typeof ShieldAlert;
}> = [
  {
    id: 'findings',
    label: 'Audit Findings',
    description: '12 verified bugs fixed',
    icon: ShieldAlert,
  },
  {
    id: 'inspector',
    label: 'Code & Diffs',
    description: '10 patched files',
    icon: FileCode2,
  },
  {
    id: 'simulator',
    label: 'Dry-Run Validator',
    description: 'v2.3.81 vs v2.3.83',
    icon: PlayCircle,
  },
  {
    id: 'guide',
    label: 'Reference Guide',
    description: 'Flowchart & specs',
    icon: BookOpen,
  },
];

export function Sidebar({
  activeTab,
  onSelectTab,
  findingsCount,
  filesCount,
  mobileOpen,
  onCloseMobile,
}: SidebarProps) {
  const navContent = (
    <div className="flex h-full flex-col bg-white border-r border-slate-200">
      <div className="flex items-center justify-between px-5 h-16 border-b border-slate-200">
        <div className="min-w-0">
          <p className="font-display text-sm font-bold tracking-tight text-slate-900 truncate">
            Disk Health Audit
          </p>
          <p className="text-xs text-slate-500 font-mono tabular-nums truncate">
            v2.3.81/82 → v2.3.83
          </p>
        </div>
        <button
          type="button"
          onClick={onCloseMobile}
          aria-label="Close navigation menu"
          className="lg:hidden inline-flex items-center justify-center w-10 h-10 rounded-md text-slate-600 hover:bg-slate-100 focus-visible:outline-2 focus-visible:outline-blue-700"
        >
          <X className="w-5 h-5" />
        </button>
      </div>

      <nav aria-label="Workspace sections" className="flex-1 px-3 py-4 space-y-1">
        {NAV_ITEMS.map((item) => {
          const Icon = item.icon;
          const isActive = activeTab === item.id;
          const metaText =
            item.id === 'findings'
              ? `${findingsCount} defects resolved`
              : item.id === 'inspector'
              ? `${filesCount} files updated`
              : item.description;
          return (
            <button
              key={item.id}
              type="button"
              aria-current={isActive ? 'page' : undefined}
              onClick={() => {
                onSelectTab(item.id);
                onCloseMobile();
              }}
              className={`w-full flex items-start gap-3 px-3 py-2.5 rounded-lg text-left transition-colors duration-100 focus-visible:outline-2 focus-visible:outline-blue-700 ${
                isActive
                  ? 'bg-blue-50 text-blue-800 font-semibold'
                  : 'text-slate-700 hover:bg-slate-100 hover:text-slate-900'
              }`}
            >
              <Icon
                className={`w-4 h-4 mt-0.5 shrink-0 ${
                  isActive ? 'text-blue-700' : 'text-slate-400'
                }`}
                aria-hidden="true"
              />
              <span className="min-w-0 flex-1">
                <span className="block text-sm font-medium leading-tight whitespace-nowrap truncate">
                  {item.label}
                </span>
                <span
                  className={`block text-xs mt-0.5 truncate ${
                    isActive ? 'text-blue-700/80' : 'text-slate-500'
                  }`}
                >
                  {metaText}
                </span>
              </span>
            </button>
          );
        })}
      </nav>

      <div className="px-5 py-4 border-t border-slate-200 text-xs text-slate-500 space-y-1.5">
        <p className="font-medium text-slate-700">Target Runtime</p>
        <p>Windows 10 &amp; Windows 11</p>
        <p className="font-mono text-[11px] text-slate-500">PS 5.1 / 7.x · StrictMode 2.0</p>
      </div>
    </div>
  );

  return (
    <>
      <aside className="hidden lg:block w-64 shrink-0 no-print">{navContent}</aside>

      {mobileOpen && (
        <div className="fixed inset-0 z-40 lg:hidden flex no-print" role="dialog" aria-modal="true" aria-label="Navigation menu">
          <div
            className="fixed inset-0 bg-slate-900/40"
            onClick={onCloseMobile}
            aria-hidden="true"
          />
          <div className="relative z-10 w-64 max-w-[82vw] h-full">{navContent}</div>
        </div>
      )}
    </>
  );
}
