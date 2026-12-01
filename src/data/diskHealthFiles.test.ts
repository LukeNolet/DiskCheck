import test from 'node:test';
import assert from 'node:assert/strict';
import { readFileSync, readdirSync } from 'node:fs';
import { join } from 'node:path';

// disk-health/ holds the repo's own scripts under their real names. They must stay
// byte-identical to the hashed copies in public/assets/aistudio/ that the web app serves.
const ROOT = join(import.meta.dirname, '..', '..');
const DISK = join(ROOT, 'disk-health');
const ASSETS = join(ROOT, 'public', 'assets', 'aistudio');

const PAIRS: Array<[string, string]> = [
  ['Invoke-SafeDiskHealthCheck.cmd', 'Invoke-SafeDiskHealthCheck'],
  ['components/Check-PhysicalDisks.ps1', 'Check-PhysicalDisks'],
  ['components/Check-StorageReliability.ps1', 'Check-StorageReliability'],
  ['components/Check-VolumesDirtyBit.ps1', 'Check-VolumesDirtyBit'],
  ['components/Check-BitLockerStatus.ps1', 'Check-BitLockerStatus'],
  ['components/Check-StorageEvents.ps1', 'Check-StorageEvents'],
  ['components/Invoke-OnlineChkdsk.ps1', 'Invoke-OnlineChkdsk'],
  ['doc/README.md', 'README'],
  ['doc/CHANGELOG.md', 'CHANGELOG'],
  ['doc/Windows11_DiskHealth_Guide.pdf', 'Windows11_DiskHealth_Guide'],
  ['CHANGELOG_COMMIT_ENTRY.txt', 'CHANGELOG_COMMIT_ENTRY'],
];

test('disk-health/ files are byte-identical to public/assets/aistudio/', () => {
  const assets = readdirSync(ASSETS);
  for (const [path, stem] of PAIRS) {
    const asset = assets.find((a) => new RegExp(`^${stem}_[0-9a-f]{8}\\.`).test(a));
    assert.ok(asset, `no asset for ${stem}`);
    assert.ok(readFileSync(join(DISK, path)).equals(readFileSync(join(ASSETS, asset))), `${path} differs from ${asset}`);
  }
});

test('every component the launcher dot-sources exists in disk-health/components/', () => {
  const cmd = readFileSync(join(DISK, 'Invoke-SafeDiskHealthCheck.cmd'), 'utf8');
  const block = cmd.match(/foreach \(\$cFile in @\(([\s\S]*?)\)\)/);
  assert.ok(block, 'component list not found in launcher');
  const names = [...block[1].matchAll(/'([^']+\.ps1)'/g)].map((m) => m[1]);
  assert.equal(names.length, 6);
  for (const name of names) {
    assert.doesNotThrow(() => readFileSync(join(DISK, 'components', name)), `missing components/${name}`);
  }
});
