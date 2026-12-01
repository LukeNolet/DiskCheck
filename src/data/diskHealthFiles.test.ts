import test from 'node:test';
import assert from 'node:assert/strict';
import { readFileSync, readdirSync } from 'node:fs';
import { join } from 'node:path';

// Static checks on the standalone tool in the repository root. No PowerShell is needed.
const ROOT = join(import.meta.dirname, '..', '..');
const read = (p: string) => readFileSync(join(ROOT, p), 'utf8');
const launcher = read('Invoke-SafeDiskHealthCheck.cmd');
const payload = launcher.split('#===PS1_START===')[1] ?? '';
const embedded = [...payload.matchAll(/^# >>> COMPONENT (\S+)\r?$/gm)].map((m) => m[1]);

test('the launcher embeds every component it needs, and each file exists', () => {
  assert.ok(embedded.length >= 13, `only ${embedded.length} components embedded`);
  for (const f of embedded) assert.doesNotThrow(() => read(f), `missing ${f}`);
});

test('SessionGuards is embedded after its ScrollbackReplay dependency', () => {
  const i = embedded.indexOf('components/shared/Toolkit-ScrollbackReplay.ps1');
  const j = embedded.indexOf('components/shared/Toolkit-SessionGuards.ps1');
  assert.ok(i >= 0 && j > i);
});

test('every Toolkit/DiskHealth function called in the payload is defined in it', () => {
  const defined = new Set([...payload.matchAll(/^\s*function\s+([A-Za-z]+-[A-Za-z0-9]+)/gm)].map((m) => m[1]));
  const called = new Set([...payload.matchAll(/\b([A-Z][a-z]+-(?:Toolkit|DiskHealth)[A-Za-z0-9]*)\b/g)].map((m) => m[1]));
  for (const name of called) assert.ok(defined.has(name), `${name} is called but never defined`);
});

test('the payload never repairs: no chkdsk /f, /r, /x, /spotfix or fsutil dirty set', () => {
  assert.ok(!/['"]\/(f|r|x|spotfix)['"]/i.test(payload.replace(/^\s*#.*$/gm, '')));
  assert.ok(!/fsutil[^\r\n]*dirty['", ]+set/i.test(payload));
});

test('scripts are pure ASCII with CRLF line endings', () => {
  const files = [
    'Invoke-SafeDiskHealthCheck.cmd',
    ...readdirSync(join(ROOT, 'components')).filter((f) => f.endsWith('.ps1')).map((f) => `components/${f}`),
    ...readdirSync(join(ROOT, 'components', 'shared')).map((f) => `components/shared/${f}`),
  ];
  for (const f of files) {
    const t = read(f);
    assert.ok(/^[\x09\x0a\x0d\x20-\x7e]*$/.test(t), `${f} has non-ASCII characters`);
    assert.ok(!/(^|[^\r])\n/.test(t), `${f} has LF-only line endings`);
  }
});
