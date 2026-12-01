import test from 'node:test';
import assert from 'node:assert/strict';
import { computeLineDiff, getDiffStats } from './diff';

test('computeLineDiff handles identical text with zero additions or removals', () => {
  const sample = 'line 1\nline 2\nline 3';
  const diff = computeLineDiff(sample, sample);
  const stats = getDiffStats(diff);
  assert.equal(stats.added, 0);
  assert.equal(stats.removed, 0);
  assert.equal(stats.unchanged, 3);
  assert.deepEqual(
    diff.map((d) => d.oldLineNumber),
    [1, 2, 3]
  );
});

test('computeLineDiff detects added, removed, and context lines accurately', () => {
  const before = 'Set-StrictMode -Version 2.0\n$a = 1\n$b = 2';
  const after = 'Set-StrictMode -Version 2.0\n$a = 99\n$b = 2\n$c = 3';
  const diff = computeLineDiff(before, after);
  const stats = getDiffStats(diff);

  assert.equal(stats.unchanged, 2);
  assert.equal(stats.removed, 1);
  assert.equal(stats.added, 2);

  const removed = diff.find((d) => d.type === 'removed');
  assert.equal(removed?.text, '$a = 1');
  assert.equal(removed?.oldLineNumber, 2);
  assert.equal(removed?.newLineNumber, null);

  const lastAdded = diff[diff.length - 1];
  assert.equal(lastAdded.type, 'added');
  assert.equal(lastAdded.text, '$c = 3');
  assert.equal(lastAdded.newLineNumber, 4);
});

test('computeLineDiff normalizes CRLF inputs identically to LF', () => {
  const diff = computeLineDiff('a\r\nb', 'a\nb');
  const stats = getDiffStats(diff);
  assert.equal(stats.added, 0);
  assert.equal(stats.removed, 0);
  assert.equal(stats.unchanged, 2);
});
