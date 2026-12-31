// What every step of a picture knows. Stands before the other texts. Places are relative to the camera in metres, depth
// is reversed (0 is far away), light is linear and may be brighter than 1. After a change: node kit/plain/make-shader.mjs

struct Frame {
  matrix: mat4x4f,
  // to the picture's right and upper edge and to its middle, one metre ahead; right.w: the level, 0 low to 2 high;
  // up.w: how much of the vivid tone curve (tone.wgsl); ahead.w: how thick the low mist is at its level, sun.w: that level above the camera, sun_color.w: 1 / how high it is;
  // sky.w: share of the game's baked reflection picture (0 for the sky alone)
  right: vec4f,
  up: vec4f,
  ahead: vec4f,
  sun: vec4f,
  sun_color: vec4f,
  sky: vec4f,
  horizon: vec4f,
  // stars, 1.73 / how far one sees, share of the light from everywhere, seconds
  more: vec4f,
  // exposure, how much the glow counts, clouds, nebula
  tone: vec4f,
  // its colour, and how many lamps there are
  nebula: vec4f,
  // width and height of the light, which may be larger than the screen, and one divided by each
  size: vec4f,
  // the water's colour, and how high its waves go; its height above the camera, whether there is any, how clear it is, and shore foam (0..2)
  sea: vec4f,
  sea_at: vec4f,
  // two for each lamp: its place and reach, its light and how big it is
  lamps: array<vec4f, 32>,
  // one for each lamp: its first shadow map, or below 0 for none; how depth in it goes with distance, twice; looks into it
  lamp_shades: array<vec4f, 16>,
  // a wet floor: its height above the camera, how wet, 0 without a mirror, 1 with one, 2 while the mirror is painted; the mirror's sizes
  wet: vec4f,
  // one for each stuff: the layer of its picture and one more, 0 for none; how many pictures go on a metre; what brings the
  // picture to a mean brightness of 1 (laid.wgsl)
  laid: array<vec4f, 16>,
  // light in dusty air: how much of it a metre scatters, how far one looks, in how many looks (beams.wgsl)
  beams: vec4f,
  // point to keep in sight, relative to the eye, and radius there (zero when off)
  see: vec4f,
  // which way the wind blows (x, z), how strong, and how much of that comes in gusts; where the camera is in the world (wind.wgsl)
  wind: vec4f,
  eye: vec4f,
}
@group(0) @binding(0) var<uniform> frame: Frame;


// Use the same test for depth and light. The screen-parallel plane through
// the point keeps the hole round even when the point is off centre.
fn opens_here(place: vec3f, pixel: vec2f) -> bool {
  if (frame.see.w <= 0.0 || frame.wet.z > 1.5) { return false; }
  let front = dot(place, frame.ahead.xyz);
  let target_depth = dot(frame.see.xyz, frame.ahead.xyz);
  if (front <= 0.0 || front >= target_depth) { return false; }
  let away = length(place * (target_depth / front) - frame.see.xyz) / frame.see.w;
  // Only the narrow rim is stippled. Keep its pattern fixed on the screen.
  let grain = fract(52.9829189 * fract(dot(floor(pixel), vec2f(0.06711056, 0.00583715))));
  return grain >= smoothstep(0.84, 0.98, away);
}
