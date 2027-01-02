// Sparks, dust and smoke: small pictures that face the camera. Behind frame.wgsl and the sun's functions. What
// shines is added to the light, smoke covers it: two pipelines with the same text. After a change:
// node kit/plain/make-shader.mjs

@group(2) @binding(0) var depth_picture: texture_depth_2d;

struct Dot {
  @builtin(position) at: vec4f,
  @location(0) place: vec3f,
  // -1 to 1 across and along
  @location(1) spot: vec2f,
  @location(2) @interpolate(flat) light: vec3f,
  // its look (0 spark, 1 smoke, 2 dust, 3 and 4 the light behind a blade), how much of it is there, which one, its size in metres;
  // of the light behind a blade how much is there at both ends
  @location(3) @interpolate(flat) look: vec4f,
  // how long it is, in its own widths
  @location(4) @interpolate(flat) long: f32,
  // of the light behind a blade how much is there comes last. Before it stands of a line how far each end has come in, of what the blade
  // went over how far it is from the hand to the tip, and over which part of that it goes out
  @location(5) stroke: vec3f,
}

@vertex fn vs(@builtin(vertex_index) i: u32, @location(0) at: vec4f, @location(1) tail: vec4f, @location(2) light: vec4f, @location(3) look: vec4f) -> Dot {
  let corner = vec2f(select(-1.0, 1.0, i == 1u || i == 2u || i == 4u), select(-1.0, 1.0, i == 2u || i == 4u || i == 5u));
  if (look.x == 4.0) {
    // what the blade went over: a flat piece between two of its places, each from the hand to the tip
    let front = corner.y > 0.0;
    let hand = select(vec3f(at.w, tail.w, light.w), light.xyz, front);
    let tip = select(tail.xyz, at.xyz, front);
    let spot = select(hand, tip, corner.x > 0.0);
    // it goes out over the inner half of the tip's line, which is EDGE_WIDE metres wide in sweep.blood
    let last = min(0.0275 / max(length(tip - hand), 0.0001), 0.5);
    let srgb = floor(vec3f(look.w / 65536.0, look.w / 256.0, look.w) % vec3f(256.0)) / 255.0;
    let color = select(pow((srgb + 0.055) / 1.055, vec3f(2.4)), srgb / 12.92, srgb <= vec3f(0.04045));
    return Dot(frame.matrix * vec4f(spot, 1.0), spot, corner, color, look, 1.0, vec3f(corner.x * 0.5 + 0.5, last, select(look.z, look.y, front)));
  }
  // never thinner than a pixel: what would be thinner is that much fainter instead, so that far lines don't break into dots
  let pixel = max(dot(at.xyz, frame.ahead.xyz), 0.01) * length(frame.up.xyz) * 2.0 * frame.size.w;
  let half_size = max(at.w * 0.5, pixel * 0.9);
  let share = clamp(at.w * 0.5 / half_size, 0.0, 1.0);
  let right = normalize(frame.right.xyz);
  let up = normalize(frame.up.xyz);
  let run = at.xyz - tail.xyz;
  let middle = (at.xyz + tail.xyz) * 0.5;
  // a stroke lies along its way in the world, turned about it to face the camera; so one that comes towards the camera
  // points where it goes in the picture, too
  let look_at = middle / max(length(middle), 0.0001);
  let side = cross(run, look_at);
  let far = length(side);
  let is_stroke = look.x == 3.0;
  let is_long = far > select(half_size * 0.05, 0.000001, is_stroke);
  let across = select(right, side / max(far, 0.000001), is_long);
  let along = select(up, cross(look_at, across), is_long);
  if (is_stroke) {
    // Each end reaches a little into its neighbour, where the one goes out as the other comes in. An end without a neighbour is cut off.
    let whole = max(length(run), 0.000001);
    let s = select(-tail.w, whole + light.w, corner.y > 0.0);
    let ends = vec2f(select(1.0, (s + tail.w) / max(2.0 * tail.w, 0.000001), tail.w > 0.0), select(1.0, (whole + light.w - s) / max(2.0 * light.w, 0.000001), light.w > 0.0));
    let spot = tail.xyz + run / whole * s + across * corner.x * half_size;
    return Dot(frame.matrix * vec4f(spot, 1.0), spot, corner, light.rgb * share, look, 1.0, vec3f(ends, mix(look.z, look.y, s / whole)));
  }
  let place = middle + across * corner.x * half_size + along * corner.y * half_size + select(vec3f(0.0), run * 0.5 * corner.y, is_long);
  return Dot(frame.matrix * vec4f(place, 1.0), place, corner, light.rgb * share, look, 1.0 + far * 0.5 / max(half_size, 0.00001), vec3f(0.0));
}

