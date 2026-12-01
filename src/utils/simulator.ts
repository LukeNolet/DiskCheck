import { SimulationRunResult, SimulationScenario, StageOutcome } from '../types/audit';

export const SIMULATION_SCENARIOS: SimulationScenario[] = [
  {
    id: 'event-crowding-whea',
    name: 'Event Log Crowding + Fatal WHEA / Bad Block',
    description:
      'A workstation has 420 routine Kernel-General (1) and WindowsUpdateClient (19) System events plus 3 fatal disk bad-block (ID 7) and Microsoft-Windows-Ntfs corruption (ID 55) events from 5 days ago.',
    sharedFolderPresent: true,
    locale: 'en-US',
    systemDrive: 'C:',
    disks: [
      {
        deviceId: '0',
        friendlyName: 'Samsung SSD 980 PRO 1TB',
        mediaType: 'SSD',
        busType: 'NVMe',
        sizeGB: 931.5,
        healthStatus: 'Healthy',
        operationalStatus: ['OK'],
        smartSupported: true,
        temperature: 41,
        temperatureMax: 78,
        wear: 12,
        readErrors: 0,
        writeErrors: 0,
        powerOnHours: 3420,
      },
    ],
    volumes: [
      {
        driveLetter: 'C:',
        fileSystem: 'NTFS',
        capacityGB: 930.2,
        freeGB: 412.6,
        win32DirtyBit: false,
        fsutilSaysDirty: false,
      },
    ],
    bitLocker: {
      cimAvailable: true,
      protectionStatus: 1,
      conversionStatus: 1,
      percentageEncrypted: 100,
    },
    systemLogNonStorageEventCount: 420,
    storageEvents: [
      { provider: 'disk', id: 7, level: 2, daysAgo: 5 },
      { provider: 'Microsoft-Windows-Ntfs', id: 55, level: 2, daysAgo: 4 },
      { provider: 'Microsoft-Windows-WHEA-Logger', id: 18, level: 1, daysAgo: 3 },
    ],
    chkdskExitCode: 0,
  },
  {
    id: 'standalone-no-shared',
    name: 'Standalone Folder Launch (No ../shared/ Directory)',
    description:
      'Technician copies only the disk-health/ folder onto a USB drive and runs Invoke-SafeDiskHealthCheck.cmd without the parent toolkit ../shared/ directory.',
    sharedFolderPresent: false,
    locale: 'en-US',
    systemDrive: 'C:',
    disks: [
      {
        deviceId: '0',
        friendlyName: 'WD Black SN850X 2TB',
        mediaType: 'SSD',
        busType: 'NVMe',
        sizeGB: 1863.0,
        healthStatus: 'Healthy',
        operationalStatus: ['OK'],
        smartSupported: true,
        temperature: 38,
        temperatureMax: 80,
        wear: 4,
        readErrors: 0,
        writeErrors: 0,
        powerOnHours: 980,
      },
    ],
    volumes: [
      {
        driveLetter: 'C:',
        fileSystem: 'NTFS',
        capacityGB: 1861.5,
        freeGB: 1204.2,
        win32DirtyBit: false,
        fsutilSaysDirty: false,
      },
    ],
    bitLocker: {
      cimAvailable: true,
      protectionStatus: 1,
      conversionStatus: 1,
      percentageEncrypted: 100,
    },
    systemLogNonStorageEventCount: 80,
    storageEvents: [],
    chkdskExitCode: 0,
  },
  {
    id: 'predictive-wear-locked-bl',
    name: 'Predictive Failure + 96% Wear + Locked Volume + chkdsk stderr',
    description:
      'Multi-disk workstation with Predictive Failure OperationalStatus, 96% SSD wear + 72C heat, a BitLocker-locked secondary drive D:, and chkdsk /scan writing to stderr before returning Exit 3.',
    sharedFolderPresent: true,
    locale: 'en-US',
    systemDrive: 'C:',
    disks: [
      {
        deviceId: '0',
        friendlyName: 'SK hynix PC711 512GB',
        mediaType: 'SSD',
        busType: 'NVMe',
        sizeGB: 476.9,
        healthStatus: 'Healthy',
        operationalStatus: ['Predictive Failure'],
        smartSupported: true,
        temperature: 72,
        temperatureMax: 75,
        wear: 96,
        readErrors: null,
        writeErrors: null,
        powerOnHours: 24110,
      },
      {
        deviceId: '10',
        friendlyName: 'Crucial MX500 2TB',
        mediaType: 'SSD',
        busType: 'SATA',
        sizeGB: 1863.0,
        healthStatus: 'Healthy',
        operationalStatus: ['OK'],
        smartSupported: true,
        temperature: 34,
        temperatureMax: 70,
        wear: 18,
        readErrors: 0,
        writeErrors: 0,
        powerOnHours: 6200,
      },
      {
        deviceId: '2',
        friendlyName: 'Seagate IronWolf 4TB',
        mediaType: 'HDD',
        busType: 'SATA',
        sizeGB: 3726.0,
        healthStatus: 'Healthy',
        operationalStatus: ['OK'],
        smartSupported: true,
        temperature: 37,
        temperatureMax: 60,
        wear: null,
        readErrors: 0,
        writeErrors: 0,
        powerOnHours: 14500,
      },
    ],
    volumes: [
      {
        driveLetter: 'C:',
        fileSystem: 'NTFS',
        capacityGB: 475.5,
        freeGB: 112.0,
        win32DirtyBit: null,
        fsutilSaysDirty: true,
      },
      {
        driveLetter: 'D:',
        fileSystem: 'Unknown',
        capacityGB: null,
        freeGB: null,
        win32DirtyBit: null,
        fsutilSaysDirty: null,
        isBitLockerLocked: true,
      },
    ],
    bitLocker: {
      cimAvailable: true,
      protectionStatus: 1,
      conversionStatus: 1,
      percentageEncrypted: 100,
    },
    systemLogNonStorageEventCount: 50,
    storageEvents: [],
    chkdskExitCode: 3,
    chkdskWritesStderr: true,
  },
  {
    id: 'non-english-suspended-bl',
    name: 'German Windows 11 (de-DE) + Suspended BitLocker',
    description:
      'Windows 11 Enterprise in German locale where manage-bde outputs localized text and BitLocker encryption is 100% encrypted but Protection is Off (Suspended).',
    sharedFolderPresent: true,
    locale: 'de-DE',
    systemDrive: 'C:',
    disks: [
      {
        deviceId: '0',
        friendlyName: 'KIOXIA KXG70ZNV512G',
        mediaType: 'SSD',
        busType: 'NVMe',
        sizeGB: 476.9,
        healthStatus: 'Healthy',
        operationalStatus: ['OK'],
        smartSupported: true,
        temperature: 43,
        temperatureMax: 80,
        wear: 9,
        readErrors: 0,
        writeErrors: 0,
        powerOnHours: 2810,
      },
    ],
    volumes: [
      {
        driveLetter: 'C:',
        fileSystem: 'NTFS',
        capacityGB: 475.5,
        freeGB: 210.4,
        win32DirtyBit: false,
        fsutilSaysDirty: false,
      },
    ],
    bitLocker: {
      cimAvailable: true,
      protectionStatus: 0,
      conversionStatus: 1,
      percentageEncrypted: 100,
    },
    systemLogNonStorageEventCount: 30,
    storageEvents: [],
    chkdskExitCode: 0,
  },
  {
    id: 'healthy-workstation',
    name: 'Healthy Windows 11 NVMe Workstation (Baseline)',
    description:
      'Nominal workstation with healthy NVMe SSD, 39C temperature, 6% wear, clean NTFS dirty bit, active BitLocker protection, 0 storage events, and chkdsk /scan Exit 0.',
    sharedFolderPresent: true,
    locale: 'en-US',
    systemDrive: 'C:',
    disks: [
      {
        deviceId: '0',
        friendlyName: 'Samsung PM9A1 1TB',
        mediaType: 'SSD',
        busType: 'NVMe',
        sizeGB: 931.5,
        healthStatus: 'Healthy',
        operationalStatus: ['OK'],
        smartSupported: true,
        temperature: 39,
        temperatureMax: 78,
        wear: 6,
        readErrors: 0,
        writeErrors: 0,
        powerOnHours: 1420,
      },
    ],
    volumes: [
      {
        driveLetter: 'C:',
        fileSystem: 'NTFS',
        capacityGB: 930.2,
        freeGB: 618.4,
        win32DirtyBit: false,
        fsutilSaysDirty: false,
      },
    ],
    bitLocker: {
      cimAvailable: true,
      protectionStatus: 1,
      conversionStatus: 1,
      percentageEncrypted: 100,
    },
    systemLogNonStorageEventCount: 40,
    storageEvents: [],
    chkdskExitCode: 0,
  },
];

