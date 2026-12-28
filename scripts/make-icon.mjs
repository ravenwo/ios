#!/usr/bin/env node
// Draws the 1024 x 1024 Raven app icon into the asset catalog.
// The icon is a Liquid Glass tile: a blue gradient rounded square with a
// specular sheen and a white feather. Run with `node scripts/make-icon.mjs`.

import { mkdirSync, writeFileSync } from "node:fs";
import { dirname, join, resolve } from "node:path";
import { fileURLToPath } from "node:url";
import { deflateSync } from "node:zlib";

const here = dirname(fileURLToPath(import.meta.url));
const root = resolve(here, "..");
const OUT = join(root, "Raven", "Resources", "Assets.xcassets", "AppIcon.appiconset", "AppIcon.png");
const SIZE = 1024;

const CRC_TABLE = (() => {
  const table = new Uint32Array(256);
  for (let n = 0; n < 256; n += 1) {
    let c = n;
    for (let k = 0; k < 8; k += 1) c = c & 1 ? 0xedb88320 ^ (c >>> 1) : c >>> 1;
    table[n] = c >>> 0;
  }
  return table;
})();

function crc32(bytes) {
  let c = 0xffffffff;
  for (let i = 0; i < bytes.length; i += 1) c = CRC_TABLE[(c ^ bytes[i]) & 0xff] ^ (c >>> 8);
  return (c ^ 0xffffffff) >>> 0;
}

function chunk(type, data) {
  const out = Buffer.alloc(12 + data.length);
  out.writeUInt32BE(data.length, 0);
  out.write(type, 4, "ascii");
  data.copy(out, 8);
  out.writeUInt32BE(crc32(out.subarray(4, 8 + data.length)), 8 + data.length);
  return out;
}

function encodePng(width, height, rgba) {
  const raw = Buffer.alloc((width * 4 + 1) * height);
  for (let y = 0; y < height; y += 1) {
    raw[y * (width * 4 + 1)] = 0;
    Buffer.from(rgba.buffer, rgba.byteOffset + y * width * 4, width * 4).copy(raw, y * (width * 4 + 1) + 1);
  }
  const header = Buffer.alloc(13);
  header.writeUInt32BE(width, 0);
  header.writeUInt32BE(height, 4);
  header[8] = 8;
  header[9] = 6;
  return Buffer.concat([
    Buffer.from([0x89, 0x50, 0x4e, 0x47, 0x0d, 0x0a, 0x1a, 0x0a]),
    chunk("IHDR", header),
    chunk("IDAT", deflateSync(raw, { level: 9 })),
    chunk("IEND", Buffer.alloc(0)),
  ]);
}

const clamp01 = (v) => Math.min(1, Math.max(0, v));
const mix = (a, b, t) => a + (b - a) * t;

function segmentDistance(px, py, ax, ay, bx, by) {
  const dx = bx - ax;
  const dy = by - ay;
  const t = clamp01(((px - ax) * dx + (py - ay) * dy) / (dx * dx + dy * dy));
  return Math.hypot(px - (ax + dx * t), py - (ay + dy * t));
}

const FEATHERS = [
  [0.27, 0.72, 0.46, 0.29, 0.062, 1.0],
  [0.44, 0.76, 0.63, 0.33, 0.062, 0.82],
  [0.61, 0.8, 0.78, 0.47, 0.062, 0.64],
];

// iOS masks the corners itself, so the drawing fills the whole square.
function sample(u, v) {
  let r = mix(8, 90, v);
  let g = mix(118, 200, v);
  let b = mix(255, 250, v);

  const sheen = Math.exp(-((u - 0.3) ** 2 / 0.045 + (v - 0.2) ** 2 / 0.03)) * 0.5;
  r = mix(r, 255, sheen);
  g = mix(g, 255, sheen);
  b = mix(b, 255, sheen);

  const shade = clamp01((v - 0.6) / 0.4) * 0.16;
  r *= 1 - shade;
  g *= 1 - shade;
  b *= 1 - shade;

  for (const [ax, ay, bx, by, size, alpha] of FEATHERS) {
    const distance = segmentDistance(u, v, ax, ay, bx, by);
    if (distance < size + 0.012) {
      const feather = clamp01((size + 0.012 - distance) / 0.024) * alpha;
      r = mix(r, 255, feather);
      g = mix(g, 255, feather);
      b = mix(b, 255, feather);
    }
  }

  return [r, g, b, 255];
}

const supersample = 2;
const rgba = new Uint8Array(SIZE * SIZE * 4);
for (let y = 0; y < SIZE; y += 1) {
  for (let x = 0; x < SIZE; x += 1) {
    let r = 0;
    let g = 0;
    let b = 0;
    for (let sy = 0; sy < supersample; sy += 1) {
      for (let sx = 0; sx < supersample; sx += 1) {
        const [pr, pg, pb] = sample((x + (sx + 0.5) / supersample) / SIZE, (y + (sy + 0.5) / supersample) / SIZE);
        r += pr;
        g += pg;
        b += pb;
      }
    }
    const n = supersample * supersample;
    const at = (y * SIZE + x) * 4;
    rgba[at] = Math.round(r / n);
    rgba[at + 1] = Math.round(g / n);
    rgba[at + 2] = Math.round(b / n);
    rgba[at + 3] = 255;
  }
}

mkdirSync(dirname(OUT), { recursive: true });
writeFileSync(OUT, encodePng(SIZE, SIZE, rgba));
console.log(`Wrote ${OUT}`);
