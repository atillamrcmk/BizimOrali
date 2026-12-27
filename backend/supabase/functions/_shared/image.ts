// Dosya uzantısına veya istemcinin gönderdiği MIME'a güvenmeden görselin gerçek
// türünü, piksel boyutunu ve EXIF taşıyıp taşımadığını baytlardan okur.

export type ImageInfo = { type: "webp" | "jpeg" | "png"; width: number; height: number; hasExif: boolean };

const ascii = (b: Uint8Array, at: number, n: number) => String.fromCharCode(...b.subarray(at, at + n));

export function inspectImage(b: Uint8Array): ImageInfo | null {
  if (b.length < 30) return null;
  const v = new DataView(b.buffer, b.byteOffset, b.byteLength);
  if (ascii(b, 0, 4) === "RIFF" && ascii(b, 8, 4) === "WEBP") return inspectWebp(b, v);
  if (b[0] === 0xff && b[1] === 0xd8 && b[2] === 0xff) return inspectJpeg(b, v);
  if (v.getUint32(0) === 0x89504e47 && v.getUint32(4) === 0x0d0a1a0a) return inspectPng(b, v);
  return null;
}

function inspectWebp(b: Uint8Array, v: DataView): ImageInfo | null {
  const kind = ascii(b, 12, 4);
  if (kind === "VP8X") {
    const width = 1 + (b[24] | (b[25] << 8) | (b[26] << 16));
    const height = 1 + (b[27] | (b[28] << 8) | (b[29] << 16));
    return { type: "webp", width, height, hasExif: (b[20] & 0x08) !== 0 };
  }
  if (kind === "VP8 ") {
    if (b[23] !== 0x9d || b[24] !== 0x01 || b[25] !== 0x2a) return null;
    return { type: "webp", width: v.getUint16(26, true) & 0x3fff, height: v.getUint16(28, true) & 0x3fff, hasExif: false };
  }
  if (kind === "VP8L") {
    if (b[20] !== 0x2f) return null;
    const bits = v.getUint32(21, true);
    return { type: "webp", width: (bits & 0x3fff) + 1, height: ((bits >>> 14) & 0x3fff) + 1, hasExif: false };
  }
  return null;
}

function inspectJpeg(b: Uint8Array, v: DataView): ImageInfo | null {
  let at = 2;
  let hasExif = false;
  while (at + 9 < b.length) {
    if (b[at] !== 0xff) return null;
    const marker = b[at + 1];
    if (marker === 0xff) { at++; continue; }
    const size = v.getUint16(at + 2);
    if (size < 2) return null;
    if (marker === 0xe1 && ascii(b, at + 4, 4) === "Exif") hasExif = true;
    const isFrame = marker >= 0xc0 && marker <= 0xcf && marker !== 0xc4 && marker !== 0xc8 && marker !== 0xcc;
    if (isFrame) return { type: "jpeg", width: v.getUint16(at + 7), height: v.getUint16(at + 5), hasExif };
    at += 2 + size;
  }
  return null;
}

function inspectPng(b: Uint8Array, v: DataView): ImageInfo | null {
  if (ascii(b, 12, 4) !== "IHDR") return null;
  let hasExif = false;
  for (let at = 8; at + 12 <= b.length; at += 12 + v.getUint32(at)) {
    const kind = ascii(b, at + 4, 4);
    if (kind === "eXIf") hasExif = true;
    if (kind === "IDAT") break;
  }
  return { type: "png", width: v.getUint32(16), height: v.getUint32(20), hasExif };
}

export function rejectionReason(info: ImageInfo | null, maxEdge = 2000): string | null {
  if (!info) return "unsupported_image";
  if (info.width < 1 || info.height < 1 || info.width > maxEdge || info.height > maxEdge) return "invalid_dimensions";
  if (info.hasExif) return "metadata_not_removed";
  return null;
}