type SimulatorVersion = 'v2.3.81' | 'v2.3.83';

interface StageDelta {
  outcome: StageOutcome;
  critCount: number;
  warnCount: number;
  crashMessage?: string;
}

const OP_CRITICAL_PATTERN = /Predictive Failure|Error|Lost Communication|No Contact|Aborted|Stopped/i;
const OP_WARNING_PATTERN = /Degraded|Stressed|Starting|Stopping|In Service|Unknown/i;
const LEGACY_STORAGE_PROVIDER_PATTERN = /^(disk|ntfs|stornvme|storahci|volsnap|Microsoft-Windows-WHEA-Logger)$/i;
const FIXED_STORAGE_PROVIDER_PATTERN =
  /^(disk|Ntfs|Microsoft-Windows-Ntfs|stornvme|storahci|volsnap|Microsoft-Windows-WHEA-Logger)$/i;
const NTFS_PROVIDER_PATTERN = /^(ntfs|microsoft-windows-ntfs)$/i;

const BITLOCKER_PROTECTION_LABELS: Record<number, string> = {
  0: 'Protection Off',
  1: 'Protection On',
};

const BITLOCKER_CONVERSION_LABELS: Record<number, string> = {
  0: 'Fully Decrypted',
  1: 'Fully Encrypted',
  2: 'Encryption In Progress',
  3: 'Decryption In Progress',
  4: 'Encryption Paused',
  5: 'Decryption Paused',
};

