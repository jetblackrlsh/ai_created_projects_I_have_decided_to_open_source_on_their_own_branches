// The mean of sixteen neighbours, which began their looks at sixteen places, but only of those that are as far away. After a
// change: node kit/plain/make-shader.mjs

@group(0) @binding(0) var picture: texture_2d<f32>;
@group(0) @binding(1) var smooth_: sampler;

@vertex fn vs(@builtin(vertex_index) i: u32) -> @builtin(position) vec4f {
  return vec4f(vec2f(f32((i << 1u) & 2u), f32(i & 2u)) * 2.0 - 1.0, 0.0, 1.0);
}

@fragment fn fs(@builtin(position) at: vec4f) -> @location(0) vec4f {
  let here = vec2i(at.xy);
  let last = vec2i(textureDimensions(picture)) - 1;
  let far = textureLoad(picture, here, 0).a;
  var sum = vec4f(0.0);
  for (var y = -2; y < 2; y++) {
    for (var x = -2; x < 2; x++) {
      let c = textureLoad(picture, clamp(here + vec2i(x, y), vec2i(0), last), 0);
      sum += vec4f(c.rgb, 1.0) * (0.0001 + saturate(1.0 - abs(c.a - far) / (0.05 + far * 0.08)));
    }
  }
  return vec4f(sum.rgb / sum.w, far);
}
