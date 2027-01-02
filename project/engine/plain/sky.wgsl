// The sky behind everything: the sun's own, with clouds or with stars and nebula. Behind frame.wgsl, the sun's functions and heavens.wgsl. After a change: node kit/plain/make-shader.mjs

struct Sky {
  @builtin(position) at: vec4f,
  @location(0) way: vec3f,
}

@vertex fn vs(@builtin(vertex_index) i: u32) -> Sky {
  // one triangle over the whole picture
  let p = vec2f(f32((i << 1u) & 2u), f32(i & 2u)) * 2.0 - 1.0;
  var out: Sky;
  out.at = vec4f(p, 0.0, 1.0);
  out.way = frame.ahead.xyz + frame.right.xyz * p.x + frame.up.xyz * p.y;
  return out;
}

@fragment fn fs(p: Sky) -> @location(0) vec4f { return vec4f(heavens(normalize(p.way), true), 1.0); }