const CHKDSK_EXIT_MEANINGS: Record<number, string> = {
  1: 'Errors were found and fixed (or online spot-fix queued)',
  2: 'Disk cleanup performed or needed (/f not specified)',
  3: 'Could not check disk or errors could not be fixed without /f',
};

function escalateStatus(
  current: StageOutcome['status'],
  next: 'pass' | 'warn' | 'crit'
): StageOutcome['status'] {
  if (next === 'crit' || current === 'crit') return 'crit';
  if (next === 'warn' || current === 'warn') return 'warn';
  return current;
}

function roundPercent(free: number, capacity: number): number {
  return Math.round((free / capacity) * 1000) / 10;
}

function sortDisksForVersion(
  disks: SimulationScenario['disks'],
  version: SimulatorVersion
): SimulationScenario['disks'] {
  return version === 'v2.3.83'
    ? [...disks].sort((a, b) => Number(a.deviceId) - Number(b.deviceId))
    : [...disks].sort((a, b) => a.deviceId.localeCompare(b.deviceId));
}

function evaluatePhysicalDisksStage(
  disks: SimulationScenario['disks'],
  version: SimulatorVersion
): StageDelta {
  const lines: string[] = [];
  let status: StageOutcome['status'] = 'pass';
  let critCount = 0;
  let warnCount = 0;

  for (const d of disks) {
    const opStr = d.operationalStatus.join(', ');

    if (version === 'v2.3.81') {
      if (d.healthStatus === 'Warning') {
        warnCount++;
        status = escalateStatus(status, 'warn');
      } else if (d.healthStatus !== 'Healthy') {
        critCount++;
        status = 'crit';
      }
      lines.push(
        `Disk ${d.deviceId} | ${d.friendlyName} | ${d.mediaType}/${d.busType} | ${d.sizeGB ?? 0} GB | Health=${d.healthStatus} | Op=${opStr}`
      );
      continue;
    }

    const opCrit = d.operationalStatus.some((s) => OP_CRITICAL_PATTERN.test(s));
    const opWarn = d.operationalStatus.some((s) => OP_WARNING_PATTERN.test(s));
    const isCritical = (d.healthStatus !== 'Healthy' && d.healthStatus !== 'Warning') || opCrit;
    const isWarning = !isCritical && (d.healthStatus === 'Warning' || opWarn);

    if (isCritical) {
      critCount++;
      status = 'crit';
    } else if (isWarning) {
      warnCount++;
      status = escalateStatus(status, 'warn');
    }

    const sizeDisp = d.sizeGB !== null ? `${d.sizeGB} GB` : 'Size N/A';
    lines.push(
      `Disk ${d.deviceId} | ${d.friendlyName} | ${d.mediaType}/${d.busType} | ${sizeDisp} | Health=${d.healthStatus} | Op=${opStr}`
    );
  }

  return {
    outcome: { stage: 1, title: 'Physical Disks (Storage Subsystem)', status, lines },
    critCount,
    warnCount,
  };
}

