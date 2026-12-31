// What a mirror sees: the whole sky and the ground in one small square, its middle straight up, its corners straight down.
// Behind frame.wgsl, the sun's functions and heavens.wgsl. After a change: node kit/plain/make-shader.mjs

struct Spot {
  @builtin(position) at: vec4f,
  @location(0) uv: vec2f,
}

// The game's picture of all round (reflections.blood): how much of it, how bright, its turn as cos and sin, which of its sizes, and half a texel at top/bottom.
struct Reflect {
  mix: f32,
  bright: f32,
  turn: vec2f,
  sharp: f32,
  edge: f32,
}
@group(2) @binding(0) var<uniform> reflect_: Reflect;
@group(2) @binding(1) var reflection: texture_2d<f32>;
@group(2) @binding(2) var reflection_look: sampler;

// Ahead in its middle, straight up along its top.
fn reflected(way: vec3f) -> vec3f {
  // the picture is turned to the left by its yaw, so the way is turned back
  let w = vec3f(way.x * reflect_.turn.x - way.z * reflect_.turn.y, way.y, way.x * reflect_.turn.y + way.z * reflect_.turn.x);
  let v = clamp(acos(clamp(w.y, -1.0, 1.0)) / PI, reflect_.edge, 1.0 - reflect_.edge);
  let uv = vec2f(atan2(w.x, -w.z) / (2.0 * PI) + 0.5, v);
  return textureSampleLevel(reflection, reflection_look, uv, reflect_.sharp).rgb * reflect_.bright;
}

@vertex fn vs(@builtin(vertex_index) i: u32) -> Spot {
  let p = vec2f(f32((i << 1u) & 2u), f32(i & 2u));
  return Spot(vec4f(p * 2.0 - 1.0, 0.0, 1.0), vec2f(p.x, 1.0 - p.y));
}

@fragment fn fs(s: Spot) -> @location(0) vec4f {
  let p = s.uv * 2.0 - 1.0;
  var way = vec3f(p.x, 1.0 - abs(p.x) - abs(p.y), p.y);
  if (way.y < 0.0) { way = vec3f((1.0 - abs(p.y)) * select(-1.0, 1.0, p.x >= 0.0), way.y, (1.0 - abs(p.x)) * select(-1.0, 1.0, p.y >= 0.0)); }
  way = normalize(way);
  var light = min(heavens(way, false), vec3f(4.0));
  // the sun as a soft window and not as a dot: this is what makes metal look like metal
  let to_sun = dot(way, sun.to_sun.xyz);
  light += sun.sun_light.rgb / PI * (3.5 * smoothstep(0.93, 0.975, to_sun) + 0.5 * smoothstep(0.55, 0.95, to_sun));
  // on the ground there is ground below, with an edge where it meets the sky
  let ground = mix(light, sun.ambient_down.rgb * 0.8, smoothstep(0.015, -0.03, way.y));
  // in space there would be nothing to mirror but black: a band of light as from a far sun's haze, and dark below it
  let band = smoothstep(0.10, 0.16, way.y) * smoothstep(0.44, 0.34, way.y);
  let space = light * mix(0.35, 1.2, smoothstep(-0.1, 0.1, way.y)) + (sun.sun_light.rgb / PI * 0.28 + frame.nebula.rgb * 0.25) * band;
  if (frame.more.x <= 0.0) { light = ground; }
  else if (frame.more.x >= 0.25) { light = space; }
  else { light = mix(ground, space, smoothstep(0.0, 0.25, frame.more.x)); }
  if (reflect_.mix > 0.0) { light = mix(light, min(reflected(way), vec3f(64.0)), reflect_.mix); }
  return vec4f(light, 1.0);
}
