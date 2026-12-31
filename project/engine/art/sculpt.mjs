// Shapes from formulas, straight into a .glb: no modeller, no packages, only Node.
// Two kinds of surface. `stuff`: colours in the corners, and the kit works out stone, metal or cloth by the material's
// name. `skin`: patches whose colour, relief, roughness and closed-in places are baked into one picture for the model.
import fs from 'node:fs';
import path from 'node:path';
import { jpeg } from './jpeg.mjs';

const { sin, cos, abs, min, max, floor, hypot, sqrt, PI, round } = Math;
export const tau = PI * 2;
export const clamp = (t, a = 0, b = 1) => max(a, min(b, t));
export const mix = (a, b, t) => a + (b - a) * t;
export const ease = (a, b, x) => { const t = clamp((x - a) / (b - a)); return t * t * (3 - 2 * t); };
export const add = (a, b) => [a[0] + b[0], a[1] + b[1], a[2] + b[2]];
export const sub = (a, b) => [a[0] - b[0], a[1] - b[1], a[2] - b[2]];
export const mul = (a, k) => [a[0] * k, a[1] * k, a[2] * k];
export const dot = (a, b) => a[0] * b[0] + a[1] * b[1] + a[2] * b[2];
export const cross = (a, b) => [a[1] * b[2] - a[2] * b[1], a[2] * b[0] - a[0] * b[2], a[0] * b[1] - a[1] * b[0]];
export const unit = (a) => { const l = hypot(a[0], a[1], a[2]) || 1; return [a[0] / l, a[1] / l, a[2] / l]; };
export const blend = (a, b, t) => [mix(a[0], b[0], t), mix(a[1], b[1], t), mix(a[2], b[2], t)];
/** A colour as one writes it, 0xRRGGBB, to 0..1 for the screen. */
export const hex = (h) => [(h >> 16 & 255) / 255, (h >> 8 & 255) / 255, (h & 255) / 255];
const linear = (c) => c.map((v) => max(0, v) ** 2.2);

/** Chance with a name of its own: the same numbers every time. */
export function dice(seed) {
  let s = seed >>> 0;
  const next = () => { s = s + 0x6d2b79f5 | 0; let t = Math.imul(s ^ s >>> 15, 1 | s); t = t + Math.imul(t ^ t >>> 7, 61 | t) ^ t; return ((t ^ t >>> 14) >>> 0) / 4294967296; };
  next.of = (a, b) => a + (b - a) * next();
  return next;
}
const hash = (x, y, z) => { let h = Math.imul(x, 0x27d4eb2d) ^ Math.imul(y, 0x165667b1) ^ Math.imul(z, 0x1b873593); h = Math.imul(h ^ h >>> 15, 0x85ebca6b); h = Math.imul(h ^ h >>> 13, 0xc2b2ae35); return ((h ^ h >>> 16) >>> 0) / 4294967296; };
/** Soft chance, 0 to 1. */
export function noise(x, y = 0, z = 0) {
  const i = floor(x), j = floor(y), k = floor(z);
  let a = x - i, b = y - j, c = z - k;
  a = a * a * (3 - 2 * a); b = b * b * (3 - 2 * b); c = c * c * (3 - 2 * c);
  const row = (jj, kk) => mix(hash(i, jj, kk), hash(i + 1, jj, kk), a);
  return mix(mix(row(j, k), row(j + 1, k), b), mix(row(j, k + 1), row(j + 1, k + 1), b), c);
}
export const billows = (x, y, z, n = 4) => { let s = 0, w = 0.5, t = 0; for (let i = 0; i < n; i++) { s += noise(x, y, z) * w; t += w; w *= 0.5; x = x * 2.03 + 7.1; y = y * 2.01 + 3.7; z = z * 2.02 + 1.9; } return s / t; };