function evaluateSmartDiskLegacy(
  d: SimulationScenario['disks'][number]
): { line: string; crit: number; warn: number } {
  const rErr = d.readErrors ?? 0; // v2.3.81 fabricated 0 for null
  const wErr = d.writeErrors ?? 0;
  const wear = d.wear ?? 'N/A';
  const temp = d.temperature ?? 'N/A';

  let crit = 0;
  let warn = 0;
  if (rErr > 0 || wErr > 0) {
    crit = 1;
  } else if (typeof wear === 'number' && wear >= 80) {
    warn = 1;
  } else if (typeof temp === 'number' && temp >= 65) {
    warn = 1;
  }

  return {
    line: `Disk ${d.deviceId} (${d.friendlyName}): Temp=${temp}C | Wear=${wear}% | ReadErr=${rErr} | WriteErr=${wErr} | PowerOnHrs=${d.powerOnHours ?? 'N/A'}`,
    crit,
    warn,
  };
}

function evaluateSmartDiskFixed(
  d: SimulationScenario['disks'][number]
): { line: string; crit: number; warn: number } {
  const notes: string[] = [];
  let crit = 0;
  let warn = 0;

  if (d.readErrors !== null && d.readErrors > 0) {
    crit++;
    notes.push('Uncorrected Read Errors');
  }
  if (d.writeErrors !== null && d.writeErrors > 0) {
    crit++;
    notes.push('Uncorrected Write Errors');
  }
  if (d.wear !== null && d.wear >= 95) {
    crit++;
    notes.push('Critical Wear >=95%');
  } else if (d.wear !== null && d.wear >= 80) {
    warn++;
    notes.push('Elevated Wear >=80%');
  }

  if (d.temperature !== null && d.temperature > 0) {
    const hasTempMax = (d.temperatureMax ?? 0) > 0;
    const critT = hasTempMax ? (d.temperatureMax as number) : 75;
    const warnT = hasTempMax && (d.temperatureMax as number) - 10 < 65 ? (d.temperatureMax as number) - 10 : 65;

    if (d.temperature >= critT) {
      crit++;
      notes.push('Over-Temperature');
    } else if (d.temperature >= warnT) {
      warn++;
      notes.push('High Temperature');
    }
  }

  const tempDisp = d.temperature !== null && d.temperature > 0 ? `${d.temperature}C` : 'N/A';
  const wearDisp = d.wear !== null ? `${d.wear}%` : 'N/A';
  const rDisp = d.readErrors !== null ? String(d.readErrors) : 'N/A';
  const wDisp = d.writeErrors !== null ? String(d.writeErrors) : 'N/A';
  const noteStr = notes.length > 0 ? ` [${notes.join(', ')}]` : '';

  return {
    line: `Disk ${d.deviceId} (${d.friendlyName}): Temp=${tempDisp} | Wear=${wearDisp} | ReadErr=${rDisp} | WriteErr=${wDisp} | PowerOnHrs=${d.powerOnHours ?? 'N/A'}${noteStr}`,
    crit,
    warn,
  };
}

function evaluateSmartStage(
  disks: SimulationScenario['disks'],
  version: SimulatorVersion
): StageDelta {
  const lines: string[] = [];
  let status: StageOutcome['status'] = 'pass';
  let critCount = 0;
  let warnCount = 0;

  for (const d of disks) {
    if (!d.smartSupported) {
      lines.push(`Disk ${d.deviceId} (${d.friendlyName}): Reliability counters unsupported by controller.`);
      continue;
    }

    const res = version === 'v2.3.81' ? evaluateSmartDiskLegacy(d) : evaluateSmartDiskFixed(d);
    critCount += res.crit;
    warnCount += res.warn;
    if (res.crit > 0) status = 'crit';
    else if (res.warn > 0) status = escalateStatus(status, 'warn');
    lines.push(res.line);
  }

  return {
    outcome: { stage: 2, title: 'Storage Reliability Counters (SMART)', status, lines },
    critCount,
    warnCount,
  };
}

