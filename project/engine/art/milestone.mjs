// An example of a baked model: a mossy milestone with a brass band, 1.3 m high, in one file and one picture.
// In a game's folder, `node engine/art/milestone.mjs` writes assets/milestone.glb. For a model of your own begin a file
// art/NAME.mjs in the game and take these from '../engine/art/sculpt.mjs'.
import { Model, loft, ball, lathe, noise, billows, clamp, ease, blend, hex } from './sculpt.mjs';
const { abs, floor } = Math;
const STONE = hex(0xb9ae98), DARK = hex(0x4c4336), MOSS = hex(0x55622f), PALE = hex(0xd8cfba), BRASS = hex(0xd9a04a), OLD = hex(0x5a3f22), GREEN = hex(0x4d8272);
/** What a place on the stone looks like: colour, roughness, metal, relief in metres. `cut`: how deep it is carved there.
 *  Cracks are thin and only in some places: wide ones everywhere look like the borders on a map. */
const stone = (p, n, cut = 0) => {
  const big = billows(p[0] * 5, p[1] * 5, p[2] * 5, 4), fine = noise(p[0] * 160, p[1] * 160, p[2] * 160), grit = noise(p[0] * 420, p[1] * 420, p[2] * 420);
  const crack = (1 - ease(0, 0.009, abs(billows(p[0] * 4 + 3, p[1] * 3, p[2] * 4, 4) - 0.5))) * ease(0.5, 0.62, billows(p[0] * 3 + 9, p[1] * 3, p[2] * 3, 2)), pit = ease(0.72, 0.82, noise(p[0] * 70, p[1] * 70, p[2] * 70));
  const streak = ease(0.55, 0.8, billows(p[0] * 14, p[1] * 1.2, p[2] * 14, 3)) * (1 - abs(n[1])), moss = ease(0.35, 0.8, n[1] + (big - 0.5) * 1.6) * ease(0.42, 0.6, big);
  let c = blend(STONE, PALE, ease(0.4, 0.7, big)); c = blend(c, DARK, clamp(cut * 0.75 + crack * 0.7 + pit * 0.5 + streak * 0.45)); c = blend(c, MOSS, moss * 0.85);
  return { c: c.map((v) => v * (0.88 + 0.24 * fine)), r: 0.82 + 0.14 * fine, m: 0, h: (big - 0.5) * 0.018 + fine * 0.0016 + grit * 0.0008 - crack * 0.007 - pit * 0.004 - cut * 0.014, o: 1 - 0.5 * crack - 0.3 * cut };
};
/** Brass: bright where it is rubbed, brown where it is old, green in the worst places. */
const brass = (p) => { const s = billows(p[0] * 30, p[1] * 30, p[2] * 30, 3), old = ease(0.45, 0.62, s), g = ease(0.62, 0.72, s); return { c: blend(blend(BRASS, OLD, old), GREEN, g * 0.7), r: 0.28 + 0.4 * old, m: 1 - 0.7 * g, h: s * 0.001 }; };
/** 1 on a carved line, 0 beside it. `away`: how far the place is from the middle of the line, in metres. */
const line = (away, half = 0.009) => 1 - ease(half * 0.5, half * 1.3, abs(away));

const m = new Model('milestone'), s = m.skin('milestone_stone_and_brass', 1024);
// the pillar: rows of x, y, z, half width, half depth in front and behind; `square` makes it four-sided with soft edges.
// Each row lies a little higher than the one before: two at the same height fold the shape over
const pillar = loft([[0, 0.14, 0, 0.170, 0.150, 0.150], [0, 0.55, 0.004, 0.160, 0.140, 0.140], [0.006, 1.02, 0.010, 0.148, 0.130, 0.130], [0.008, 1.16, 0.012, 0.140, 0.122, 0.122], [0.010, 1.24, 0.014, 0.090, 0.080, 0.080], [0.010, 1.27, 0.014, 0.004, 0.004, 0.004]], { square: 6 });
s.sheet(pillar, [48, 40], [1010, 600], (u, v, p, n) => {
  const x = p[0], y = p[1], front = ease(0.4, 0.8, -n[2]), z = u * 16 - floor(u * 16);
  const zigzag = line(y - 0.50 - 0.05 * abs(z * 2 - 1)), rows = Math.max(line(y - 0.46), line(y - 0.59));
  const arrow = Math.max(line(y - 0.98) * ease(0.085, 0.075, abs(x)), line(abs(y - 0.98) - (x + 0.08)) * ease(-0.012, -0.022, x) * ease(-0.09, -0.08, x));
  return stone(p, n, Math.max(zigzag, rows, front * arrow));
});
// a round foot with a worn step. A lathe needs a point inside it, or it comes out inside out
const foot = lathe([[0.0, 0.0], [0.34, 0.0], [0.34, 0.08], [0.32, 0.10], [0.26, 0.11], [0.26, 0.15], [0.24, 0.17], [0.0, 0.17]]); foot.middle = () => [0, 0.08, 0];
s.sheet(foot, [40, 14], [1010, 150], (u, v, p, n) => stone(p, n));
// the band round the pillar, and a rivet in the middle of each side
s.sheet(loft([[0.004, 0.722, 0.006, 0.140, 0.120, 0.120], [0.004, 0.738, 0.006, 0.166, 0.147, 0.147], [0.004, 0.797, 0.006, 0.165, 0.146, 0.146], [0.004, 0.813, 0.006, 0.140, 0.120, 0.120]], { square: 6 }), [48, 6], [1010, 80], (u, v, p) => brass(p));
for (const [x, z] of [[0.170, 0.006], [-0.162, 0.006], [0.004, 0.153], [0.004, -0.141]]) s.sheet(ball([x, 0.767, z], 0.014), [10, 7], [60, 40], (u, v, p) => brass(p));
m.save(process.cwd(), { far: 0.35, dark: 0.75, ground: 0 });