/** A smooth way through rows of numbers. */
export function through(rows, t) {
  const n = rows.length - 1, f = clamp(t) * n, i = min(floor(f), n - 1), k = f - i;
  const a = rows[max(i - 1, 0)], b = rows[i], c = rows[i + 1], d = rows[min(i + 2, n)];
  return b.map((_, q) => { const p = a[q] ?? b[q]; return b[q] + 0.5 * k * (c[q] - p + k * (2 * p - 5 * b[q] + 4 * c[q] - d[q] + k * (3 * (b[q] - c[q]) + d[q] - p))); });
}
/** A body along a line. Rows: x, y, z, half width, half depth to one side and to the other. For a line that goes up the
 *  first side is behind (+z), for one that goes back (+z) it is below. `square`: 2 round, 4 nearly a box. */
export function loft(rows, { square = 2, twist = 0 } = {}) {
  const pw = (v) => (v < 0 ? -1 : 1) * abs(v) ** (2 / square);
  const at = (u, v) => {
    const r = through(rows, v), q = through(rows, min(v + 0.01, 1)), o = through(rows, max(v - 0.01, 0));
    const way = unit([q[0] - o[0], q[1] - o[1], q[2] - o[2]]);
    const wide = unit(sub([1, 0, 0], mul(way, way[0]))), side = cross(wide, way);
    const a = u * tau + twist * v, x = pw(cos(a)) * max(r[3], 0.0005), y = pw(sin(a)), d = max(y > 0 ? r[4] : r[5] ?? r[4], 0.0005) * y;
    return [r[0] + wide[0] * x + side[0] * d, r[1] + wide[1] * x + side[1] * d, r[2] + wide[2] * x + side[2] * d];
  };
  at.middle = (v) => through(rows, v).slice(0, 3);
  return at;
}
export const ball = (c, r) => { const s = typeof r === 'number' ? [r, r, r] : r; const f = (u, v) => { const a = u * tau, b = mix(0.012, PI - 0.012, v); return [c[0] + s[0] * cos(a) * sin(b), c[1] + s[1] * cos(b), c[2] + s[2] * sin(a) * sin(b)]; }; f.middle = () => c; return f; };
/** Turned on a lathe round the y axis. Rows: radius, height. */
export const lathe = (rows, smooth = false) => { const f = (u, v) => { const n = rows.length - 1, q = min(floor(v * n), n - 1), k = v * n - q; const r = smooth ? through(rows, v) : [mix(rows[q][0], rows[q + 1][0], k), mix(rows[q][1], rows[q + 1][1], k)]; return [cos(u * tau) * max(r[0], 0.0005), r[1], sin(u * tau) * max(r[0], 0.0005)]; }; return f; };
export function turned(p, [a, b, c]) {
  let [x, y, z] = p;
  [y, z] = [y * cos(a) - z * sin(a), y * sin(a) + z * cos(a)];
  [x, z] = [x * cos(b) + z * sin(b), z * cos(b) - x * sin(b)];
  return [x * cos(c) - y * sin(c), x * sin(c) + y * cos(c), z];
}

