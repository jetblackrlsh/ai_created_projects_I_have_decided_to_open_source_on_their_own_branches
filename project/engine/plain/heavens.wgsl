// All that can be in the sky. Behind frame.wgsl and the sun's functions. After a change: node kit/plain/make-shader.mjs

// Chance from whole numbers: multiplied and folded a few times.
fn chance(cell: vec3i, which: u32) -> f32 {
  var h = u32(cell.x) * 0x9582c095u + u32(cell.y) * 0x85fdf8d9u + u32(cell.z) * 0xc6b5f163u + which * 0xdf2d351bu;
  h = (h ^ (h >> 14u)) * 0x8b04fa7fu;
  h = (h ^ (h >> 17u)) * 0xa3c600e7u;
  h ^= h >> 13u;
  return f32(h >> 8u) / 16777216.0;
}

fn cloudy(p: vec3f) -> f32 {
  let c = vec3i(floor(p));
  let f = fract(p);
  let k = f * f * f * (f * (f * 6.0 - 15.0) + 10.0);
  var sum = 0.0;
  for (var i = 0; i < 8; i++) {
    let o = vec3i(i & 1, (i >> 1) & 1, i >> 2);
    let w = mix(1.0 - k, k, vec3f(o));
    sum += chance(c + o, 2u) * w.x * w.y * w.z;
  }
  return sum;
}
// Big shapes with smaller ones on them, 0 to 1.
fn billows(at: vec3f, wanted: i32) -> f32 {
  // the finest layers are left out on the low level
  let layers = select(wanted, max(wanted - 2, 2), frame.right.w < 0.5);
  var p = at;
  var sum = 0.0;
  var size = 0.5;
  for (var i = 0; i < layers; i++) {
    sum += cloudy(p) * size;
    size *= 0.5;
    // turned a little each time, or the grid would show
    p = vec3f(p.x * 1.6 + p.z * 1.2, p.y * 2.03, p.z * 1.6 - p.x * 1.2) + 5.3;
  }
  return sum / (1.0 - size * 2.0);
}

fn with_clouds(sky: vec3f, way: vec3f, much: f32) -> vec3f {
  if (way.y < 0.015) { return sky; }
  // a flat layer high above
  let p = vec3f(way.x, 0.0, way.z) / (way.y + 0.08) * 0.9 + vec3f(frame.more.w * 0.008, frame.more.w * 0.003, 0.0);
  let shape = billows(p, 5);
  let edge = 0.78 - much * 0.52;
  let thick = smoothstep(edge, edge + 0.22, shape);
  if (thick <= 0.0) { return sky; }
  // what lies between here and the sun keeps the light away
  let to_sun = normalize(sun.to_sun.xz + vec2f(0.0001, 0.0)) * 0.22;
  let before = smoothstep(edge - 0.05, edge + 0.4, billows(p + vec3f(to_sun.x, 0.0, to_sun.y), 3));
  let shine = pow(max(dot(way, sun.to_sun.xyz), 0.0), 12.0);
  let light = sun.sun_light.rgb / PI * (0.85 - 0.6 * before + shine * (1.0 - thick) * 1.2) + sun.ambient_down.rgb * 0.7 + sky * 0.12;
  return mix(sky, light, thick * 0.92 * smoothstep(0.015, 0.22, way.y));
}