function evaluateVolumeLegacy(
  v: SimulationScenario['volumes'][number]
): { line: string; crit: number; warn: number } {
  const capGB = v.capacityGB ?? 0;
  const freeGB = v.freeGB ?? 0;
  const pct = capGB > 0 ? roundPercent(freeGB, capGB) : 0;

  let crit = 0;
  let warn = 0;
  if (v.win32DirtyBit === true || pct < 10) {
    crit = 1;
  } else if (pct < 15) {
    warn = 1;
  }

  const dbDisp = v.win32DirtyBit === null ? 'Unverified' : String(v.win32DirtyBit);
  return {
    line: `${v.driveLetter} [${v.fileSystem}] | Free=${freeGB} GB / ${capGB} GB (${pct}%) | DirtyBit=${dbDisp}`,
    crit,
    warn,
  };
}

function resolveDirtyBitState(v: SimulationScenario['volumes'][number]): {
  dirty: boolean | null;
  source: string;
} {
  if (v.fsutilSaysDirty === true) {
    return {
      dirty: true,
      source: v.win32DirtyBit !== null ? 'Win32_Volume+fsutil' : 'fsutil',
    };
  }
  if (v.win32DirtyBit !== null) {
    return { dirty: v.win32DirtyBit, source: 'Win32_Volume' };
  }
  if (v.fsutilSaysDirty === false) {
    return { dirty: false, source: 'fsutil' };
  }
  return { dirty: null, source: 'Unverified' };
}

function evaluateVolumeFixed(
  v: SimulationScenario['volumes'][number]
): { line: string; crit: number; warn: number } {
  const { dirty, source } = resolveDirtyBitState(v);
  let crit = dirty === true ? 1 : 0;
  let warn = 0;

  const hasCap = v.capacityGB !== null && v.capacityGB > 0 && v.freeGB !== null;
  const pct = hasCap ? roundPercent(v.freeGB as number, v.capacityGB as number) : null;

  if (pct !== null && pct < 10) {
    crit++;
  } else if (pct !== null && pct < 15) {
    warn++;
  }

  const capDisp =
    pct !== null
      ? `Free=${v.freeGB} GB / ${v.capacityGB} GB (${pct}%)`
      : 'Capacity unavailable (locked or RAW volume)';
  const dbDisp = dirty === null ? 'Unverified' : String(dirty);

  return {
    line: `${v.driveLetter} [${v.fileSystem}] | ${capDisp} | DirtyBit=${dbDisp} (${source})`,
    crit,
    warn,
  };
}

function evaluateVolumesStage(
  volumes: SimulationScenario['volumes'],
  version: SimulatorVersion
): StageDelta {
  const lines: string[] = [];
  let status: StageOutcome['status'] = 'pass';
  let critCount = 0;
  let warnCount = 0;

  for (const v of volumes) {
    const res = version === 'v2.3.81' ? evaluateVolumeLegacy(v) : evaluateVolumeFixed(v);
    critCount += res.crit;
    warnCount += res.warn;
    if (res.crit > 0) status = 'crit';
    else if (res.warn > 0) status = escalateStatus(status, 'warn');
    lines.push(res.line);
  }

  return {
    outcome: { stage: 3, title: 'Fixed Volumes & NTFS Dirty Bit', status, lines },
    critCount,
    warnCount,
  };
}

function evaluateBitLockerStage(
  scenario: SimulationScenario,
  version: SimulatorVersion
): StageDelta {
  const title = 'BitLocker / Device Encryption Status';
  const { protectionStatus, conversionStatus, percentageEncrypted } = scenario.bitLocker;

  if (version === 'v2.3.81') {
    const line =
      scenario.locale !== 'en-US'
        ? `${scenario.systemDrive} Status unavailable (English manage-bde regex missed ${scenario.locale} output)`
        : `${scenario.systemDrive} Protection Status: ${protectionStatus === 1 ? 'Protection On' : 'Protection Off'} | Percentage Encrypted: ${percentageEncrypted}%`;
    return {
      outcome: { stage: 4, title, status: 'info', lines: [line] },
      critCount: 0,
      warnCount: 0,
    };
  }

  const pTxt = BITLOCKER_PROTECTION_LABELS[protectionStatus] ?? 'Protection Unknown';
  const cTxt = BITLOCKER_CONVERSION_LABELS[conversionStatus] ?? 'Status Unknown';
  const isSuspendedOrPaused =
    ([1, 2, 4, 5].includes(conversionStatus) && protectionStatus === 0) ||
    [4, 5].includes(conversionStatus);

  const baseLine = `${scenario.systemDrive} ${pTxt} | ${cTxt} (${percentageEncrypted}%)`;
  if (isSuspendedOrPaused) {
    return {
      outcome: {
        stage: 4,
        title,
        status: 'warn',
        lines: [`${baseLine} [WARN: Encrypted volume protection suspended or paused]`],
      },
      critCount: 0,
      warnCount: 1,
    };
  }

  return {
    outcome: { stage: 4, title, status: 'pass', lines: [baseLine] },
    critCount: 0,
    warnCount: 0,
  };
}