/** Triangles in boxes in boxes, to find out how much of the sky a place sees. */
class Tree {
  constructor(tris) {
    this.t = tris; const n = tris.length / 9;
    this.mid = new Float32Array(n * 3);
    for (let i = 0; i < n; i++) for (let k = 0; k < 3; k++) this.mid[i * 3 + k] = (tris[i * 9 + k] + tris[i * 9 + 3 + k] + tris[i * 9 + 6 + k]) / 3;
    this.ids = Uint32Array.from({ length: n }, (_, i) => i);
    this.root = n ? this.split(0, n) : null;
  }
  split(from, to) {
    const lo = [1e9, 1e9, 1e9], hi = [-1e9, -1e9, -1e9], { t, ids, mid } = this;
    for (let i = from; i < to; i++) for (let c = 0; c < 9; c++) { const v = t[ids[i] * 9 + c], k = c % 3; if (v < lo[k]) lo[k] = v; if (v > hi[k]) hi[k] = v; }
    if (to - from <= 6) return { lo, hi, from, to };
    const long = [0, 1, 2].reduce((a, k) => hi[k] - lo[k] > hi[a] - lo[a] ? k : a, 0);
    ids.subarray(from, to).sort((a, b) => mid[a * 3 + long] - mid[b * 3 + long]);
    const m = from + to >> 1;
    return { lo, hi, a: this.split(from, m), b: this.split(m, to) };
  }
  hits(o, d, far) {
    const { t, ids } = this, stack = [this.root], inv = d.map((v) => 1 / (abs(v) < 1e-9 ? 1e-9 : v));
    while (stack.length) {
      const n = stack.pop(); if (!n) continue;
      let a = 1e-4, b = far;
      for (let k = 0; k < 3; k++) { const p = (n.lo[k] - o[k]) * inv[k], q = (n.hi[k] - o[k]) * inv[k]; a = max(a, min(p, q)); b = min(b, max(p, q)); }
      if (a > b) continue;
      if (n.a) { stack.push(n.a, n.b); continue; }
      for (let i = n.from; i < n.to; i++) {
        const j = ids[i] * 9, e = [t[j + 3] - t[j], t[j + 4] - t[j + 1], t[j + 5] - t[j + 2]], f = [t[j + 6] - t[j], t[j + 7] - t[j + 1], t[j + 8] - t[j + 2]];
        const p = cross(d, f), det = dot(e, p); if (abs(det) < 1e-12) continue;
        const s = [o[0] - t[j], o[1] - t[j + 1], o[2] - t[j + 2]], u = dot(s, p) / det; if (u < 0 || u > 1) continue;
        const q = cross(s, e), v = dot(d, q) / det; if (v < 0 || u + v > 1) continue;
        const w = dot(f, q) / det; if (w > 1e-3 && w < far) return w;
      }
    }
    return 0;
  }
}
const WAYS = Array.from({ length: 28 }, (_, i) => { const y = sqrt(1 - (i + 0.5) / 28), a = i * 2.39996, r = sqrt(1 - y * y); return [r * cos(a), y, r * sin(a)]; });
function seen(tree, p, n, far) {
  const t = unit(abs(n[1]) < 0.9 ? cross(n, [0, 1, 0]) : cross(n, [1, 0, 0])), b = cross(n, t), o = add(p, mul(n, 0.004));
  let sum = 0;
  for (const w of WAYS) { const d = [0, 1, 2].map((k) => t[k] * w[0] + n[k] * w[1] + b[k] * w[2]), h = tree.hits(o, d, far); if (h) sum += 1 - h / far; }
  return 1 - sum / WAYS.length;
}

export class Model {
  constructor(name) { this.name = name; this.stuffs = []; this.skins = []; this.others = []; }

