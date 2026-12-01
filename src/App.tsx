import { useState } from 'react';
import { Download, Menu } from 'lucide-react';
import { AUDIT_FINDINGS } from './data/findings';
import { TOOLKIT_FILES } from './data/toolkitFiles';
import { ActiveTab } from './types/audit';
import { Sidebar } from './components/Sidebar';
import { FindingsView } from './components/FindingsView';
import { FileInspectorView } from './components/FileInspectorView';
import { SimulatorView } from './components/SimulatorView';
import { ReferenceGuideView } from './components/ReferenceGuideView';
import { downloadFixedToolkitZip } from './utils/exportPackage';

const BREADCRUMB_LABELS: Record<ActiveTab, string> = {
  findings: 'Audit Findings',
  inspector: 'Code & Diffs',
  simulator: 'Dry-Run Validator',
  guide: 'Reference Guide',
};

export default function App() {
  const [activeTab, setActiveTab] = useState<ActiveTab>('findings');
  const [selectedFileId, setSelectedFileId] = useState<string>(TOOLKIT_FILES[0].id);
  const [mobileMenuOpen, setMobileMenuOpen] = useState(false);
  const [downloadingZip, setDownloadingZip] = useState(false);

  const handleInspectFile = (fileId: string) => {
    setSelectedFileId(fileId);
    setActiveTab('inspector');
  };

  const handleDownloadZip = async () => {
    setDownloadingZip(true);
    try {
      await downloadFixedToolkitZip();
    } finally {
      setTimeout(() => setDownloadingZip(false), 300);
    }
  };

  return (
    <div className="min-h-screen flex bg-slate-50 text-slate-900">
      <Sidebar
        activeTab={activeTab}
        onSelectTab={setActiveTab}
        findingsCount={AUDIT_FINDINGS.length}
        filesCount={TOOLKIT_FILES.length}
        mobileOpen={mobileMenuOpen}
        onCloseMobile={() => setMobileMenuOpen(false)}
      />

      <div className="flex-1 min-w-0 flex flex-col">
        {/* Top bar: contextual breadcrumb on left, 1 primary action on right */}
        <header className="no-print sticky top-0 z-20 h-16 bg-white/95 backdrop-blur border-b border-slate-200 px-4 sm:px-6 lg:px-8 flex items-center justify-between gap-4">
          <div className="flex items-center gap-3 min-w-0">
            <button
              type="button"
              onClick={() => setMobileMenuOpen(true)}
              aria-label="Open navigation menu"
              className="lg:hidden inline-flex items-center justify-center w-10 h-10 -ml-2 rounded-md text-slate-600 hover:bg-slate-100 focus-visible:outline-2 focus-visible:outline-blue-700"
            >
              <Menu className="w-5 h-5" />
            </button>
            <nav aria-label="Breadcrumb" className="flex items-center gap-2 text-sm min-w-0">
              <span className="text-slate-500 whitespace-nowrap hidden sm:inline">
                disk-health
              </span>
              <span aria-hidden="true" className="text-slate-300 hidden sm:inline">
                /
              </span>
              <span className="font-semibold text-slate-900 truncate">
                {BREADCRUMB_LABELS[activeTab]}
              </span>
            </nav>
          </div>

          <button
            type="button"
            onClick={() => void handleDownloadZip()}
            disabled={downloadingZip}
            className="inline-flex items-center gap-2 px-4 py-2 text-xs font-semibold text-white bg-blue-700 rounded-md hover:bg-blue-800 disabled:opacity-60 transition-colors whitespace-nowrap shrink-0 focus-visible:outline-2 focus-visible:outline-offset-2 focus-visible:outline-blue-700"
          >
            <Download className="w-3.5 h-3.5" aria-hidden="true" />
            {downloadingZip ? 'Building ZIP...' : 'Download Fixed ZIP'}
          </button>
        </header>

        <main className="flex-1 px-4 sm:px-6 lg:px-8 py-6 max-w-6xl w-full mx-auto">
          {activeTab === 'findings' && (
            <FindingsView findings={AUDIT_FINDINGS} onInspectFile={handleInspectFile} />
          )}
          {activeTab === 'inspector' && (
            <FileInspectorView
              files={TOOLKIT_FILES}
              selectedFileId={selectedFileId}
              onSelectFile={setSelectedFileId}
            />
          )}
          {activeTab === 'simulator' && <SimulatorView />}
          {activeTab === 'guide' && <ReferenceGuideView />}
        </main>
      </div>
    </div>
  );
}