fn chance(cell: vec2i, which: u32) -> f32 {
  var h = u32(cell.x) * 0xc4d1e96bu + u32(cell.y) * 0x8f27b5d3u + which * 0xe5a90c17u;
  h = (h ^ (h >> 15u)) * 0x9d3c6f2bu;
  h ^= h >> 14u;
  return f32(h >> 8u) / 16777216.0;
}
fn puffs(p: vec2f, which: u32) -> f32 {
  let c = vec2i(floor(p));
  let f = fract(p);
  let k = f * f * (3.0 - 2.0 * f);
  return mix(mix(chance(c, which), chance(c + vec2i(1, 0), which), k.x), mix(chance(c + vec2i(0, 1), which), chance(c + vec2i(1, 1), which), k.x), k.y);
}

@fragment fn fs(p: Dot) -> @location(0) vec4f {
  let is_fan = p.look.x == 4.0;
  // from its nearest end, so that a long one is a line with round ends
  let is_stroke = p.look.x == 3.0;
  let along = select(max(abs(p.spot.y) * p.long - (p.long - 1.0), 0.0), 0.0, is_stroke);
  let off = select(length(vec2f(p.spot.x, along)), 0.0, is_fan);
  // it goes softly into what stands behind it
  let there = frame.matrix[3].z / max(textureLoad(depth_picture, vec2i(p.at.xy), 0), 0.0000001);
  let here = dot(p.place, frame.ahead.xyz);
  let free = clamp((there - here) / select(max(p.look.w * 0.5, 0.02), 0.15, is_fan), 0.0, 1.0) * clamp((here - frame.matrix[3].z) * 2.0, 0.0, 1.0);
  if (free <= 0.0 || off >= 1.0) { discard; }
  if (p.look.x == 1.0) {
    let which = u32(p.look.z * 1024.0);
    let turn = p.look.z * 6.28 + frame.more.w * (p.look.z - 0.5) * 0.5;
    let q = vec2f(p.spot.x * cos(turn) - p.spot.y * sin(turn), p.spot.x * sin(turn) + p.spot.y * cos(turn));
    let thick = puffs(q * 2.0 + 7.0, which) * 0.6 + puffs(q * 4.7 + 3.0, which) * 0.4;
    let cover = smoothstep(0.15, 0.75, thick * 1.35 * (1.0 - off * off)) * p.look.y * free;
    // a ball of air: lit from where the sun is
    let n = normalize(frame.right.xyz * p.spot.x + frame.up.xyz * p.spot.y - normalize(p.place) * 0.9);
    let day = sun.sun_light.rgb / PI * (dot(n, sun.to_sun.xyz) * 0.35 + 0.5) + ambient_from(n);
    return vec4f(in_haze(p.light * day, p.place), cover * 0.85);
  }
  if (is_fan) {
    // nothing at the hand, most just below the tip
    let v = p.stroke.x;
    let shape = smoothstep(0.0, 0.3, v) * (0.3 + 0.4 * v) * clamp((1.0 - v) / p.stroke.y, 0.0, 1.0);
    return vec4f(p.light * shape * p.stroke.z * free * (1.0 - haze_at(p.place)), 0.0);
  }
  // a hot middle and a soft hem
  let core = pow(1.0 - off, select(2.0, 1.4, p.look.x == 0.0 || is_stroke));
  if (is_stroke) {
    let left = clamp(p.stroke.z, min(p.look.y, p.look.z), max(p.look.y, p.look.z)) * clamp(p.stroke.x, 0.0, 1.0) * clamp(p.stroke.y, 0.0, 1.0);
    return vec4f(p.light * core * left * free * (1.0 - haze_at(p.place)), 0.0);
  }
  return vec4f(p.light * core * p.look.y * free * (1.0 - haze_at(p.place)), 0.0);
}
