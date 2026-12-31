// Glow, the first step: what is brighter than white, in half the size. After a change: node kit/plain/make-shader.mjs

@group(0) @binding(0) var picture: texture_2d<f32>;
@group(0) @binding(1) var smooth_: sampler;

struct Spot {
  @builtin(position) at: vec4f,
  @location(0) uv: vec2f,
}

@vertex fn vs(@builtin(vertex_index) i: u32) -> Spot {
  // one triangle over the whole picture; uv from the top left
  let p = vec2f(f32((i << 1u) & 2u), f32(i & 2u));
  return Spot(vec4f(p * 2.0 - 1.0, 0.0, 1.0), vec2f(p.x, 1.0 - p.y));
}

// One very bright dot would flicker as it moves from pixel to pixel; weighed like this it doesn't.
fn part(uv: vec2f) -> vec4f {
  let c = clamp(textureSampleLevel(picture, smooth_, uv, 0.0).rgb, vec3f(0.0), vec3f(60.0));
  let top = max(c.r, max(c.g, c.b));
  let over = c * (max(top - 1.0, 0.0) / max(top, 0.0001));
  return vec4f(over, 1.0) / (1.0 + top);
}

@fragment fn fs(p: Spot) -> @location(0) vec4f {
  let one = 1.0 / vec2f(textureDimensions(picture));
  let sum = part(p.uv + one * vec2f(-1.0, -1.0)) + part(p.uv + one * vec2f(1.0, -1.0)) + part(p.uv + one * vec2f(-1.0, 1.0)) + part(p.uv + one);
  return vec4f(sum.rgb / sum.a, 1.0);
}
