// A cutout's shadow, behind frame.wgsl, wind.wgsl and the sun's or a lamp's shadow_place.
@group(2) @binding(0) var color_picture: texture_2d<f32>;
@group(2) @binding(4) var pictures: sampler;

struct CutPoint {
  @builtin(position) at: vec4f,
  @location(0) mask: vec4f,
}

@vertex fn vs(@location(0) corner: vec3f, @location(2) uv: vec2f, @location(15) cut: vec2f,
              @location(5) x: vec4f, @location(6) y: vec4f, @location(7) z: vec4f, @location(9) surface: vec4f) -> CutPoint {
  let c = vec4f(corner, 1.0);
  let still = vec3f(dot(x, c), dot(y, c), dot(z, c));
  let foot = vec3f(x.w, y.w, z.w);
  return CutPoint(shadow_place(still + swayed(corner, foot, still.y - foot.y, uv.y, sway_of(surface.w)).xyz), vec4f(uv, cut));
}

@fragment fn fs(p: CutPoint) {
  if (textureSample(color_picture, pictures, p.mask.xy).a * p.mask.z < p.mask.w) { discard; }
}
