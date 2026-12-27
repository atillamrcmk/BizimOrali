import assert from 'node:assert/strict';
import { test } from 'node:test';
import { inspectImage, rejectionReason } from '../supabase/functions/_shared/image.ts';

const pad = (b) => new Uint8Array(Buffer.concat([b, Buffer.alloc(40)]));
const webp = (kind, body) => pad(Buffer.concat([Buffer.from('RIFF'), Buffer.alloc(4), Buffer.from('WEBP' + kind), Buffer.alloc(4), body]));

test('webp VP8X boyut ve EXIF bayrağı', () => {
  const body = Buffer.from([0x08, 0, 0, 0, 0xff, 0x04, 0, 0x1f, 0x03, 0]);
  assert.deepEqual(inspectImage(webp('VP8X', body)), { type: 'webp', width: 1280, height: 800, hasExif: true });
});
test('webp kayıplı boyut', () => {
  const body = Buffer.from([0, 0, 0, 0x9d, 0x01, 0x2a, 0x90, 0x01, 0x2c, 0x01]);
  assert.deepEqual(inspectImage(webp('VP8 ', body)), { type: 'webp', width: 400, height: 300, hasExif: false });
});
test('jpeg EXIF bölümü yakalanır', () => {
  const exif = Buffer.from([0xff, 0xe1, 0x00, 0x08, 0x45, 0x78, 0x69, 0x66, 0, 0]);
  const sof = Buffer.from([0xff, 0xc0, 0x00, 0x11, 8, 0x01, 0x2c, 0x01, 0x90, 3]);
  const info = inspectImage(pad(Buffer.concat([Buffer.from([0xff, 0xd8]), exif, sof])));
  assert.deepEqual(info, { type: 'jpeg', width: 400, height: 300, hasExif: true });
  assert.equal(rejectionReason(info), 'metadata_not_removed');
});
test('görsel olmayan ve aşırı büyük içerik reddedilir', () => {
  assert.equal(rejectionReason(inspectImage(pad(Buffer.from('<html>')))), 'unsupported_image');
  assert.equal(rejectionReason({ type: 'png', width: 9000, height: 10, hasExif: false }), 'invalid_dimensions');
});
