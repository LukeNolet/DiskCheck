import test from 'node:test';
import assert from 'node:assert/strict';
import { evaluateDiskHealthScenario, SIMULATION_SCENARIOS } from './simulator';

test('Event Log Crowding scenario exposes false pass in v2.3.81 and catches Critical in v2.3.83', () => {
  const scenario = SIMULATION_SCENARIOS.find((s) => s.id === 'event-crowding-whea');
  assert.ok(scenario);

  const oldRun = evaluateDiskHealthScenario(scenario, 'v2.3.81');
  const newRun = evaluateDiskHealthScenario(scenario, 'v2.3.83');

  assert.equal(oldRun.exitCode, 0);
  assert.equal(oldRun.critCount, 0);

  assert.equal(newRun.exitCode, 2);
  assert.ok(newRun.critCount >= 1);
  assert.equal(newRun.stages[4].status, 'crit');
});

test('Standalone scenario crashes v2.3.81 (Exit 1) and passes cleanly in v2.3.83 (Exit 0)', () => {
  const scenario = SIMULATION_SCENARIOS.find((s) => s.id === 'standalone-no-shared');
  assert.ok(scenario);

  const oldRun = evaluateDiskHealthScenario(scenario, 'v2.3.81');
  const newRun = evaluateDiskHealthScenario(scenario, 'v2.3.83');

  assert.equal(oldRun.crashed, true);
  assert.equal(oldRun.exitCode, 1);

  assert.equal(newRun.crashed, false);
  assert.equal(newRun.exitCode, 0);
  assert.equal(newRun.stages.length, 6);
});

test('Predictive Failure + Locked Volume + chkdsk stderr crashes v2.3.81 and completes cleanly with Exit 2 in v2.3.83', () => {
  const scenario = SIMULATION_SCENARIOS.find((s) => s.id === 'predictive-wear-locked-bl');
  assert.ok(scenario);

  const oldRun = evaluateDiskHealthScenario(scenario, 'v2.3.81');
  const newRun = evaluateDiskHealthScenario(scenario, 'v2.3.83');

  assert.equal(oldRun.crashed, true);
  assert.equal(oldRun.exitCode, 1);
  // v2.3.81 sorted Disk 10 before Disk 2 lexicographically
  assert.ok(oldRun.stages[0].lines[1].startsWith('Disk 10'));

  assert.equal(newRun.crashed, false);
  assert.equal(newRun.exitCode, 2);
  // v2.3.83 sorts Disk 2 before Disk 10 numerically
  assert.ok(newRun.stages[0].lines[1].startsWith('Disk 2'));
  assert.equal(newRun.stages[0].status, 'crit');
  // Stage 2 catches BOTH wear and temperature and prints N/A cleanly without N/A%
  assert.ok(newRun.stages[1].lines[0].includes('Critical Wear >=95%'));
  assert.ok(newRun.stages[1].lines[0].includes('High Temperature'));
  assert.ok(!newRun.stages[1].lines[1].includes('N/A%'));
  // Stage 3 catches dirty C: via fsutil fallback and avoids false 0% on locked D:
  assert.ok(newRun.stages[2].lines[0].includes('DirtyBit=true (fsutil)'));
  assert.ok(newRun.stages[2].lines[1].includes('Capacity unavailable'));
});

test('German Windows 11 locale + Suspended BitLocker fails text parse in v2.3.81 and warns via CIM in v2.3.83', () => {
  const scenario = SIMULATION_SCENARIOS.find((s) => s.id === 'non-english-suspended-bl');
  assert.ok(scenario);

  const oldRun = evaluateDiskHealthScenario(scenario, 'v2.3.81');
  const newRun = evaluateDiskHealthScenario(scenario, 'v2.3.83');

  assert.ok(oldRun.stages[3].lines[0].includes('Status unavailable'));
  assert.equal(newRun.stages[3].status, 'warn');
  assert.ok(newRun.stages[3].lines[0].includes('Protection Off'));
  assert.equal(newRun.warnCount, 1);
});

test('Healthy baseline passes all 6 stages cleanly with Exit 0 in both versions', () => {
  const scenario = SIMULATION_SCENARIOS.find((s) => s.id === 'healthy-workstation');
  assert.ok(scenario);

  for (const version of ['v2.3.81', 'v2.3.83'] as const) {
    const run = evaluateDiskHealthScenario(scenario, version);
    assert.equal(run.crashed, false);
    assert.equal(run.exitCode, 0);
    assert.equal(run.critCount, 0);
    assert.equal(run.warnCount, 0);
    assert.equal(run.stages.length, 6);
  }
});

test('Non-NTFS system drive skips chkdsk /scan and Event Log access-denied warns only in v2.3.83', () => {
  const base = SIMULATION_SCENARIOS.find((s) => s.id === 'healthy-workstation')!;
  const custom = {
    ...base,
    eventLogAccessDenied: true,
    volumes: [{ ...base.volumes[0], fileSystem: 'ReFS' }],
  };

  const oldRun = evaluateDiskHealthScenario(custom, 'v2.3.81');
  const newRun = evaluateDiskHealthScenario(custom, 'v2.3.83');

  assert.equal(oldRun.stages[4].status, 'pass');
  assert.equal(oldRun.stages[5].status, 'info');

  assert.equal(newRun.stages[4].status, 'warn');
  assert.ok(newRun.stages[4].lines[0].includes('Access denied'));
  assert.equal(newRun.stages[5].status, 'info');
  assert.ok(newRun.stages[5].lines[0].includes('FileSystem=ReFS'));
});
