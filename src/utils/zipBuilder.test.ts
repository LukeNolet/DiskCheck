import test from 'node:test';
import assert from 'node:assert/strict';
import { buildZipBytes, crc32, normalizeLineEndings } from './zipBuilder';

test('crc32 matches standard IEEE 802.3 check value for "123456789"', () => {
  const bytes = new TextEncoder().encode('123456789');
  assert.equal(crc32(bytes), 0xcbf43926);
});

test('normalizeLineEndings enforces CRLF for Windows scripts and LF for docs', () => {
  assert.equal(normalizeLineEndings('a\nb\r\nc', 'crlf'), 'a\r\nb\r\nc');
  assert.equal(normalizeLineEndings('a\r\nb\nc', 'lf'), 'a\nb\nc');
});

test('buildZipBytes generates valid PKZIP headers and EOCD record', () => {
  const zip = buildZipBytes([
    { path: 'disk-health/Invoke-SafeDiskHealthCheck.cmd', content: '@echo off\necho hi', lineEndings: 'crlf' },
    { path: 'disk-health/doc/README.md', content: '# Title\r\nBody', lineEndings: 'lf' },
  ]);

  const view = new DataView(zip.buffer, zip.byteOffset, zip.byteLength);
  // First 4 bytes must be Local File Header signature 0x04034b50
  assert.equal(view.getUint32(0, true), 0x04034b50);

  // Last 22 bytes must be End of Central Directory signature 0x06054b50
  const eocdOffset = zip.length - 22;
  assert.equal(view.getUint32(eocdOffset, true), 0x06054b50);
  assert.equal(view.getUint16(eocdOffset + 8, true), 2);
  assert.equal(view.getUint16(eocdOffset + 10, true), 2);

  // Central directory starts at offset recorded in EOCD
  const cdOffset = view.getUint32(eocdOffset + 16, true);
  assert.equal(view.getUint32(cdOffset, true), 0x02014b50);
});
