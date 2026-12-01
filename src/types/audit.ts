export type Severity = 'critical' | 'high' | 'medium';

export type FindingCategory =
  | 'Runtime Crash'
  | 'False Negative'
  | 'Logic & Telemetry'
  | 'Localization'
  | 'Documentation Drift';

export type FileGroup = 'orchestrator' | 'components' | 'docs';

export interface ToolkitFile {
  id: string;
  /** Relative path inside disk-health/ archive */
  path: string;
  label: string;
  group: FileGroup;
  language: 'cmd' | 'powershell' | 'markdown' | 'text';
  lineEndings: 'crlf' | 'lf';
  summary: string;
  originalContent: string;
  fixedContent: string;
}

export interface AuditFinding {
  id: string;
  title: string;
  severity: Severity;
  category: FindingCategory;
  fileId: string;
  filePath: string;
  lineRef: string;
  rootCause: string;
  impact: string;
  fixApplied: string;
  referenceLabel: string;
  referenceUrl: string;
}

export type DiffLineType = 'context' | 'added' | 'removed';

export interface DiffLine {
  type: DiffLineType;
  oldLineNumber: number | null;
  newLineNumber: number | null;
  text: string;
}

export interface DiffStats {
  added: number;
  removed: number;
  unchanged: number;
}

export interface SimulatedDisk {
  deviceId: string;
  friendlyName: string;
  mediaType: string;
  busType: string;
  sizeGB: number | null;
  healthStatus: 'Healthy' | 'Warning' | 'Unhealthy';
  operationalStatus: string[];
  smartSupported: boolean;
  temperature: number | null;
  temperatureMax: number | null;
  wear: number | null;
  readErrors: number | null;
  writeErrors: number | null;
  powerOnHours: number | null;
}

export interface SimulatedVolume {
  driveLetter: string;
  fileSystem: string;
  capacityGB: number | null;
  freeGB: number | null;
  win32DirtyBit: boolean | null;
  fsutilSaysDirty: boolean | null;
  isBitLockerLocked?: boolean;
}

export interface SimulatedEvent {
  provider: string;
  id: number;
  level: 1 | 2 | 3 | 4;
  daysAgo: number;
}

export interface SimulationScenario {
  id: string;
  name: string;
  description: string;
  sharedFolderPresent: boolean;
  locale: 'en-US' | 'de-DE';
  systemDrive: string;
  disks: SimulatedDisk[];
  volumes: SimulatedVolume[];
  bitLocker: {
    cimAvailable: boolean;
    protectionStatus: 0 | 1 | 2;
    conversionStatus: 0 | 1 | 2 | 3 | 4 | 5;
    percentageEncrypted: number;
  };
  systemLogNonStorageEventCount: number;
  storageEvents: SimulatedEvent[];
  eventLogAccessDenied?: boolean;
  chkdskExitCode: number;
  chkdskWritesStderr?: boolean;
}

export interface StageOutcome {
  stage: number;
  title: string;
  status: 'pass' | 'warn' | 'crit' | 'info' | 'crash';
  lines: string[];
}

export interface SimulationRunResult {
  version: 'v2.3.81' | 'v2.3.83';
  exitCode: 0 | 1 | 2;
  critCount: number;
  warnCount: number;
  crashed: boolean;
  crashMessage?: string;
  stages: StageOutcome[];
}

export type ActiveTab = 'findings' | 'inspector' | 'simulator' | 'guide';
