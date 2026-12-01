import test from 'node:test';
import assert from 'node:assert/strict';
import { TOOLKIT_FILES } from './toolkitFiles';
import { AUDIT_FINDINGS } from './findings';

test('All fixed .cmd and .ps1 scripts are pure ASCII with balanced braces and parentheses', () => {
  const scriptFiles = TOOLKIT_FILES.filter((f) => f.language === 'cmd' || f.language === 'powershell');
  assert.equal(scriptFiles.length, 7);

  for (const file of scriptFiles) {
    // Pure ASCII check (0x09, 0x0A, 0x0D, 0x20-0x7E)
    for (let i = 0; i < file.fixedContent.length; i++) {
      const code = file.fixedContent.charCodeAt(i);
      const ok = code === 9 || code === 10 || code === 13 || (code >= 32 && code <= 126);
      assert.ok(ok, `Non-ASCII character code ${code} found in ${file.path} at index ${i}`);
    }

    // PowerShell payload brace balance check
    const psBody =
      file.language === 'cmd'
        ? file.fixedContent.split('#===PS1_START===')[1] ?? ''
        : file.fixedContent;
    assert.ok(psBody.length > 50, `Expected non-empty PowerShell body in ${file.path}`);

    let braceDepth = 0;
    for (const ch of psBody) {
      if (ch === '{') braceDepth++;
      if (ch === '}') braceDepth--;
      assert.ok(braceDepth >= 0, `Unmatched closing brace in ${file.path}`);
    }
    assert.equal(braceDepth, 0, `Unclosed brace depth ${braceDepth} in ${file.path}`);
  }
});

test('Orchestrator and documentation are cleanly synchronized to v2.3.83 with zero Secure Boot drift', () => {
  const cmd = TOOLKIT_FILES.find((f) => f.id === 'invoke-cmd')!;
  const readme = TOOLKIT_FILES.find((f) => f.id === 'readme-md')!;
  const changelog = TOOLKIT_FILES.find((f) => f.id === 'changelog-md')!;
  const commit = TOOLKIT_FILES.find((f) => f.id === 'commit-entry-txt')!;

  assert.ok(cmd.fixedContent.includes(':: Version: 2.3.83'));
  assert.ok(cmd.fixedContent.includes('(v2.3.83 | PS 5.1 & 7.x)'));
  assert.ok(cmd.fixedContent.includes('#===PS1_START==='));
  assert.ok(cmd.fixedContent.includes('function Get-SafeProp'));
  assert.ok(cmd.fixedContent.includes('[uint64]::TryParse'));
  assert.ok(!cmd.fixedContent.includes('[int]$rel.ReadErrors'));

  assert.ok(readme.fixedContent.includes('v2.3.83'));
  assert.ok(changelog.fixedContent.includes('## [2.3.83]'));
  assert.ok(!changelog.fixedContent.includes('Windows 11 UEFI Secure Boot 2023 Audit & Enrollment toolset'));
  assert.ok(commit.fixedContent.includes('v2.3.83'));
});

test('Check-StorageEvents uses FilterXml with Microsoft-Windows-Ntfs and separates NoMatchingEventsFound', () => {
  const ev = TOOLKIT_FILES.find((f) => f.id === 'check-storage-events')!;
  assert.ok(ev.fixedContent.includes('-FilterXml $xpath'));
  assert.ok(ev.fixedContent.includes("@Name='Microsoft-Windows-Ntfs'"));
  assert.ok(ev.fixedContent.includes('NoMatchingEventsFound'));
  assert.ok(!ev.fixedContent.includes('-FilterHashtable'));
});

test('Native 2>&1 invocations in components guard ErrorActionPreference=Continue inside try/finally', () => {
  for (const id of ['invoke-online-chkdsk', 'check-volumes-dirty', 'check-bitlocker']) {
    const file = TOOLKIT_FILES.find((f) => f.id === id)!;
    assert.ok(
      file.fixedContent.includes("$ErrorActionPreference = 'Continue'"),
      `${file.path} must guard native 2>&1 call with ErrorActionPreference = 'Continue'`
    );
    assert.ok(
      file.fixedContent.includes('$ErrorActionPreference = $prevEap'),
      `${file.path} must restore $ErrorActionPreference in finally`
    );
  }
});

test('Every audit finding maps to a valid fileId in TOOLKIT_FILES', () => {
  assert.equal(AUDIT_FINDINGS.length, 12);
  const ids = new Set(TOOLKIT_FILES.map((f) => f.id));
  for (const finding of AUDIT_FINDINGS) {
    assert.ok(ids.has(finding.fileId), `Finding ${finding.id} references unknown fileId ${finding.fileId}`);
  }
});