  /** A material without pictures. In its name stands what it is made of: `limestone`, `brass`, `sand`, `cloth`. */
  stuff(name, { color = 0xffffff, rough = 0.6, metal = 0, glow = 0 } = {}) {
    const s = { name, color: linear(hex(color)), rough, metal, glow, pos: [], nor: [], col: [], idx: [] };
    this.stuffs.push(s);
    const me = {
      s,
      corner(p, n, c) { s.pos.push(...p); s.nor.push(...n); s.col.push(...linear(c)); return s.pos.length / 3 - 1; },
      /** One flat triangle. */
      tri(a, b, c, ca, cb = ca, cc = ca, n = unit(cross(sub(b, a), sub(c, a)))) { const i = me.corner(a, n, ca); me.corner(b, n, cb); me.corner(c, n, cc); s.idx.push(i, i + 1, i + 2); },
      quad(a, b, c, d, col, n) { me.tri(a, b, c, col, col, col, n); me.tri(a, c, d, col, col, col, n); },
      /** A surface over u and v, 0 to 1. `out`: a place inside, or a function that says which way is out. */
      sheet(at, nu, nv, paint = () => [1, 1, 1], out = at.middle) {
        const g = gridded(at, nu, nv, out), first = s.pos.length / 3;
        for (let k = 0; k < g.p.length; k++) me.corner(g.p[k], g.n[k], paint(g.p[k], g.u[k], g.v[k], g.n[k]));
        for (const i of g.idx) s.idx.push(i + first);
        return me;
      },
      /** A flat piece with a worn edge that lies on the ground: a slab, a tile, an inlay. Points x, z round a middle.
       *  `lean`: only what is seen of a small one, without its sides. */
      piece(points, { y = 0, high = 0.05, edge = 0.012, paint = () => [1, 1, 1], tilt = [0, 0], rise = () => 0, move = (p) => p, inner = 0.75, lean = false } = {}) {
        let area = 0; const n = points.length;
        for (let i = 0; i < n; i++) { const a = points[i], b = points[(i + 1) % n]; area += a[0] * b[1] - b[0] * a[1]; }
        const pts = area > 0 ? [...points].reverse() : points, mx = pts.reduce((q, p) => q + p[0], 0) / n, mz = pts.reduce((q, p) => q + p[1], 0) / n;
        const away = (i) => { const a = pts[(i + n - 1) % n], b = pts[(i + 1) % n], d = [b[0] - a[0], b[1] - a[1]], l = hypot(...d) || 1; return [-d[1] / l, d[0] / l]; };
        const sign = (() => { const w = away(0); return w[0] * (pts[0][0] - mx) + w[1] * (pts[0][1] - mz) > 0 ? 1 : -1; })();
        const lift = (x, z) => y + tilt[0] * (x - mx) + tilt[1] * (z - mz);
        const up = unit([-tilt[0], 1, -tilt[1]]);
        const put = (x, yy, z, nn, k) => { const p = move([x, yy, z]), q = move([x + nn[0] * 0.01, yy + nn[1] * 0.01, z + nn[2] * 0.01]); return me.corner(p, unit(sub(q, p)), paint([x, yy, z], k)); };
        const rings = [[], [], [], [], []];
        for (let i = 0; i < n; i++) {
          const [x, z] = pts[i], [ax, az] = away(i).map((v) => v * sign), h = lift(x, z);
          const ix = x - ax * edge, iz = z - az * edge, jx = mix(mx, ix, inner), jz = mix(mz, iz, inner);
          rings[0].push(put(x, h - high, z, [ax, 0, az], 0));
          rings[1].push(put(x, h - edge, z, unit([ax, 0.35, az]), 1));
          rings[2].push(put(ix, lift(ix, iz) + rise(ix, iz) * 0.4, iz, unit([ax * 0.35 + up[0], up[1], az * 0.35 + up[2]]), 2));
          rings[3].push(put(jx, lift(jx, jz) + rise(jx, jz), jz, up, 3));
        }
        const c = put(mx, lift(mx, mz) + rise(mx, mz), mz, up, 4);
        for (let i = 0; i < n; i++) { const j = (i + 1) % n; if (lean) { const [a, b, d, e] = [rings[1][i], rings[1][j], rings[2][j], rings[2][i]]; s.idx.push(a, b, d, a, d, e, e, d, c); continue; } for (let r = 0; r < 3; r++) { const [a, b, d, e] = [rings[r][i], rings[r][j], rings[r + 1][j], rings[r + 1][i]]; s.idx.push(a, b, d, a, d, e); } s.idx.push(rings[3][i], rings[3][j], c); }
        return me;
      },
    };
    return me;
  }

