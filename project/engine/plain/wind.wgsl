// Wind in plants, worked out for each corner: the same in the picture, in the depth before it and in the shadow, so that shadows
// sway along. Behind frame.wgsl. kit/wind.blood has the same waves for the game, change both. After a change: node kit/plain/make-shader.mjs

// How a corner moves stands in its uv.y, below this number, 23 bits: 7 bend, 6 loose, 6 cluster, 4 flutter (wind_mark in models.blood).
const WIND_MARK = -4096.0;

// The last number of a thing: its look, 0 to 31, below; 32 when unshaded, 64 when it opens; from 128 on how far the wind takes it, in
// millimetres (thing_bytes in plain.blood).
fn sway_of(look: f32) -> f32 { return f32(u32(look) >> 7u) * 0.001; }

// How strong the wind is at a place in the world, 0 to 1: gusts run through the wood along its way, and no two are alike.
fn wind_at(at: vec2f) -> f32 {
  let t = frame.more.w;
  let along = dot(at, frame.wind.xy);
  let across = dot(at, vec2f(-frame.wind.y, frame.wind.x));
  let long = sin(along * 0.105 - t * 0.62 + 0.9 * sin(across * 0.061 + t * 0.083));
  let short = sin(along * 0.29 - t * 1.31 + across * 0.117 + 1.3);
  let lull = sin(t * 0.171 + 0.6) * sin(t * 0.097 + 2.1);
  let gust = smoothstep(-0.75, 1.25, long * 0.72 + short * 0.33 + lull * 0.45);
  return frame.wind.z * mix(1.0, gust, frame.wind.w);
}

// How far a corner goes, metres, and in w how much a leaf tips over. `foot`: where the thing stands, seen from the camera. `high`: how high
// above it the corner is. `corner`: its place in the shape, so that corners at one place stay together. `sway`: metres at bend 1.
fn swayed(corner: vec3f, foot: vec3f, high: f32, mark: f32, sway: f32) -> vec4f {
  if (sway <= 0.0 || mark > WIND_MARK || frame.wind.z <= 0.0) { return vec4f(0.0); }
  let n = u32(WIND_MARK - mark);
  let bend = f32(n & 127u) / 127.0;
  let loose = f32((n >> 7u) & 63u) / 63.0;
  let cluster = f32((n >> 13u) & 63u);
  let flutter = f32((n >> 19u) & 15u) / 15.0;
  let t = frame.more.w;
  let at = foot.xz + frame.eye.xz;
  let way = vec3f(frame.wind.x, 0.0, frame.wind.y);
  let side = vec3f(-frame.wind.y, 0.0, frame.wind.x);
  // each plant has a time of its own, and each cluster on it
  let own = at.x * 0.731 + at.y * 1.193;
  let branch = own + cluster * 2.39996;
  let blow = wind_at(at);
  // What is large swings slowly: a stalk of grass 1.4 times a second, a tree of 10 m 0.6 times, one of 25 m 0.3 times. Measured on real ones:
  // cereals by Susko and others 2019 (doi 10.1186/s13007-019-0437-5), trees by Moore and Maguire 2004 (doi 10.1007/s00468-003-0295-6)
  let often = clamp(0.9 / max(sway, 0.001), 1.5, 8.6) * (1.0 + 0.15 * sin(own * 3.7));
  let swing = (0.25 + 0.75 * blow) * min(blow * 4.0, 1.0);
  var go = way * (blow * 0.62 + swing * 0.26 * sin(t * often + own)) + side * (swing * 0.15 * sin(t * often * 0.77 + own * 1.7));
  go *= bend * sway;
  // a stem keeps its length: whoever leans gets lower
  go.y -= dot(go, go) * 0.5 / (abs(high) + 0.3);
  let beat = t * often;
  go += (way * (0.30 * sin(beat * 1.63 + branch)) + side * (0.24 * sin(beat * 2.21 + branch * 1.31)) + vec3f(0.0, 0.42 * sin(beat * 1.87 + branch * 0.83 + 1.0), 0.0)) * (loose * sway * swing);
  let quick = sin(t * (7.0 + 2.0 * sin(branch)) + branch * 3.1 + dot(corner, vec3f(5.3, 3.7, 6.1))) * flutter * (0.12 + 0.88 * blow) * min(blow * 4.0, 1.0);
  go += (vec3f(0.0, 0.028, 0.0) + side * 0.016) * quick;
  // in a storm a leaf tips no further than in a strong wind, or its normal could come to nothing
  return vec4f(go, clamp(quick, -1.0, 1.0));
}
