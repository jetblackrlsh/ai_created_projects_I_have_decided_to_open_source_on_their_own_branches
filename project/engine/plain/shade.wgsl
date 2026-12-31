// The shadow pass: only where the corners are. Behind frame.wgsl, wind.wgsl and the sun's CAST_WGSL or lamp_cast.wgsl. After a change:
// node kit/plain/make-shader.mjs

@vertex fn vs(@location(0) corner: vec3f, @location(2) uv: vec2f, @location(5) x: vec4f, @location(6) y: vec4f, @location(7) z: vec4f, @location(9) surface: vec4f) -> @builtin(position) vec4f {
  let c = vec4f(corner, 1.0);
  let still = vec3f(dot(x, c), dot(y, c), dot(z, c));
  let foot = vec3f(x.w, y.w, z.w);
  return shadow_place(still + swayed(corner, foot, still.y - foot.y, uv.y, sway_of(surface.w)).xyz);
}