// The sky of a day: at the horizon the air's own colour, so that the distance melts into it, deep above, and warm where the
// sun stands low.
fn day_sky(way: vec3f) -> vec3f {
  let up = max(way.y, 0.0);
  let low = haze_color(way);
  let high = sun.sky_top.rgb;
  // it turns blue quickly above the horizon and deeper all the way up
  let blue = mix(vec3f(dot(high, vec3f(0.3, 0.5, 0.2))), high, 1.22);
  var c = mix(low, max(blue, vec3f(0.0)) * 1.18, 1.0 - exp(-up * 4.2));
  c = mix(c, max(blue, vec3f(0.0)) * 0.72, smoothstep(0.35, 1.0, up));
  let near = max(dot(way, sun.to_sun.xyz), 0.0);
  let flat_ = normalize(vec2f(way.x, way.z) + vec2f(0.00001, 0.0));
  let to_sun = normalize(sun.to_sun.xz + vec2f(0.0001, 0.0));
  let side = pow(max(dot(flat_, to_sun) * 0.5 + 0.5, 0.0), 3.0);
  let light = sun.sun_light.rgb / PI;
  // a golden band low down on the sun's side, the more the lower it stands
  c += light * vec3f(1.0, 0.62, 0.30) * side * exp(-up * 7.0) * smoothstep(0.0, 0.05, way.y) * (0.34 - 0.24 * clamp(sun.to_sun.y, 0.0, 1.0));
  c += light * (0.10 * pow(near, 6.0) + 0.22 * pow(near, 40.0) + 0.9 * pow(near, 700.0));
  return c + sun.sun_light.rgb * 8.0 * smoothstep(0.99985, 0.99995, dot(way, sun.to_sun.xyz));
}

// Ice high above all other clouds, combed into long streaks by the wind.
fn with_streaks(sky: vec3f, way: vec3f, much: f32) -> vec3f {
  if (way.y < 0.03) { return sky; }
  let p = way.xz / (way.y + 0.16) + vec2f(frame.more.w * 0.0015, 0.0);
  // along the wind and across it, and the wind turns a little from place to place
  let turn = 0.5 + (cloudy(vec3f(p * 0.5, 71.0)) - 0.5) * 0.9;
  let q = vec2f(p.x * cos(turn) + p.y * sin(turn), p.y * cos(turn) - p.x * sin(turn));
  let bent = q.y + (cloudy(vec3f(q * vec2f(0.8, 1.1), 77.0)) - 0.5) * 0.9;
  let comb = billows(vec3f(q.x * 0.55, bent * 4.6, 80.0), 5);
  let patch_ = smoothstep(0.42, 0.68, billows(vec3f(q * 0.42, 90.0), 3));
  let thin = smoothstep(0.40, 0.78, comb) * patch_ * much * 0.62 * smoothstep(0.03, 0.22, way.y);
  let near = max(dot(way, sun.to_sun.xyz), 0.0);
  let light = sun.sun_light.rgb / PI * (0.92 + 0.8 * pow(near, 10.0)) + sun.ambient_up.rgb * 0.4;
  return mix(sky, light, thin);
}

// Thin bright threads where two billows meet, 0 to 1.
fn threads(at: vec3f, layers: i32) -> f32 {
  var p = at;
  var sum = 0.0;
  var size = 0.5;
  var before = 1.0;
  for (var i = 0; i < layers; i++) {
    let ridge = 1.0 - abs(cloudy(p) * 2.0 - 1.0);
    // small threads only on the big ones
    let here = ridge * ridge * before;
    sum += here * size;
    before = clamp(here * 1.6, 0.0, 1.0);
    size *= 0.55;
    p = vec3f(p.x * 1.6 + p.z * 1.2, p.y * 2.03, p.z * 1.6 - p.x * 1.2) + 7.1;
  }
  return sum;
}

