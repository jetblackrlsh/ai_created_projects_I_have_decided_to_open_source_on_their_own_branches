// Lays the light in the air over the picture: added to it, from half the size, by those of the four neighbours that are as far away as
// the pixel is. Behind frame.wgsl. After a change: node kit/plain/make-shader.mjs

@group(1) @binding(0) var picture: texture_2d<f32>;
@group(1) @binding(1) var smooth_: sampler;
@group(2) @binding(0) var depth_picture: texture_depth_2d;

@vertex fn vs(@builtin(vertex_index) i: u32) -> @builtin(position) vec4f {
  return vec4f(vec2f(f32((i << 1u) & 2u), f32(i & 2u)) * 2.0 - 1.0, 0.0, 1.0);
}

@fragment fn fs(@builtin(position) at: vec4f) -> @location(0) vec4f {
  let far = min(frame.matrix[3].z / max(textureLoad(depth_picture, vec2i(at.xy), 0), 0.0000001), 60000.0);
  let spot = at.xy * 0.5 - 0.5;
  let first = vec2i(floor(spot));
  let part = fract(spot);
  let last = vec2i(textureDimensions(picture)) - 1;
  var sum = vec4f(0.0);
  for (var i = 0; i < 4; i++) {
    let o = vec2i(i & 1, i >> 1);
    let c = textureLoad(picture, clamp(first + o, vec2i(0), last), 0);
    let near = mix(1.0 - part, part, vec2f(o));
    sum += vec4f(c.rgb, 1.0) * near.x * near.y * (0.001 + saturate(1.0 - abs(c.a - far) / (0.05 + far * 0.08)));
  }
  return vec4f(sum.rgb / max(sum.w, 0.000001), 0.0);
}
