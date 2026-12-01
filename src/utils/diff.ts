import { DiffLine, DiffStats } from '../types/audit';

function splitLines(text: string): string[] {
  if (!text) return [];
  return text.replace(/\r\n/g, '\n').split('\n');
}

/**
 * Pure LCS-based line diff between original and modified text.
 * Deterministic and handles files up to several thousand lines quickly.
 */
export function computeLineDiff(original: string, modified: string): DiffLine[] {
  const a = splitLines(original);
  const b = splitLines(modified);

  // Trim common prefix and suffix to keep DP matrix tiny and fast
  let prefix = 0;
  while (prefix < a.length && prefix < b.length && a[prefix] === b[prefix]) {
    prefix++;
  }

  let suffix = 0;
  while (
    suffix < a.length - prefix &&
    suffix < b.length - prefix &&
    a[a.length - 1 - suffix] === b[b.length - 1 - suffix]
  ) {
    suffix++;
  }

  const midA = a.slice(prefix, a.length - suffix);
  const midB = b.slice(prefix, b.length - suffix);
  const n = midA.length;
  const m = midB.length;

  const result: DiffLine[] = [];

  for (let i = 0; i < prefix; i++) {
    result.push({
      type: 'context',
      oldLineNumber: i + 1,
      newLineNumber: i + 1,
      text: a[i],
    });
  }

  // Build LCS table on middle slice
  const dp: number[][] = Array.from({ length: n + 1 }, () => new Array<number>(m + 1).fill(0));
  for (let i = n - 1; i >= 0; i--) {
    for (let j = m - 1; j >= 0; j--) {
      if (midA[i] === midB[j]) {
        dp[i][j] = dp[i + 1][j + 1] + 1;
      } else {
        dp[i][j] = dp[i + 1][j] >= dp[i][j + 1] ? dp[i + 1][j] : dp[i][j + 1];
      }
    }
  }

  let i = 0;
  let j = 0;
  while (i < n && j < m) {
    if (midA[i] === midB[j]) {
      result.push({
        type: 'context',
        oldLineNumber: prefix + i + 1,
        newLineNumber: prefix + j + 1,
        text: midA[i],
      });
      i++;
      j++;
    } else if (dp[i + 1][j] >= dp[i][j + 1]) {
      result.push({
        type: 'removed',
        oldLineNumber: prefix + i + 1,
        newLineNumber: null,
        text: midA[i],
      });
      i++;
    } else {
      result.push({
        type: 'added',
        oldLineNumber: null,
        newLineNumber: prefix + j + 1,
        text: midB[j],
      });
      j++;
    }
  }

  while (i < n) {
    result.push({
      type: 'removed',
      oldLineNumber: prefix + i + 1,
      newLineNumber: null,
      text: midA[i],
    });
    i++;
  }

  while (j < m) {
    result.push({
      type: 'added',
      oldLineNumber: null,
      newLineNumber: prefix + j + 1,
      text: midB[j],
    });
    j++;
  }

  for (let k = 0; k < suffix; k++) {
    const oldIdx = a.length - suffix + k;
    const newIdx = b.length - suffix + k;
    result.push({
      type: 'context',
      oldLineNumber: oldIdx + 1,
      newLineNumber: newIdx + 1,
      text: a[oldIdx],
    });
  }

  return result;
}

export function getDiffStats(lines: DiffLine[]): DiffStats {
  let added = 0;
  let removed = 0;
  let unchanged = 0;
  for (const line of lines) {
    if (line.type === 'added') added++;
    else if (line.type === 'removed') removed++;
    else unchanged++;
  }
  return { added, removed, unchanged };
}