function isCriticalStorageEvent(e: SimulationScenario['storageEvents'][number]): boolean {
  if (e.level > 2) return false;
  if (e.provider.toLowerCase() === 'disk' && e.id === 7) return true;
  if (NTFS_PROVIDER_PATTERN.test(e.provider) && [55, 98, 130].includes(e.id)) return true;
  return e.provider === 'Microsoft-Windows-WHEA-Logger' && [1, 18, 20].includes(e.id);
}

function evaluateStorageEventsStage(
  scenario: SimulationScenario,
  version: SimulatorVersion
): StageDelta {
  const title = 'Event Viewer Storage & WHEA (14 Days)';

  if (version === 'v2.3.81') {
    // v2.3.81 fetches newest 250 System events across ALL providers before Where-Object
    const crowdedOut = scenario.systemLogNonStorageEventCount >= 250;
    const matched =
      scenario.eventLogAccessDenied || crowdedOut
        ? []
        : scenario.storageEvents.filter((e) => LEGACY_STORAGE_PROVIDER_PATTERN.test(e.provider));

    if (matched.length === 0) {
      return {
        outcome: {
          stage: 5,
          title,
          status: 'pass',
          lines: ['[PASS] 0 disk, NTFS, NVMe, AHCI, or WHEA storage errors in the last 14 days.'],
        },
        critCount: 0,
        warnCount: 0,
      };
    }

    return {
      outcome: {
        stage: 5,
        title,
        status: 'warn',
        lines: [
          `[WARN] Found ${matched.length} storage/WHEA event(s) in the last 14 days:`,
          ...matched.map((e) => `  - ${e.provider}, ${e.id} : 1x`),
        ],
      },
      critCount: 0,
      warnCount: 1,
    };
  }

  if (scenario.eventLogAccessDenied) {
    return {
      outcome: {
        stage: 5,
        title,
        status: 'warn',
        lines: ['[WARN] Event Viewer query failed: Access denied to System log.'],
      },
      critCount: 0,
      warnCount: 1,
    };
  }

  const matched = scenario.storageEvents.filter(
    (e) => e.level <= 3 && FIXED_STORAGE_PROVIDER_PATTERN.test(e.provider)
  );
  if (matched.length === 0) {
    return {
      outcome: {
        stage: 5,
        title,
        status: 'pass',
        lines: ['[PASS] 0 disk, NTFS, NVMe, AHCI, VolSnap, or WHEA storage errors in the last 14 days.'],
      },
      critCount: 0,
      warnCount: 0,
    };
  }

  const critEvs = matched.filter(isCriticalStorageEvent);
  const eventLines = matched.map((e) => `  - ${e.provider}, ${e.id} : 1x (${e.daysAgo}d ago)`);

  if (critEvs.length > 0) {
    return {
      outcome: {
        stage: 5,
        title,
        status: 'crit',
        lines: [
          `[CRITICAL] Found ${matched.length} storage/WHEA event(s) (${critEvs.length} critical bad-block, NTFS corruption, or fatal WHEA):`,
          ...eventLines,
        ],
      },
      critCount: 1,
      warnCount: 0,
    };
  }

  return {
    outcome: {
      stage: 5,
      title,
      status: 'warn',
      lines: [
        `[WARN] Found ${matched.length} storage/WHEA warning/error event(s) in the last 14 days:`,
        ...eventLines,
      ],
    },
    critCount: 0,
    warnCount: 1,
  };
}