fn with_nebula(sky: vec3f, way: vec3f, much: f32) -> vec3f {
  // it lies in a part of the sky and leaves the rest dark, or nothing would stand out before it
  let where_ = smoothstep(0.40, 0.68, billows(way * 1.15 + 50.0, 2));
  // bent only a little: more of it smears everything into streaks
  let bend = vec3f(billows(way * 2.3 + 3.0, 3), billows(way * 2.3 + 11.0, 3), billows(way * 2.3 + 23.0, 3)) - 0.5;
  let at = way * 3.0 + bend * 1.0;
  let gas = billows(at, 7);
  let veil = billows(way * 5.2 - bend * 0.8 + 31.0, 6);
  let cloud = pow(smoothstep(0.44, 0.84, gas), 1.7);
  let thread = threads(at * 2.1 + 13.0, 6) * smoothstep(0.40, 0.66, gas);
  // a second colour next to the first, and dust before both
  let other = frame.nebula.bgr * vec3f(0.55, 0.8, 1.25);
  let tint = mix(frame.nebula.rgb, other, smoothstep(0.40, 0.60, veil));
  let dust = 1.0 - 0.92 * smoothstep(0.48, 0.62, veil);
  let hot = mix(tint, vec3f(1.0, 0.86, 0.76), 0.22);
  return sky * 0.6 + (tint * cloud * 0.75 + hot * thread * thread * 2.2 + hot * pow(cloud, 4.0) * 1.2) * dust * where_ * much;
}

// Stars, on the six sides of a cube so that none is cut off. `many`: rows of cells on one side; each layer is brighter and
// rarer than the one before.
fn stars_on(way: vec3f, many: f32, part: f32, bright: f32, which: i32) -> vec3f {
  let a = abs(way);
  var p = vec3f(way.xy / a.z, select(0.0, 1.0, way.z > 0.0));
  if (a.x >= a.y && a.x >= a.z) { p = vec3f(way.yz / a.x, select(2.0, 3.0, way.x > 0.0)); } else if (a.y >= a.z) { p = vec3f(way.xz / a.y, select(4.0, 5.0, way.y > 0.0)); }
  let grid = p.xy * many * 0.5;
  let cell = vec3i(vec2i(floor(grid)), i32(p.z) + which * 8);
  if (chance(cell, 0u) >= part) { return vec3f(0.0); }
  let off = length(fract(grid) - 0.5 - (vec2f(chance(cell, 3u), chance(cell, 4u)) - 0.5) * 0.6);
  // as wide as a little more than one pixel of 1080 lines, whatever the light's size is, or the whole sky would blink when
  // the pace changes it. Never less than one pixel, or stars would glitter; a wider one is fainter instead. By its area it
  // would be the power of 2, but the tone curve cuts off the bright ones: with 1.2 the sky looks alike at every step
  let size = length(frame.up.xyz) * many * max(frame.size.w, 1.0 / 1080.0);
  let share = pow(min(frame.size.y / 1080.0, 1.0), 1.2);
  let warm = chance(cell, 6u);
  let tint = mix(vec3f(0.65, 0.8, 1.35), vec3f(1.35, 0.95, 0.6), warm * warm * warm);
  let shine = pow(chance(cell, 1u), 3.0);
  let core = smoothstep(size * (1.0 + shine * 0.8), size * 0.25, off);
  return tint * core * bright * (0.25 + shine) * share;
}

// What one sees that way when nothing is before it. Stars are finer than a mirror shows.
fn heavens(way: vec3f, with_stars: bool) -> vec3f {
  var light: vec3f;
  let night = smoothstep(0.0, 0.25, frame.more.x);
  if (frame.more.x <= 0.0) { light = day_sky(way); }
  else if (frame.more.x >= 0.25) { light = sky_light(way); }
  else { light = mix(day_sky(way), sky_light(way), night); }
  if (frame.tone.w > 0.0) { light = with_nebula(light, way, frame.tone.w); }
  if (frame.more.x > 0.0 && with_stars) {
    let part = frame.more.x;
    light += stars_on(way, 420.0, part * 0.10, 0.35, 0) + stars_on(way, 170.0, part * 0.07, 1.3, 1) + stars_on(way, 48.0, part * 0.035, 7.0, 2);
  }
  if (frame.tone.z > 0.0 && frame.more.x < 0.25) {
    light = with_streaks(light, way, smoothstep(0.0, 0.22, frame.tone.z) * (1.0 - night));
  }
  if (frame.tone.z > 0.0) { light = with_clouds(light, way, frame.tone.z); }
  return light;
}
