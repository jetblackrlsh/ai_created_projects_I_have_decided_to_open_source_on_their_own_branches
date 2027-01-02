// A plain JPEG writer (baseline, every colour at full size), after the tables of ITU-T T.81, annex K.
const ZIGZAG = [0, 1, 8, 16, 9, 2, 3, 10, 17, 24, 32, 25, 18, 11, 4, 5, 12, 19, 26, 33, 40, 48, 41, 34, 27, 20, 13, 6, 7, 14, 21, 28, 35, 42, 49, 56, 57, 50, 43, 36, 29, 22, 15, 23, 30, 37, 44, 51, 58, 59, 52, 45, 38, 31, 39, 46, 53, 60, 61, 54, 47, 55, 62, 63];
const LIGHT = [16, 11, 10, 16, 24, 40, 51, 61, 12, 12, 14, 19, 26, 58, 60, 55, 14, 13, 16, 24, 40, 57, 69, 56, 14, 17, 22, 29, 51, 87, 80, 62, 18, 22, 37, 56, 68, 109, 103, 77, 24, 35, 55, 64, 81, 104, 113, 92, 49, 64, 78, 87, 103, 121, 120, 101, 72, 92, 95, 98, 112, 100, 103, 99];
const DC = [[0, 1, 5, 1, 1, 1, 1, 1, 1, 0, 0, 0, 0, 0, 0, 0], [0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11]];
const AC = [[0, 2, 1, 3, 3, 2, 4, 3, 5, 5, 4, 4, 0, 0, 1, 125], [...Buffer.from('01020300041105122131410613516107227114328191a1082342b1c11552d1f02433627282090a161718191a25262728292a3435363738393a434445464748494a535455565758595a636465666768696a737475767778797a838485868788898a92939495969798999aa2a3a4a5a6a7a8a9aab2b3b4b5b6b7b8b9bac2c3c4c5c6c7c8c9cad2d3d4d5d6d7d8d9dae1e2e3e4e5e6e7e8e9eaf1f2f3f4f5f6f7f8f9fa', 'hex')]];

const codes = ([lengths, values]) => { const out = []; let code = 0, k = 0; for (let l = 1; l <= 16; l++) { for (let i = 0; i < lengths[l - 1]; i++) out[values[k++]] = [code++, l]; code <<= 1; } return out; };
const COS = Array.from({ length: 64 }, (_, i) => Math.cos((2 * (i & 7) + 1) * (i >> 3) * Math.PI / 16) * ((i >> 3) ? 0.5 : Math.SQRT1_2 / 2));

export function jpeg(rgb, wide, high, quality = 90) {
  const scale = quality < 50 ? 5000 / quality : 200 - quality * 2;
  const table = LIGHT.map((v) => Math.max(1, Math.min(255, Math.floor((v * scale + 50) / 100))));
  const dc = codes(DC), ac = codes(AC), out = Buffer.alloc(wide * high * 6 + 4096);
  let n = 0, bits = 0, held = 0;
  const bytes = (...b) => { for (const v of b) out[n++] = v; };
  const marker = (m, body) => { bytes(255, m, body.length + 2 >> 8, body.length + 2 & 255, ...body); };
  const put = (value, count) => { for (let i = count - 1; i >= 0; i--) { held = held << 1 | value >> i & 1; if (++bits === 8) { out[n++] = held; if (held === 255) out[n++] = 0; held = 0; bits = 0; } } };
  bytes(255, 0xd8);
  marker(0xe0, [0x4a, 0x46, 0x49, 0x46, 0, 1, 1, 0, 0, 1, 0, 1, 0, 0]);
  marker(0xdb, [0, ...ZIGZAG.map((i) => table[i])]);
  marker(0xc0, [8, high >> 8, high & 255, wide >> 8, wide & 255, 3, 1, 0x11, 0, 2, 0x11, 0, 3, 0x11, 0]);
  marker(0xc4, [0x00, ...DC[0], ...DC[1]]);
  marker(0xc4, [0x10, ...AC[0], ...AC[1]]);
  marker(0xda, [3, 1, 0, 2, 0, 3, 0, 0, 63, 0]);
  const last = [0, 0, 0], block = new Float64Array(64), half = new Float64Array(64), q = new Int32Array(64);
  const size = (v) => 32 - Math.clz32(Math.abs(v));
  const low = (v, s) => v < 0 ? v + (1 << s) - 1 : v;
  for (let y = 0; y < high; y += 8) for (let x = 0; x < wide; x += 8) for (let c = 0; c < 3; c++) {
    for (let j = 0; j < 8; j++) for (let i = 0; i < 8; i++) {
      const o = (Math.min(y + j, high - 1) * wide + Math.min(x + i, wide - 1)) * 3, r = rgb[o], g = rgb[o + 1], b = rgb[o + 2];
      block[j * 8 + i] = c === 0 ? 0.299 * r + 0.587 * g + 0.114 * b - 128 : c === 1 ? -0.168736 * r - 0.331264 * g + 0.5 * b : 0.5 * r - 0.418688 * g - 0.081312 * b;
    }
    for (let j = 0; j < 8; j++) for (let u = 0; u < 8; u++) { let s = 0; for (let i = 0; i < 8; i++) s += block[j * 8 + i] * COS[u * 8 + i]; half[j * 8 + u] = s; }
    for (let u = 0; u < 8; u++) for (let v = 0; v < 8; v++) { let s = 0; for (let j = 0; j < 8; j++) s += half[j * 8 + u] * COS[v * 8 + j]; q[v * 8 + u] = Math.round(s / table[v * 8 + u]); }
    const d = q[0] - last[c]; last[c] = q[0];
    const s = size(d); put(...dc[s]); if (s) put(low(d, s), s);
    let zeros = 0;
    for (let k = 1; k < 64; k++) {
      const v = q[ZIGZAG[k]];
      if (!v) { zeros++; continue; }
      while (zeros > 15) { put(...ac[0xf0]); zeros -= 16; }
      const t = size(v); put(...ac[zeros << 4 | t]); put(low(v, t), t); zeros = 0;
    }
    if (zeros) put(...ac[0]);
  }
  if (bits) put(255, 8 - bits);
  bytes(255, 0xd9);
  return Buffer.from(out.subarray(0, n));
}
