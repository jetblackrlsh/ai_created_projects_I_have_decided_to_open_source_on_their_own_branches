// What things are made of, worked out from numbers: stone, brick, wood, worn metal. Nothing is stored and nothing repeats.
// Places are metres from the thing's middle along its own sides, so a pattern moves with the thing. After a change:
// node kit/plain/make-shader.mjs

fn chance(cell: vec3i) -> f32 {
  var h = u32(cell.x) * 0xa1c3f8e5u + u32(cell.y) * 0x9b52d74fu + u32(cell.z) * 0xe60d3b29u;
  h = (h ^ (h >> 13u)) * 0xb3f6a94du;
  h ^= h >> 16u;
  return f32(h >> 8u) / 16777216.0;
}
// Soft chance between whole numbers, 0 to 1.
fn cloudy(p: vec3f) -> f32 {
  let c = vec3i(floor(p));
  let f = fract(p);
  let k = f * f * (3.0 - 2.0 * f);
  var sum = 0.0;
  for (var i = 0; i < 8; i++) {
    let o = vec3i(i & 1, (i >> 1) & 1, i >> 2);
    let w = mix(1.0 - k, k, vec3f(o));
    sum += chance(c + o) * w.x * w.y * w.z;
  }
  return sum;
}

// Thin lines where the noise goes through its middle: cracks, veins, scratches. 1 on the line.
fn line(n: f32, wide: f32) -> f32 { return 1.0 - smoothstep(0.0, wide, abs(n - 0.5)); }

// The numbers are those of `kit.Stuff`.
const STONE = 1u;
const BRICK = 2u;
const TILE = 3u;
const WOOD = 4u;
const METAL = 5u;
const RUST = 6u;
const SAND = 7u;
const EARTH = 8u;
const GRASS = 9u;
const SNOW = 10u;
const CLOTH = 11u;
const LIMESTONE = 12u;
const LEAVES = 13u;
// one leaf by itself, made of triangles
const LEAF = 14u;
// pale stone that has stood outside for a few hundred years
const OLD_STONE = 15u;

struct Made {
  // times the thing's own colour, and a colour that covers so much of it (w)
  tint: vec3f,
  over: vec4f,
  // added to the roughness; metal is multiplied
  rough: f32,
  metal: f32,
  // metres that the surface stands out
  high: f32,
  // how closed in
  open: f32,
}

// Three chances from one.
fn three(cell: vec3i) -> vec3f {
  var h = u32(cell.x) * 0xd36b8f17u + u32(cell.y) * 0xa94c71e3u + u32(cell.z) * 0xc7e52d5bu;
  h = (h ^ (h >> 15u)) * 0xe3a7c94du;
  h ^= h >> 13u;
  return vec3f(f32(h & 1023u), f32((h >> 10u) & 1023u), f32((h >> 20u) & 1023u)) / 1023.0;
}
// Broken into pieces with flat sides, as stone and dry earth are: how far the middle of the own piece is, how far the
// nearest crack, and a chance for each piece.
fn pieces(p: vec3f) -> vec3f {
  let c = vec3i(floor(p - 0.5));
  var first = 9.0;
  var second = 9.0;
  var own = 0.0;
  for (var i = 0; i < 8; i++) {
    let o = c + vec3i(i & 1, (i >> 1) & 1, i >> 2);
    let r = three(o);
    let d = vec3f(o) + 0.15 + 0.7 * r - p;
    let far = dot(d, d);
    if (far < first) { second = first; first = far; own = r.x; } else if (far < second) { second = far; }
  }
  return vec3f(sqrt(first), sqrt(second) - sqrt(first), own);
}

