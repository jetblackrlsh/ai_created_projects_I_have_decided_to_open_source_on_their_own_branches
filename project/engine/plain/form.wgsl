// Before the light: only depth and normals, for package lens. Behind frame.wgsl, wind.wgsl and lens' NORMAL_WGSL. After a change:
// node kit/plain/make-shader.mjs

struct Point {
  // opening varying
  // mask varying
  // 0 for ordinary winding, 1 for a mirrored limb, 2 to keep the figure's own normal on either side
  @location(12) @interpolate(flat) face: u32,
  // the same to the bit as in thing.wgsl, which draws only where its depth is the one from here
  @invariant @builtin(position) at: vec4f,
  @location(0) normal: vec3f,
}

@vertex fn vs(
  // mask input
  @location(0) corner: vec3f, @location(1) normal: vec3f, @location(2) uv: vec2f,
  @location(5) x: vec4f, @location(6) y: vec4f, @location(7) z: vec4f, @location(9) surface: vec4f) -> Point {
  let c = vec4f(corner, 1.0);
  let still = vec3f(dot(x, c), dot(y, c), dot(z, c));
  let foot = vec3f(x.w, y.w, z.w);
  let wind = swayed(corner, foot, still.y - foot.y, uv.y, sway_of(surface.w));
  let place = still + wind.xyz;
  let a = vec3f(x.x, y.x, z.x);
  let b = vec3f(x.y, y.y, z.y);
  let d = vec3f(x.z, y.z, z.z);
  var out: Point;
  // thing_bytes takes absolute sizes. pieces already reversed any mirrored node.
  out.face = 0u;
  out.at = frame.matrix * vec4f(place, 1.0);
  // it is shorter the larger the thing is, and so has to be what a fluttering leaf adds, or the light on a large plant would flicker
  let n = a * (normal.x / dot(a, a)) + b * (normal.y / dot(b, b)) + d * (normal.z / dot(d, d));
  out.normal = n + vec3f(0.45, 0.0, 0.3) * (wind.w * length(n));
  // opening corner
  // mask corner
  return out;
}

@fragment fn fs(incoming: Point, @builtin(front_facing) front_face: bool) -> @location(0) vec4f {
  var p = incoming;
  if (p.face < 2u && front_face == (p.face == 1u)) { p.normal = -p.normal; }
  // opening test
  // mask test
  return vec4f(0.0, 0.0, pack_normal(normalize(p.normal)));
}