  /** Patches that share one baked picture of `wide` by `high` texels. */
  skin(name, wide, high = wide) {
    const k = { name, wide, high, patches: [], hairs: [] };
    this.skins.push(k);
    const me = {
      /** `px`: texels of the patch. `look(u, v, p, n)` gives c (colour), r (roughness), m (metal), h (relief, metres), g (glow). */
      sheet(at, [nu, nv], px, look, { out = at.middle, open = false } = {}) { k.patches.push({ at, nu, nv, px, look, out, open }); return k.patches.length - 1; },
      /** One lock of hair: from a place, that way, so long and so wide, over the patch `from`. */
      hair(p, way, normal, long, wide, from, tone, droop = 0.3) { k.hairs.push({ p, way: unit(way), normal: unit(normal), long, wide, from, tone, droop }); },
    };
    return me;
  }
  /** Something near that takes light away, but isn't in the file. */
  beside(at, nu = 24, nv = 16) { this.others.push(gridded(at, nu, nv, at.middle)); }

  save(starter, { far = 0.5, dark = 0.75, ground = null } = {}) {
    const tris = [];
    const push = (g) => { for (const i of g.idx) tris.push(...g.p[i]); };
    for (const s of this.stuffs) if (!s.glow) for (const i of s.idx) tris.push(s.pos[i * 3], s.pos[i * 3 + 1], s.pos[i * 3 + 2]);
    for (const k of this.skins) for (const p of k.patches) { p.grid = gridded(p.at, p.nu, p.nv, p.out, p.open); if (!p.hidden) push(p.grid); }
    this.others.forEach(push);
    if (ground !== null) for (const q of [[-99, 99, 99, 99, 99, -99], [-99, 99, 99, -99, -99, -99]]) tris.push(q[0], ground, q[1], q[2], ground, q[3], q[4], ground, q[5]);
    const tree = new Tree(Float32Array.from(tris));
    const doc = { asset: { version: '2.0', generator: 'ORC BLOOD starters/art' }, scene: 0, scenes: [{ nodes: [0] }], nodes: [{ mesh: 0 }], meshes: [{ primitives: [] }], materials: [], accessors: [], bufferViews: [], buffers: [{ byteLength: 0 }] };
    const chunks = []; let size = 0, count = 0;
    const bin = (b, target) => { const pad = -b.length & 3; doc.bufferViews.push({ buffer: 0, byteOffset: size, byteLength: b.length, ...(target ? { target } : {}) }); chunks.push(b, Buffer.alloc(pad)); size += b.length + pad; return doc.bufferViews.length - 1; };
    const access = (data, type, n, ints) => {
      const a = ints ? (data.length && data.reduce((m, v) => max(m, v), 0) < 65535 ? Uint16Array.from(data) : Uint32Array.from(data)) : Float32Array.from(data);
      const acc = { bufferView: bin(Buffer.from(a.buffer, a.byteOffset, a.byteLength), ints ? 34963 : 34962), componentType: ints ? (a.BYTES_PER_ELEMENT === 2 ? 5123 : 5125) : 5126, count: data.length / n, type };
      if (type === 'VEC3' && !ints) { acc.min = [1e9, 1e9, 1e9]; acc.max = [-1e9, -1e9, -1e9]; for (let i = 0; i < a.length; i++) { acc.min[i % 3] = min(acc.min[i % 3], a[i]); acc.max[i % 3] = max(acc.max[i % 3], a[i]); } }
      doc.accessors.push(acc); return doc.accessors.length - 1;
    };
    for (const s of this.stuffs) {
      if (!s.idx.length) continue;
      if (!s.glow) for (let i = 0; i < s.pos.length; i += 3) { const a = 1 - dark * (1 - seen(tree, s.pos.slice(i, i + 3), s.nor.slice(i, i + 3), far)); for (let c = 0; c < 3; c++) s.col[i + c] *= max(a, 0.36); }
      doc.materials.push({ name: s.name, pbrMetallicRoughness: { baseColorFactor: [...s.color, 1], roughnessFactor: s.rough, metallicFactor: s.metal }, ...(s.glow ? { emissiveFactor: s.color.map((v) => min(1, v * s.glow)) } : {}) });
      doc.meshes[0].primitives.push({ attributes: { POSITION: access(s.pos, 'VEC3', 3), NORMAL: access(s.nor, 'VEC3', 3), COLOR_0: access(s.col.map((v) => min(v, 1)), 'VEC3', 3) }, indices: access(s.idx, 'SCALAR', 1, true), material: doc.materials.length - 1 });
      count += s.idx.length / 3;
    }
    for (const k of this.skins) {
      const made = bake(k, tree, far, dark);
      const texture = (rgb, q) => { (doc.images ??= []).push({ mimeType: 'image/jpeg', bufferView: bin(jpeg(rgb, k.wide, k.high, q)) }); (doc.textures ??= []).push({ source: doc.images.length - 1 }); return { index: doc.textures.length - 1 }; };
      const surface = texture(made.surface, 88);
      doc.materials.push({ name: k.name, pbrMetallicRoughness: { baseColorTexture: texture(made.color, 91), metallicRoughnessTexture: surface, roughnessFactor: 1, metallicFactor: 1 }, normalTexture: texture(made.normal, 93), occlusionTexture: surface, ...(made.glows ? { emissiveTexture: texture(made.glow, 88), emissiveFactor: [1, 1, 1] } : {}) });
      doc.meshes[0].primitives.push({ attributes: { POSITION: access(made.pos, 'VEC3', 3), NORMAL: access(made.nor, 'VEC3', 3), TEXCOORD_0: access(made.uv, 'VEC2', 2) }, indices: access(made.idx, 'SCALAR', 1, true), material: doc.materials.length - 1 });
      count += made.idx.length / 3;
    }
    doc.buffers[0].byteLength = size;
    const glb = rounded(packed(doc, Buffer.concat(chunks)));
    fs.writeFileSync(path.resolve(import.meta.dirname, '..', starter, 'assets', `${this.name}.glb`), glb);
    console.log(this.name, count, 'triangles,', round(glb.length / 1024), 'KB');
  }
}

