import { useMemo, useState } from 'react';
import { evaluateDiskHealthScenario, SIMULATION_SCENARIOS } from '../utils/simulator';
import { SimulationRunResult, StageOutcome } from '../types/audit';

const STATUS_STYLE: Record<StageOutcome['status'], { label: string; textClass: string }> = {
  pass: { label: 'PASS', textClass: 'text-emerald-400' },
  warn: { label: 'WARN', textClass: 'text-amber-300' },
  crit: { label: 'CRITICAL', textClass: 'text-red-400' },
  info: { label: 'INFO', textClass: 'text-sky-300' },
  crash: { label: 'CRASH', textClass: 'text-red-400' },
};

function RunPanel({
  title,
  subtitle,
  run,
}: {
  title: string;
  subtitle: string;
  run: SimulationRunResult;
}) {
  const verdictClass =
    run.crashed || run.exitCode === 1
      ? 'text-red-700'
      : run.exitCode === 2
      ? 'text-red-700'
      : run.warnCount > 0
      ? 'text-amber-700'
      : 'text-emerald-700';

  const verdictText = run.crashed
    ? 'Aborted (Exit 1)'
    : run.exitCode === 2
    ? `Critical Alert (Exit 2 · ${run.critCount} crit, ${run.warnCount} warn)`
    : run.warnCount > 0
    ? `Completed with Warnings (Exit 0 · ${run.warnCount} warn)`
    : 'Healthy (Exit 0)';

  return (
    <div className="bg-white border border-slate-200 rounded-lg overflow-hidden flex flex-col">
      <div className="px-5 py-4 border-b border-slate-200 flex flex-wrap items-center justify-between gap-2">
        <div>
          <h2 className="text-sm font-semibold text-slate-900">{title}</h2>
          <p className="text-xs text-slate-500 mt-0.5">{subtitle}</p>
        </div>
        <span className={`font-mono text-xs font-semibold tabular-nums ${verdictClass}`}>
          {verdictText}
        </span>
      </div>

      <div className="bg-slate-950 text-slate-100 p-4 font-mono text-xs leading-6 flex-1 space-y-4 overflow-x-auto">
        {run.stages.map((stage) => {
          const st = STATUS_STYLE[stage.status];
          return (
            <div key={stage.stage} className="space-y-1">
              <div className="flex items-center justify-between gap-2 text-slate-300 border-b border-slate-800 pb-1">
                <span>
                  {stage.stage === 0 ? '[BOOTSTRAP]' : `[${stage.stage}/6]`} {stage.title}
                </span>
                <span className={`font-semibold shrink-0 ${st.textClass}`}>{st.label}</span>
              </div>
              {stage.lines.map((line, i) => (
                <p
                  key={i}
                  className={`pl-2 break-words ${
                    stage.status === 'crit' || stage.status === 'crash'
                      ? 'text-red-200'
                      : stage.status === 'warn'
                      ? 'text-amber-200'
                      : stage.status === 'pass'
                      ? 'text-emerald-200'
                      : 'text-slate-300'
                  }`}
                >
                  {line}
                </p>
              ))}
            </div>
          );
        })}

        <div className="pt-2 border-t border-slate-800 flex items-center justify-between text-slate-400 tabular-nums">
          <span>Process Exit Code</span>
          <span
            className={`font-semibold ${
              run.exitCode === 0 ? 'text-emerald-400' : 'text-red-400'
            }`}
          >
            {run.exitCode}
          </span>
        </div>
      </div>
    </div>
  );
}

export function SimulatorView() {
  const [scenarioId, setScenarioId] = useState(SIMULATION_SCENARIOS[0].id);

  const scenario = useMemo(
    () => SIMULATION_SCENARIOS.find((s) => s.id === scenarioId) ?? SIMULATION_SCENARIOS[0],
    [scenarioId]
  );

  const originalRun = useMemo(() => evaluateDiskHealthScenario(scenario, 'v2.3.81'), [scenario]);
  const fixedRun = useMemo(() => evaluateDiskHealthScenario(scenario, 'v2.3.83'), [scenario]);

  return (
    <div className="space-y-6">
      <div>
        <h1 className="text-2xl font-bold tracking-tight text-slate-900">
          6-Stage Dry-Run Validator
        </h1>
        <p className="mt-1 text-sm text-slate-600 max-w-3xl leading-relaxed">
          Replay realistic Windows 11 hardware, locale, and Event Viewer edge cases against both
          the original v2.3.81 logic and the patched v2.3.83 pipeline to verify every regression fix.
        </p>
      </div>

      {/* Scenario Selector */}
      <div className="bg-white border border-slate-200 rounded-lg p-4 space-y-3">
        <p className="text-xs font-semibold text-slate-500">Select Validation Scenario</p>
        <div
          role="group"
          aria-label="Dry-run test scenarios"
          className="flex flex-wrap gap-2"
        >
          {SIMULATION_SCENARIOS.map((item) => {
            const active = item.id === scenario.id;
            return (
              <button
                key={item.id}
                type="button"
                aria-pressed={active}
                onClick={() => setScenarioId(item.id)}
                className={`px-3.5 py-2 text-xs font-medium rounded-md border transition-colors text-left focus-visible:outline-2 focus-visible:outline-blue-700 ${
                  active
                    ? 'bg-blue-700 text-white border-blue-700'
                    : 'bg-white text-slate-700 border-slate-200 hover:bg-slate-50 hover:border-slate-300'
                }`}
              >
                {item.name}
              </button>
            );
          })}
        </div>
        <p className="text-xs text-slate-600 pt-1 leading-relaxed">
          <span className="font-semibold text-slate-800">Scenario conditions: </span>
          {scenario.description}
        </p>
      </div>

      {/* Side-by-side comparison */}
      <div className="grid grid-cols-1 xl:grid-cols-2 gap-5 items-stretch">
        <RunPanel
          title="Original Uploaded Script (v2.3.81)"
          subtitle="Pre-fix behavior with Event Log truncation, strict-mode traps & missing fallback"
          run={originalRun}
        />
        <RunPanel
          title="Fixed Release Script (v2.3.83)"
          subtitle="Hardened XPath FilterXml, CIM BitLocker, UInt64 SMART & standalone fallback"
          run={fixedRun}
        />
      </div>
    </div>
  );
}
