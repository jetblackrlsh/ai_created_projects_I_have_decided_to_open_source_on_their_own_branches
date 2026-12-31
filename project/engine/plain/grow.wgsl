// Glow: twice the size again, softly, added to the next bigger one. After a change: node kit/plain/make-shader.mjs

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

@fragment fn fs(p: Spot) -> @location(0) vec4f {
  let one = 1.0 / vec2f(textureDimensions(picture));
  var sum = vec3f(0.0);
  for (var y = -1; y < 2; y++) {
    for (var x = -1; x < 2; x++) {
      sum += textureSampleLevel(picture, smooth_, p.uv + one * vec2f(f32(x), f32(y)), 0.0).rgb * f32((2 - abs(x)) * (2 - abs(y)));
    }
  }
  return vec4f(sum / 16.0, 1.0);
}