/** One .glb out of its description and its data. */
function packed(doc, data) {
  const text = Buffer.from(JSON.stringify(doc)), json = Buffer.concat([text, Buffer.alloc(-text.length & 3, ' ')]), head = Buffer.alloc(20), mid = Buffer.alloc(8);
  head.write('glTF', 0); head.writeUInt32LE(2, 4); head.writeUInt32LE(28 + json.length + data.length, 8); head.writeUInt32LE(json.length, 12); head.write('JSON', 16);
  mid.writeUInt32LE(data.length, 0); mid.write('BIN\0', 4);
  return Buffer.concat([head, json, mid, data]);
}

/** The same file with its numbers in steps of about a sixteenth of a millimetre. Hundreds of thousands of numbers read as
 *  letters look like a mail address by chance now and then, and tools/guard.mjs refuses that; then another step is taken.
 *  The bounds in the file are those of the rounded numbers. */
export function rounded(glb) {
  const long = glb.readUInt32LE(12), doc = JSON.parse(glb.subarray(20, 20 + long)), address = /[\p{L}\p{N}._%+-]@(?:[\p{L}\p{N}-]{1,63}\.){1,8}\p{L}{2,24}/u;
  const reads = (b) => [b.toString('utf8'), ...[0, 1].flatMap((from) => { const half = Buffer.from(b.subarray(from, from + (b.length - from & ~1))), low = half.toString('utf16le'); return [low, half.swap16().toString('utf16le')]; })].some((t) => address.test(t.normalize('NFKC')));
  for (const step of [16384, 15000, 14000, 13000, 12000, 11000, 10000]) {
    const data = Buffer.from(glb.subarray(28 + long));
    for (const a of doc.accessors) if (a.componentType === 5126) {
      const v = doc.bufferViews[a.bufferView];
      if (a.min) { a.min.fill(Infinity); a.max.fill(-Infinity); }
      for (let i = 0; i < v.byteLength; i += 4) {
        const at = v.byteOffset + i;
        data.writeFloatLE(round(data.readFloatLE(at) * step) / step, at);
        if (a.min) { const k = i / 4 % a.min.length, x = data.readFloatLE(at); a.min[k] = min(a.min[k], x); a.max[k] = max(a.max[k], x); }
      }
    }
    const b = packed(doc, data);
    if (!reads(b)) return b;
  }
  return glb;
}