function evaluateChkdskStage(
  scenario: SimulationScenario,
  version: SimulatorVersion
): StageDelta {
  const title = `Online Non-Destructive NTFS Check (chkdsk ${scenario.systemDrive} /scan)`;
  const sysVol = scenario.volumes.find(
    (v) => v.driveLetter.toUpperCase() === scenario.systemDrive.toUpperCase()
  );
  const fs = sysVol?.fileSystem ?? 'Unknown';

  if (version === 'v2.3.81' && fs === 'NTFS' && scenario.chkdskWritesStderr) {
    return {
      outcome: {
        stage: 6,
        title,
        status: 'crash',
        lines: [
          '[ERROR] Unhandled disk health audit error: NativeCommandError from chkdsk.exe 2>&1 under $ErrorActionPreference = "Stop"',
          'Script aborted into catch{} with Exit Code 1.',
        ],
      },
      critCount: 0,
      warnCount: 0,
      crashMessage:
        'NativeCommandError thrown when chkdsk.exe wrote to stderr under ErrorActionPreference=Stop.',
    };
  }

  if (fs !== 'NTFS') {
    return {
      outcome: {
        stage: 6,
        title,
        status: 'info',
        lines: [`[INFO] Skipped chkdsk /scan (FileSystem=${fs}; /scan is NTFS-only per Microsoft Learn).`],
      },
      critCount: 0,
      warnCount: 0,
    };
  }

  if (scenario.chkdskExitCode === 0) {
    return {
      outcome: {
        stage: 6,
        title,
        status: 'pass',
        lines: [`[PASS] chkdsk ${scenario.systemDrive} /scan completed with 0 errors (ExitCode=0).`],
      },
      critCount: 0,
      warnCount: 0,
    };
  }

  if (version === 'v2.3.81') {
    return {
      outcome: {
        stage: 6,
        title,
        status: 'crit',
        lines: [
          `[FAIL] chkdsk ${scenario.systemDrive} /scan reported filesystem issues (ExitCode=${scenario.chkdskExitCode}).`,
          `Recommended offline repair: chkdsk ${scenario.systemDrive} /f (requires reboot).`,
        ],
      },
      critCount: 1,
      warnCount: 0,
    };
  }

  const meaning = CHKDSK_EXIT_MEANINGS[scenario.chkdskExitCode] ?? 'Unexpected chkdsk return code';
  const lines = [
    `[FAIL] chkdsk ${scenario.systemDrive} /scan reported filesystem issues (ExitCode=${scenario.chkdskExitCode}: ${meaning}).`,
    `Recommended offline repair: chkdsk ${scenario.systemDrive} /f (requires reboot).`,
  ];
  if (scenario.bitLocker.protectionStatus === 1) {
    lines.push(
      'BitLocker is active on OS volume: ensure your 48-digit BitLocker Recovery Key is backed up before offline repair.'
    );
  }

  return {
    outcome: { stage: 6, title, status: 'crit', lines },
    critCount: 1,
    warnCount: 0,
  };
}

export function evaluateDiskHealthScenario(
  scenario: SimulationScenario,
  version: SimulatorVersion
): SimulationRunResult {
  if (version === 'v2.3.81' && !scenario.sharedFolderPresent) {
    return {
      version,
      exitCode: 1,
      critCount: 0,
      warnCount: 0,
      crashed: true,
      crashMessage:
        '[ERROR] Missing required shared component: C:\\USB\\shared\\Toolkit-Common.ps1 (script aborts before Stage 1)',
      stages: [
        {
          stage: 0,
          title: 'Bootstrap & Shared Component Loader',
          status: 'crash',
          lines: [
            '[ERROR] Missing required shared component: ..\\shared\\Toolkit-Common.ps1',
            'Process terminated immediately with Exit Code 1.',
          ],
        },
      ],
    };
  }

  const sortedDisks = sortDisksForVersion(scenario.disks, version);
  const stageDeltas: StageDelta[] = [
    evaluatePhysicalDisksStage(sortedDisks, version),
    evaluateSmartStage(sortedDisks, version),
    evaluateVolumesStage(scenario.volumes, version),
    evaluateBitLockerStage(scenario, version),
    evaluateStorageEventsStage(scenario, version),
    evaluateChkdskStage(scenario, version),
  ];

  const stages = stageDeltas.map((d) => d.outcome);
  const critCount = stageDeltas.reduce((sum, d) => sum + d.critCount, 0);
  const warnCount = stageDeltas.reduce((sum, d) => sum + d.warnCount, 0);
  const crashStage = stageDeltas.find((d) => d.crashMessage !== undefined);

  if (crashStage) {
    return {
      version,
      exitCode: 1,
      critCount,
      warnCount,
      crashed: true,
      crashMessage: crashStage.crashMessage,
      stages,
    };
  }

  return {
    version,
    exitCode: critCount > 0 ? 2 : 0,
    critCount,
    warnCount,
    crashed: false,
    stages,
  };
}
