import test from 'node:test';
import assert from 'node:assert/strict';
import { readFileSync } from 'node:fs';
import { join } from 'node:path';
import { TOOLKIT_FILES } from './toolkitFiles';
import { normalizeLineEndings } from '../utils/zipBuilder';

// The runnable scripts in disk-health/ must stay byte-identical to the fixed
// content shown in the web app, so a clone of the repo runs the same code.
const ROOT = join(import.meta.dirname, '..', '..', 'disk-health');

test('disk-health/ scripts match fixedFiles.ts byte for byte', () => {
  for (const file of TOOLKIT_FILES) {
    if (file.id === 'changelog-md') continue; // full history is assembled from the public asset
    const onDisk = readFileSync(join(ROOT, file.path), 'utf8');
    assert.equal(onDisk, normalizeLineEndings(file.fixedContent, file.lineEndings), `${file.path} has drifted`);
  }
});

test('every component the launcher dot-sources exists in disk-health/components/', () => {
  const cmd = readFileSync(join(ROOT, 'Invoke-SafeDiskHealthCheck.cmd'), 'utf8');
  const block = cmd.match(/foreach \(\$cFile in @\(([\s\S]*?)\)\)/);
  assert.ok(block, 'component list not found in launcher');
  const names = [...block[1].matchAll(/'([^']+\.ps1)'/g)].map((m) => m[1]);
  assert.equal(names.length, 6);
  for (const name of names) {
    assert.doesNotThrow(() => readFileSync(join(ROOT, 'components', name)), `missing components/${name}`);
  }
});