function gridded(at, nu, nv, out) {
  const p = [], n = [], u = [], v = [], idx = [], e = 0.002;
  let sign = 0;
  const middle = typeof out === 'function' ? out : () => out;
  for (let j = 0; j <= nv; j++) for (let i = 0; i <= nu; i++) {
    const a = i / nu, b = j / nv, q = at(a, b);
    const w = cross(sub(at(a + e, b), at(a - e, b)), sub(at(a, min(b + e, 1)), at(a, max(b - e, 0))));
    p.push(q); n.push(unit(w)); u.push(a); v.push(b);
    if (out) sign += dot(unit(w), unit(sub(q, middle(b, a)))) * hypot(...w) * 1e4;
  }
  const flip = out && sign < 0;
  if (flip) for (let i = 0; i < n.length; i++) n[i] = mul(n[i], -1);
  for (let j = 0; j < nv; j++) for (let i = 0; i < nu; i++) {
    const a = j * (nu + 1) + i, b = a + 1, c = a + nu + 1, d = c + 1;
    // no triangles without a surface, where a shape comes to a point
    for (const t of flip ? [[a, c, b], [b, c, d]] : [[a, b, c], [b, d, c]]) if (hypot(...cross(sub(p[t[1]], p[t[0]]), sub(p[t[2]], p[t[0]]))) > 1e-9) idx.push(...t);
  }
  return { p, n, u, v, idx, flip };
}

