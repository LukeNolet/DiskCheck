import test from 'node:test';
import assert from 'node:assert/strict';
import { readFileSync, readdirSync } from 'node:fs';
import { join } from 'node:path';

// Static checks on the runnable tool in disk-health/. No PowerShell is needed.
const DISK = join(import.meta.dirname, '..', '..', 'disk-health');
const read = (p: string) => readFileSync(join(DISK, p), 'utf8');
const launcher = read('Invoke-SafeDiskHealthCheck.cmd');

function listFrom(pattern: RegExp): string[] {
  const block = launcher.match(pattern);
  assert.ok(block, `list not found: ${pattern}`);
  return [...block[1].matchAll(/'([^']+\.ps1)'/g)].map((m) => m[1]);
}
const sharedFiles = listFrom(/foreach \(\$sFile in @\(([\s\S]*?)\)\)/);
const compFiles = listFrom(/foreach \(\$cFile in @\(([\s\S]*?)\)\)/);

test('every file the launcher dot-sources exists', () => {
  assert.equal(sharedFiles.length, 4);
  assert.equal(compFiles.length, 6);
  for (const f of sharedFiles) assert.doesNotThrow(() => read(`shared/${f}`), `missing shared/${f}`);
  for (const f of compFiles) assert.doesNotThrow(() => read(`components/${f}`), `missing components/${f}`);
});

test('SessionGuards loads after its ScrollbackReplay dependency', () => {
  assert.ok(sharedFiles.indexOf('Toolkit-ScrollbackReplay.ps1') < sharedFiles.indexOf('Toolkit-SessionGuards.ps1'));
});

test('every Toolkit/DiskHealth function called is defined somewhere the launcher loads', () => {
  const sources = [
    launcher.split('#===PS1_START===')[1],
    ...sharedFiles.map((f) => read(`shared/${f}`)),
    ...compFiles.map((f) => read(`components/${f}`)),
  ];
  const all = sources.join('\n');
  const defined = new Set([...all.matchAll(/^\s*function\s+([A-Za-z]+-[A-Za-z0-9]+)/gm)].map((m) => m[1]));
  const called = new Set(
    [...all.matchAll(/\b([A-Z][a-z]+-(?:Toolkit|DiskHealth|Repair)[A-Za-z0-9]*)\b/g)].map((m) => m[1])
  );
  for (const name of called) assert.ok(defined.has(name), `${name} is called but never defined`);
});

test('scripts are pure ASCII with CRLF line endings', () => {
  const files = [
    'Invoke-SafeDiskHealthCheck.cmd',
    ...readdirSync(join(DISK, 'shared')).map((f) => `shared/${f}`),
    ...readdirSync(join(DISK, 'components')).map((f) => `components/${f}`),
  ];
  for (const f of files) {
    const t = read(f);
    assert.ok(/^[\x09\x0a\x0d\x20-\x7e]*$/.test(t), `${f} has non-ASCII characters`);
    assert.ok(!/(^|[^\r])\n/.test(t), `${f} has LF-only line endings`);
  }
});