// Leaves that lie every which way over each other: how far inside the uppermost one (0 at its edge or between them), how near
// its middle rib, and a chance for each. They lie along the surface, whose normal is `side`, or one would see them cut across
// and round. None is longer than the cells that are looked at, so none is cut off.
fn leaves(p: vec3f, side: vec3f) -> vec3f {
  let c = vec3i(floor(p - 0.5));
  var best = vec3f(0.0, 0.0, 0.5);
  var top = -1.0;
  for (var i = 0; i < 8; i++) {
    let o = c + vec3i(i & 1, (i >> 1) & 1, i >> 2);
    let r = three(o);
    let any = three(o + 57) - 0.5;
    let q = any - side * dot(any, side) * 0.85;
    let way = q / max(length(q), 0.01);
    let d = p - (vec3f(o) + 0.15 + 0.7 * r);
    let along = dot(d, way);
    let across = length(d - way * along);
    // pointed at both ends
    let wide = 0.40 * (1.0 - along * along / 0.4225);
    let inside = 1.0 - across / max(wide, 0.001);
    if (wide > 0.0 && inside > 0.0 && r.y > top) { top = r.y; best = vec3f(inside, 1.0 - smoothstep(0.0, 0.05, across), r.z); }
  }
  return best;
}

// `side`: its own normal. `long`: which of its own axes the grain of wood runs along. `below`: metres below its upper edge.
// `near`: 1 near, 0 where a few centimetres are a pixel; `fine`: the same for a centimetre. `many`: false on the low level,
// which leaves out the finest layers.
fn made_of(kind: u32, at: vec3f, side: vec3f, long: vec3f, below: f32, near: f32, fine: f32, many: bool) -> Made {
  var m = Made(vec3f(1.0), vec4f(0.0), 0.0, 1.0, 0.0, 1.0);
  let big = cloudy(at * 1.7 + 19.0);
  let middle = cloudy(at * 6.3 + 5.0);
  var small = 0.5;
  var grit = 0.5;
  if (many && near > 0.0) { small = mix(0.5, cloudy(at * 31.0), near); }
  if (many && fine > 0.0) { grit = mix(0.5, chance(vec3i(floor(at * 260.0))), fine); }
  let spots = big * 0.5 + middle * 0.35 + small * 0.15 - 0.5;
  // the two axes that lie in this side
  let a = abs(side);
  let flat_ = select(select(at.xy, at.zy, a.x > a.z), at.xz, a.y > max(a.x, a.z));
  switch kind {
    case STONE: {
      // large blocks broken off, small flakes on them, and grains of other minerals
      let blocks = pieces(at * 2.3 + (middle - 0.5) * 0.35);
      let flakes = pieces(at * 9.0 + (small - 0.5) * 0.3);
      let crack = (1.0 - smoothstep(0.0, 0.05 + 0.05 * small, blocks.y)) * smoothstep(0.42, 0.56, big);
      let chip = 1.0 - smoothstep(0.0, 0.16, flakes.y);
      let dark = smoothstep(0.90, 0.95, grit) * fine;
      let light = smoothstep(0.08, 0.04, grit) * fine;
      m.tint = vec3f(0.86 + 0.26 * blocks.z + spots * 0.5 + (flakes.z - 0.5) * 0.16) * mix(vec3f(1.05, 1.0, 0.93), vec3f(0.95, 0.99, 1.06), big);
      m.tint *= (1.0 - 0.72 * crack) * (1.0 - 0.45 * dark) * (1.0 + 0.5 * light) * (0.94 + 0.12 * small);
      m.rough = 0.14 + spots * 0.2 - 0.25 * light;
      m.high = blocks.z * 0.020 - blocks.x * 0.010 + (flakes.z * 0.0022 - flakes.x * 0.004) - crack * 0.014 + (small - 0.5) * 0.004;
      m.open = (1.0 - 0.6 * crack) * (1.0 - 0.12 * chip);
    }
    case BRICK, TILE: {
      let is_brick = kind == BRICK;
      let size = select(vec2f(0.5, 0.5), vec2f(0.25, 0.08), is_brick);
      var p = flat_ / size;
      if (is_brick) { p.x += 0.5 * f32(i32(floor(p.y)) & 1); }
      let cell = vec2i(floor(p));
      let one = three(vec3i(cell, i32(a.y > 0.7) * 7 + 3));
      // corners knocked off, more on some than on others
      let worn_off = (small - 0.35) * select(0.004, 0.018, is_brick) * (0.3 + 1.4 * one.y);
      let from_edge = (0.5 - abs(fract(p) - 0.5)) * size - max(worn_off, 0.0) + (middle - 0.5) * 0.003;
      let gap = select(0.004, 0.006, is_brick);
      // the joint blurs as it gets thinner than a pixel
      let solid = mix(0.86, smoothstep(gap * 0.6, gap * 1.7, min(from_edge.x, from_edge.y)), fine);
      // each from another corner of the kiln: pale, red or burnt dark
      let burnt = smoothstep(0.80, 0.97, one.z);
      m.tint = vec3f((0.70 + 0.55 * one.x) * (1.0 + spots * 0.55 + (small - 0.5) * 0.3)) * mix(vec3f(1.10, 0.95, 0.88), vec3f(0.92, 1.0, 1.08), one.y);
      if (is_brick) { m.tint *= mix(vec3f(1.0), vec3f(0.42, 0.40, 0.46), burnt); } else { m.tint = mix(vec3f(1.0), m.tint, 0.55); }
      // lime that ran out of the joints
      let lime = smoothstep(0.58, 0.80, middle * 0.6 + big * 0.4) * select(0.0, 0.35, is_brick);
      m.over = mix(vec4f(vec3f(0.62, 0.58, 0.52), lime * solid), vec4f(vec3f(0.40, 0.375, 0.335) * (0.7 + 0.6 * small), 1.0), 1.0 - solid);
      m.rough = select(-0.18 + one.z * 0.12, 0.25, is_brick) * solid + 0.3 * (1.0 - solid) + spots * 0.15;
      m.high = solid * select(0.004, 0.009, is_brick) + (one.y - 0.5) * 0.004 * solid + (small - 0.5) * select(0.0008, 0.005, is_brick) + spots * 0.004;
      m.open = mix(0.45, 1.0, solid);
    }
    case WOOD: {
      let along = dot(at, long);
      let across = at - long * along;
      if (abs(dot(side, long)) > 0.72) {
        // sawn through: rings round a heart that isn't quite in the middle, and cracks from there outwards
        let from_heart = across + vec3f(0.031, 0.027, 0.036);
        let far = length(from_heart) + (middle - 0.5) * 0.03 + (small - 0.5) * 0.006;
        let ring = fract(far * 62.0);
        let late = smoothstep(0.55, 0.95, ring) * (1.0 - smoothstep(0.95, 1.0, ring));
        let turn = atan2(dot(from_heart, vec3f(1.0, 0.6, 0.0)), dot(from_heart, vec3f(0.0, 0.6, 1.0)));
        let split = (1.0 - smoothstep(0.0, 0.05, abs(fract(turn * 1.11 + 0.3) - 0.5 + (small - 0.5) * 0.08))) * smoothstep(0.25, 0.0, length(from_heart) * (0.5 + big));
        m.tint = vec3f(1.12, 1.02, 0.88) * (1.0 - 0.42 * late * near) * (1.0 - 0.7 * split) * (0.92 + 0.2 * middle);
        m.rough = 0.25;
        m.high = late * 0.0015 - split * 0.006 + (grit - 0.5) * 0.0008;
        m.open = 1.0 - 0.5 * split;
      } else {
        // boards 14 cm wide, each from another tree
        let wide = (across.x + across.z + across.y * 0.62) / 0.14;
        let board = floor(wide);
        let from_edge = abs(fract(wide) - 0.5);
        let own = three(vec3i(i32(board), 5, 9));
        let trunk = across + own * 3.0;
        // the rings cut lengthwise: long narrow flames
        let bent = cloudy(trunk * 7.0 + long * (along * 0.7 + own.x * 9.0));
        let flame = fract((bent * 1.6 + dot(trunk, vec3f(1.0, 0.7, 1.0)) * 4.0) * 5.0);
        let late = smoothstep(0.35, 0.92, flame) * (1.0 - smoothstep(0.92, 1.0, flame));
        // fibres and open pores, forty times as long as they are wide
        let fibre = mix(0.5, cloudy(across * 210.0 + long * along * 5.0), near);
        let pore = smoothstep(0.70, 0.80, mix(0.5, cloudy(across * 330.0 + long * along * 14.0 + 40.0), fine));
        let knot_at = across * 5.0 + long * (along * 1.9 + own.y * 5.0);
        let knot = pieces(knot_at + 3.0);
        let eye = (1.0 - smoothstep(0.05, 0.22, knot.x)) * step(0.72, knot.z);
        let joint = smoothstep(0.5, 0.480, from_edge);
        m.tint = mix(vec3f(1.12, 1.04, 0.94), vec3f(0.58, 0.47, 0.38), late * 0.75) * (0.80 + 0.34 * fibre) * (0.74 + 0.5 * own.z);
        m.tint *= (1.0 - 0.5 * pore) * (1.0 - 0.62 * eye) * mix(0.22, 1.0, joint);
        m.rough = 0.08 + late * -0.12 + pore * 0.2 + (1.0 - joint) * 0.2;
        m.high = late * 0.0014 + (fibre - 0.5) * 0.0032 - pore * 0.0016 + joint * 0.006 + eye * 0.002;
        m.open = mix(0.4, 1.0, joint);
      }
    }
    case METAL, RUST: {
      // rolled one way, dented a little, scratched
      let brushed = mix(0.5, cloudy(vec3f(at.x * 4.0, at.y * 190.0, at.z * 4.0)), near);
      let scratch = line(cloudy(vec3f(at.x * 7.0 + at.y * 3.0, at.y * 1.3 - at.x * 0.7, at.z * 7.0) + 60.0), 0.010) * step(0.52, middle) * fine;
      m.tint = vec3f(1.0 + spots * 0.22 + scratch * 0.4);
      m.rough = spots * 0.30 + (brushed - 0.5) * 0.14 + scratch * 0.1;
      m.high = (big - 0.5) * 0.006 + (brushed - 0.5) * 0.0005 - scratch * 0.0012;
      if (kind == RUST) {
        // it begins in pits and eats on from there, in ever smaller spots: never a smooth edge
        let pit = pieces(at * 34.0);
        let tiny = mix(0.5, cloudy(at * 95.0 + 7.0), fine);
        let bite = big * 0.40 + middle * 0.26 + small * 0.20 + tiny * 0.14 + (0.4 - pit.x) * 0.10;
        let eaten = smoothstep(0.505, 0.545, bite);
        let deep = smoothstep(0.56, 0.68, bite);
        // a brown breath of it round every spot
        let stain = smoothstep(0.43, 0.52, bite) * 0.45;
        let young = vec3f(0.47, 0.155, 0.032);
        let old = vec3f(0.085, 0.030, 0.016);
        let color = mix(mix(young, vec3f(0.25, 0.075, 0.022), tiny), old, deep * (0.45 + 0.55 * small)) * (0.75 + 0.5 * grit);
        m.over = vec4f(mix(vec3f(0.22, 0.13, 0.075), color, eaten), max(eaten, stain));
        m.metal = 1.0 - max(eaten, stain * 0.7);
        m.rough = mix(m.rough - 0.10, 0.62 + (tiny - 0.5) * 0.2, max(eaten, stain * 0.5));
        // flakes stand off, pits go in
        m.high += eaten * ((tiny - 0.4) * 0.0035 + (small - 0.4) * 0.005) - deep * (0.6 - pit.x) * 0.007;
        // what is still bare was hammered once
        let blow = pieces(at * 15.0 + 4.0);
        m.high += (1.0 - eaten) * blow.x * blow.x * 0.0045;
        m.rough += (1.0 - eaten) * ((blow.z - 0.5) * 0.16 + (tiny - 0.5) * 0.12);
        m.open = 1.0 - deep * 0.35 * (1.0 - pit.x);
      }
    }
    case SAND, SNOW: {
      let is_snow = kind == SNOW;
      let ripple = 0.5 + 0.5 * sin((at.x * 0.6 + at.z + cloudy(at * 1.1) * 1.6) * select(34.0, 9.0, is_snow));
      let crest = ripple * ripple;
      m.tint = vec3f(1.0 + spots * select(0.34, 0.08, is_snow) + (grit - 0.5) * select(0.30, 0.05, is_snow)) * mix(select(vec3f(0.86, 0.80, 0.72), vec3f(0.86, 0.93, 1.06), is_snow), vec3f(1.04), crest);
      // single crystals that catch the sun
      let spark = smoothstep(0.985, 0.995, grit) * fine;
      m.rough = select(0.25, 0.1, is_snow) + spots * 0.1 - spark * 0.55;
      m.high = crest * select(0.005, 0.012, is_snow) * near + spots * 0.03 + (small - 0.5) * 0.004 + (grit - 0.5) * 0.0006;
      m.open = 0.88 + 0.12 * crest;
    }
    case EARTH, GRASS: {
      // on a steep side grass hangs only from the edge, and below it is the ground it grows on
      let hangs = 0.05 + 0.10 * middle + 0.07 * mix(0.5, cloudy(vec3f(at.x * 60.0, 3.0, at.z * 60.0)), near);
      let is_grass = kind == GRASS && (side.y > 0.45 || (below < hangs && side.y > -0.2));
      if (is_grass) {
        // from the edge the blades hang apart and bent, not combed
        let sway = (cloudy(vec3f(at.x * 17.0, at.y * 14.0, at.z * 17.0)) - 0.5) * 0.05;
        let blades = mix(0.5, cloudy(vec3f((at.x + sway) * 80.0, at.y * 16.0, (at.z - sway) * 80.0)), near);
        let tufts = pieces(vec3f(at.x * 13.0, at.y * 3.0, at.z * 13.0));
        let dry = smoothstep(0.46, 0.74, big * 0.55 + middle * 0.45);
        let tip = saturate(blades * 1.5 - 0.35) * (1.0 - tufts.x * 0.6);
        m.tint = vec3f(0.42 + 1.05 * tip + spots * 0.4) * mix(vec3f(0.80, 1.0, 0.72), vec3f(1.45, 1.12, 0.70), dry * (0.5 + 0.5 * tufts.z));
        m.rough = 0.25;
        m.high = tip * 0.022 + (1.0 - tufts.x) * 0.018 + spots * 0.04;
        m.open = 0.45 + 0.55 * tip;
      } else {
        // clods, crumbs and a few pebbles
        let clods = pieces(at * vec3f(7.0, 9.0, 7.0) + (small - 0.5) * 0.5);
        let crumbs = pieces(at * 27.0);
        // some of all sizes, and none quite round
        let pebble = step(0.945, crumbs.z) * (1.0 - smoothstep(0.10, 0.30, crumbs.x + (small - 0.5) * 0.35 + (big - 0.5) * 0.3));
        // layers, where one looks at it from the side
        let layer = smoothstep(0.35, 0.65, cloudy(vec3f(at.x * 0.8, at.y * 9.0, at.z * 0.8) + 70.0)) * (1.0 - a.y);
        m.tint = vec3f(0.62 + 0.42 * clods.z + 0.35 * (crumbs.z - 0.5) + spots * 0.6 - layer * 0.28) * (1.0 - 0.35 * (1.0 - smoothstep(0.0, 0.14, clods.y)));
        let stony = vec3f(0.17, 0.15, 0.125) * (0.5 + crumbs.y);
        // under grass the ground has a colour of its own, whatever green the grass is
        let soil = vec3f(0.115, 0.066, 0.038) * m.tint;
        m.over = select(vec4f(stony, pebble * near), vec4f(mix(soil, stony, pebble * near), 1.0), kind == GRASS);
        m.rough = 0.3 - pebble * 0.2;
        m.high = (0.6 - clods.x) * 0.026 + (0.5 - crumbs.x) * 0.007 + pebble * 0.006 + (grit - 0.5) * 0.001;
        m.open = 0.55 + 0.45 * smoothstep(0.0, 0.2, clods.y);
      }
    }
    case LIMESTONE: {
      // laid down in thin layers, full of pores, worn pale where feet and weather come
      let bed = cloudy(vec3f(at.x * 0.9, at.y * 13.0, at.z * 0.9) + 31.0);
      let cloud_ = cloudy(at * 3.1 + 11.0);
      let worn_ = smoothstep(0.50, 0.74, big * 0.5 + cloud_ * 0.3 + small * 0.2);
      // pores in crowds, never in lines
      let crowd = smoothstep(0.42, 0.66, middle);
      let holes = pieces(at * 42.0);
      let pore = (1.0 - smoothstep(0.10, 0.26, holes.x)) * step(0.55, holes.z) * crowd * near;
      let pit = (1.0 - smoothstep(0.08, 0.30, pieces(at * 11.0 + 5.0).x)) * step(0.60, big) * 0.6;
      m.tint = vec3f(0.90 + 0.16 * cloud_ + (bed - 0.5) * 0.14 * (1.0 - a.y * 0.6) + (small - 0.5) * 0.12 + (grit - 0.5) * 0.07);
      m.tint *= mix(vec3f(0.98, 0.95, 0.90), vec3f(1.10, 1.09, 1.07), worn_) * (1.0 - 0.45 * pore) * (1.0 - 0.18 * pit);
      // grains of spar that glint
      let spar = smoothstep(0.988, 0.996, grit) * fine;
      m.rough = 0.12 - worn_ * 0.20 + pore * 0.2 - spar * 0.5;
      m.high = (cloud_ - 0.5) * 0.007 + (small - 0.5) * 0.0028 + (bed - 0.5) * 0.002 * (1.0 - a.y) - pore * 0.0026 - pit * 0.004 + (grit - 0.5) * 0.0005;
      m.open = 1.0 - 0.35 * pore - 0.12 * pit;
    }
    case LEAVES: {
      // tufts of single leaves, green on every side: treetops, bushes, hedges
      let tuft = pieces(at * 3.6 + (middle - 0.5) * 0.8);
      let over = leaves(at * 12.0, side);
      let under = leaves(at * 13.0 + 31.0, side);
      // where no leaf lies on top one sees those below, in their shade
      let on_top = smoothstep(0.0, 0.12, over.x);
      let leaf = mix(under * vec3f(0.6, 1.0, 1.0), over, on_top);
      let shows = mix(0.68, mix(0.20 + 0.50 * smoothstep(0.0, 0.12, under.x), 1.0, on_top), near);
      let own = mix(0.5, leaf.z, near);
      // between the tufts one looks into the dark of the tree
      let deep = smoothstep(0.38, 0.80, tuft.x);
      m.tint = vec3f(1.05 + 0.75 * own + spots * 0.5 + 0.22 * leaf.y * near) * shows * 1.25 * (1.0 - 0.42 * deep);
      m.tint *= mix(vec3f(0.82, 0.98, 0.84), vec3f(1.26, 1.10, 0.72), own * 0.6 + tuft.z * 0.4);
      // so many edges scatter the light: no shine of the sky round the rim
      m.rough = 0.34 - own * 0.08 * near;
      m.high = (0.8 - tuft.x) * 0.055 + (on_top * 0.006 + sqrt(leaf.x) * 0.005 - leaf.y * 0.0015) * near;
      m.open = (1.0 - 0.35 * deep) * mix(1.0, 0.55 + 0.45 * shows, near);
    }
    case OLD_STONE: {
      let wide = cloudy(at * 0.55 + 41.0);
      let cloud_ = cloudy(at * 3.1 + 11.0);
      // rain runs down the sides and takes dirt along: long thin streaks, thickest below an edge
      let steep = 1.0 - smoothstep(0.35, 0.8, a.y);
      let run = cloudy(vec3f(at.x * 9.0, at.y * 0.55, at.z * 9.0) + 23.0) * 0.6 + cloudy(vec3f(at.x * 27.0, at.y * 1.3, at.z * 27.0) + 3.0) * 0.4;
      let streak = smoothstep(0.50, 0.74, run + (wide - 0.5) * 0.35) * steep;
      // soot and algae lie in large uneven patches
      let grime = smoothstep(0.44, 0.76, wide * 0.55 + cloud_ * 0.30 + small * 0.15);
      // lichen: round spots in crowds, pale grey and ochre, some dark
      let spot = pieces(at * 7.5 + (small - 0.5) * 0.55);
      let crowd = smoothstep(0.50, 0.66, big * 0.6 + wide * 0.4);
      let lichen = (1.0 - smoothstep(0.24, 0.40, spot.x + (small - 0.5) * 0.18)) * step(0.50, spot.z) * crowd;
      // cracks where the noise goes through its middle, here and there
      let crack = line(cloudy(at * 1.9 + (cloud_ - 0.5) * 0.7 + 90.0), 0.007 + 0.010 * small) * smoothstep(0.50, 0.62, middle) * near;
      let hole = pieces(at * 26.0);
      let pit = (1.0 - smoothstep(0.10, 0.30, hole.x)) * step(0.58, hole.z) * near;
      let chip = pieces(at * 5.2 + 17.0 + (small - 0.5) * 0.5);
      m.tint = vec3f(0.86 + 0.26 * cloud_ + (small - 0.5) * 0.20 + (grit - 0.5) * 0.10 + (chip.z - 0.5) * 0.10);
      m.tint *= mix(vec3f(1.05, 1.0, 0.92), vec3f(0.90, 0.93, 0.94), wide);
      m.tint *= mix(vec3f(1.0), vec3f(0.60, 0.56, 0.49), grime * 0.75);
      m.tint *= mix(vec3f(1.0), vec3f(0.42, 0.39, 0.34), streak * 0.70);
      m.tint = mix(m.tint, select(vec3f(0.88, 0.70, 0.36), vec3f(0.72, 0.78, 0.70), spot.z > 0.72) * (0.75 + 0.5 * small), lichen * 0.62);
      m.tint *= (1.0 - 0.75 * crack) * (1.0 - 0.45 * pit);
      // moss keeps to what looks up and stays damp
      let damp = smoothstep(0.55, 0.95, side.y) * smoothstep(0.60, 0.84, big * 0.35 + middle * 0.30 + small * 0.35 + (wide - 0.5) * 0.45);
      m.over = vec4f(mix(vec3f(0.055, 0.075, 0.022), vec3f(0.16, 0.19, 0.055), small * 0.6 + grit * 0.4), damp * 0.62);
      m.rough = 0.22 + (small - 0.5) * 0.16 + 0.1 * grime;
      m.high = (cloud_ - 0.5) * 0.020 + (chip.z - 0.5) * 0.007 * near + (small - 0.5) * 0.0055 + (grit - 0.5) * 0.0008 - crack * 0.009 - pit * 0.0045 + lichen * 0.0014 + damp * (0.004 + 0.006 * small);
      m.open = (1.0 - 0.5 * crack) * (1.0 - 0.35 * pit);
    }
    case LEAF: {
      m.tint = vec3f(0.86 + 0.28 * middle);
    }
    case CLOTH: {
      // over two, under two: a twill, its threads three millimetres wide
      let thread = flat_ * 330.0;
      let over = step(0.5, fract((floor(thread.x) + floor(thread.y)) * 0.25));
      let round_ = mix(abs(sin(thread.y * 3.1416)), abs(sin(thread.x * 3.1416)), over);
      let twill = 0.5 + 0.5 * sin((flat_.x + flat_.y) * 260.0);
      let weave = mix(0.5, mix(twill, round_, fine), near);
      let fold = cloudy(at * vec3f(2.6, 0.7, 2.6) + 8.0);
      m.tint = vec3f(0.62 + weave * 0.62 + spots * 0.4) * (0.92 + 0.16 * fold);
      m.rough = 0.35;
      m.high = weave * 0.0022 + (fold - 0.5) * 0.05;
      m.open = 0.72 + 0.28 * weave;
    }
    default: {
      // no paint is quite even
      // the brush leaves fine tears and a grain, and here and there it is rubbed smoother
      let rubbed = smoothstep(0.52, 0.72, big * 0.6 + middle * 0.4);
      let skin = mix(0.5, cloudy(at * 74.0 + 3.0), fine);
      m.tint = vec3f(1.0 + spots * 0.17 + (skin - 0.5) * 0.09);
      m.rough = spots * 0.24 + (skin - 0.5) * 0.16 - rubbed * 0.14;
      m.high = (small - 0.5) * 0.0024 + (middle - 0.5) * 0.002 + (skin - 0.5) * 0.0011;
    }
  }
  return m;
}

// The normal of a surface that stands out by `high` metres. Only from how it changes from pixel to pixel: one look instead
// of four (after Mikkelsen, Bump Mapping Unparametrized Surfaces on the GPU, 2010).
fn bumped(n: vec3f, across: vec3f, down: vec3f, by_x: f32, by_y: f32) -> vec3f {
  let r1 = cross(down, n);
  let r2 = cross(n, across);
  let area = dot(across, r1);
  // seen exactly from its edge there is nothing to tell
  if (abs(area) < 1e-12) { return n; }
  let v = abs(area) * n - (r1 * by_x + r2 * by_y) * sign(area);
  return v / max(length(v), 1e-20);
}