const GAP = 3;
function bake(k, tree, far, dark) {
  const { wide, high } = k, color = Buffer.alloc(wide * high * 3, 90), normal = Buffer.alloc(wide * high * 3), surface = Buffer.alloc(wide * high * 3, 200), glow = Buffer.alloc(wide * high * 3);
  for (let i = 0; i < normal.length; i += 3) { normal[i] = 128; normal[i + 1] = 128; normal[i + 2] = 255; }
  const pos = [], nor = [], uv = [], idx = [], byte = (v) => max(0, min(255, round(v * 255)));
  let glows = false, x = 0, y = 0, row = 0;
  // the highest first, in rows
  for (const p of [...k.patches].sort((a, b) => b.px[1] - a.px[1])) {
    const [w, h] = p.px;
    if (x + w + GAP * 2 > wide) { x = 0; y += row; row = 0; }
    if (w + GAP * 2 > wide || y + h + GAP * 2 > high) throw Error(`${k.name}: no room for a patch of ${w} by ${h} at ${x}, ${y}`);
    p.x = x + GAP; p.y = y + GAP; x += w + GAP * 2; row = max(row, h + GAP * 2);
  }
  for (const p of k.patches) {
    const [w, h] = p.px, W = w + GAP * 2, H = h + GAP * 2, g = p.grid, sees = g.p.map((q, i) => seen(tree, q, g.n[i], far));
    const at = new Float32Array(W * H * 3), up = new Float32Array(W * H * 3), looks = new Array(W * H), high_ = new Float32Array(W * H * 3);
    const get = (a, i, j) => { const o = (clamp(j, 0, H - 1) * W + clamp(i, 0, W - 1)) * 3; return [a[o], a[o + 1], a[o + 2]]; };
    const where = (i, j) => { let u = (i - GAP + 0.5) / w; if (p.open) u = clamp(u); return [u, clamp((j - GAP + 0.5) / h, 0.001, 0.999)]; };
    for (let j = 0; j < H; j++) for (let i = 0; i < W; i++) at.set(p.at(...where(i, j)), (j * W + i) * 3);
    const across = (a, i, j) => sub(get(a, i + 1, j), get(a, i - 1, j)), down = (a, i, j) => sub(get(a, i, j + 1), get(a, i, j - 1));
    const s = g.flip ? -1 : 1;
    for (let j = 0; j < H; j++) for (let i = 0; i < W; i++) {
      const jj = clamp(j, GAP, H - GAP - 1), n = mul(unit(cross(across(at, i, jj), down(at, i, jj))), s), o = j * W + i, q = get(at, i, j), [u, v] = where(i, j);
      const l = p.look(((u % 1) + 1) % 1, v, q, n); looks[o] = l;
      up.set(n, o * 3); high_.set(add(q, mul(n, l.h ?? 0)), o * 3);
    }
    for (let j = 0; j < H; j++) for (let i = 0; i < W; i++) {
      const o = j * W + i, t = ((p.y - GAP + j) * wide + p.x - GAP + i) * 3, l = looks[o], jj = clamp(j, GAP, H - GAP - 1), n = get(up, i, j);
      const du = across(at, i, jj), dv = down(at, i, jj), right = unit(sub(du, mul(n, dot(n, du))));
      let top = cross(n, right); if (dot(top, dv) > 0) top = mul(top, -1);
      const m = mul(unit(cross(across(high_, i, jj), down(high_, i, jj))), s);
      const b = unit([dot(m, right), dot(m, top), max(dot(m, n), 0.12)]);
      normal[t] = byte(b[0] * 0.498 + 0.502); normal[t + 1] = byte(b[1] * 0.498 + 0.502); normal[t + 2] = byte(b[2] * 0.498 + 0.502);
      const [u, v] = where(i, j), gu = (((u % 1) + 1) % 1) * p.nu, gv = v * p.nv, a = min(floor(gu), p.nu - 1), c = min(floor(gv), p.nv - 1), q = c * (p.nu + 1) + a;
      const see = 1 - dark * (1 - mix(mix(sees[q], sees[q + 1], gu - a), mix(sees[q + p.nu + 1], sees[q + p.nu + 2], gu - a), gv - c));
      for (let z = 0; z < 3; z++) { color[t + z] = byte(l.c[z] * (0.6 + 0.4 * see)); if (l.g) glow[t + z] = byte(l.c[z] * l.g); }
      if (l.g) glows = true;
      surface[t] = byte(see * (l.o ?? 1)); surface[t + 1] = byte(clamp(l.r ?? 0.7, 0.05, 1)); surface[t + 2] = byte(l.m ?? 0);
    }
    const first = pos.length / 3;
    for (let i = 0; i < g.p.length; i++) { pos.push(...g.p[i]); nor.push(...g.n[i]); uv.push((p.x + g.u[i] * w) / wide, (p.y + g.v[i] * h) / high); }
    for (const i of g.idx) idx.push(i + first);
  }
  for (const s of k.hairs) {
    const p = k.patches[s.from], side = unit(cross(s.way, s.normal)), u = (p.x + 2 + s.tone * (p.px[0] - 8)) / wide, du = 4 / wide, first = pos.length / 3;
    const put = (along, off, lean) => { const q = add(add(s.p, mul(s.way, along * s.long)), add(mul(side, off * s.wide), mul(s.normal, s.long * (0.10 * sin(along * PI) - s.droop * along * along * 0.35)))); for (const f of [1, -1]) { pos.push(...q); nor.push(...unit(add(s.normal, mul(side, off * 0.9)))); uv.push(u + du * (off + 0.5), (p.y + 1 + along * (p.px[1] - 3)) / high); } };
    put(0, -0.5); put(0, 0.5); put(0.5, -0.42); put(0.5, 0.42); put(1, 0);
    for (const [a, b, c] of [[0, 1, 2], [1, 3, 2], [2, 3, 4]]) idx.push(first + a * 2, first + b * 2, first + c * 2, first + a * 2 + 1, first + c * 2 + 1, first + b * 2 + 1);
  }
  return { color, normal, surface, glow, glows, pos, nor, uv, idx };
}
