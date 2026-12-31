// Depth-tested in-world text surfaces (kit.Sign). Behind frame.wgsl, the sun's functions and air.wgsl.
// Each instance is one quad: either a solid background panel (kind < 0.5) or one glyph sampled from the R8 SDF atlas.
// After a change: node kit/plain/make-shader.mjs

@group(2) @binding(0) var sign_atlas: texture_2d<f32>;
@group(2) @binding(1) var sign_look: sampler;

struct Glyph {
  @builtin(position) at: vec4f,
  @location(0) place: vec3f,
  @location(1) uv: vec2f,
  @location(2) @interpolate(flat) light: vec3f,
  // x: 0 background panel, 1 SDF glyph; y: alpha
  @location(3) @interpolate(flat) how: vec2f,
}

@vertex fn vs(
  @builtin(vertex_index) i: u32,
  // origin.xyz: top-left corner relative to camera; origin.w: 0 panel, 1 glyph
  @location(0) origin: vec4f,
  // right.xyz: left-to-right span in metres; right.w: atlas u0
  @location(1) right: vec4f,
  // down.xyz: top-to-bottom span in metres; down.w: atlas v0
  @location(2) down: vec4f,
  // uv_size.xy: atlas cell span (du, dv); uv_size.w: alpha
  @location(3) uv_size: vec4f,
  // light.rgb: linear HDR light
  @location(4) light: vec4f,
) -> Glyph {
  // CCW facing right x (-down): (0,1), (1,1), (1,0) and (0,1), (1,0), (0,0)
  let qx = select(0.0, 1.0, i == 1u || i == 2u || i == 4u);
  let qy = select(0.0, 1.0, i == 0u || i == 1u || i == 3u);
  let place = origin.xyz + right.xyz * qx + down.xyz * qy;
  let uv = vec2f(right.w + uv_size.x * qx, down.w + uv_size.y * qy);
  return Glyph(frame.matrix * vec4f(place, 1.0), place, uv, light.rgb, vec2f(origin.w, uv_size.w));
}

@fragment fn fs(p: Glyph) -> @location(0) vec4f {
  // uniform control flow before textureSample and fwidth
  let d = textureSample(sign_atlas, sign_look, p.uv).r;
  let w = clamp(fwidth(d) * 0.75, 0.015, 0.35);
  let edge = smoothstep(0.5 - w, 0.5 + w, d);
  let cover = select(1.0, edge, p.how.x >= 0.5) * p.how.y;
  if (cover <= 0.001) { discard; }
  return vec4f(min(in_haze(p.light, p.place), vec3f(20000.0)), cover);
}
