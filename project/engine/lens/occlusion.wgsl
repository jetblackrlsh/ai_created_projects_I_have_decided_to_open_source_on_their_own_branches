// How much of the sky each point sees past its neighbours: horizons in the depth picture, in two
// directions a frame, turned per pixel and per frame (after Jimenez et al., GTAO).
@group(1) @binding(0) var depth: texture_depth_2d;
@group(1) @binding(1) var motion_normal: texture_2d<f32>;

fn place(uv: vec2f, z: f32) -> vec3f {
  let p = vec2f(uv.x * 2.0 - 1.0, 1.0 - uv.y * 2.0) - lens.jitter.xy;
  return (lens.ray_forward.xyz + p.x * lens.ray_right.xyz + p.y * lens.ray_up.xyz) * z;
}
fn far_at(uv: vec2f) -> f32 {
  let size = vec2f(textureDimensions(depth));
  let d = textureLoad(depth, vec2i(clamp(uv * size, vec2f(0.0), size - 1.0)), 0);
  return select(1e9, lens.screen.z / d, d > 0.0);      // 0 is the sky
}
const STEPS = 5;

@fragment fn fs(i: Screen) -> @location(0) f32 {
  let z = far_at(i.uv);
  if (z > lens.screen.w * 250.0) { return 1.0; }       // too small to see, or the sky
  let p = place(i.uv, z * 0.998);
  let normal = unpack_normal(textureLoad(motion_normal, vec2i(i.uv * vec2f(textureDimensions(motion_normal))), 0).zw);
  let view = normalize(-p);
  let up = length(lens.ray_up.xyz);
  // The reach on screen, as a share of its height; kept small enough to stay cheap.
  let reach = min(lens.screen.w / (z * up * 2.0), 0.22);
  if (reach * lens.screen.y < 1.5) { return 1.0; }
  let turn = dither(i.clip.xy);
  let start = dither(i.clip.yx + 31.0);
  var seen = 0.0;
  for (var d = 0; d < 2; d++) {
    let a = (f32(d) + turn) * 1.57079633;
    let way = vec2f(cos(a), sin(a));
    let ray = normalize(lens.ray_right.xyz) * way.x - normalize(lens.ray_up.xyz) * way.y;
    // The normal, flattened into the slice through the eye and this direction.
    let across = normalize(cross(ray, view));
    let along = cross(view, across);
    let flat_n = normal - across * dot(normal, across);
    let len = max(length(flat_n), 1e-4);
    let tilt = sign(dot(flat_n, along)) * acos(clamp(dot(flat_n, view) / len, -1.0, 1.0));
    var horizon = vec2f(-1.0);
    for (var s = 0; s < STEPS; s++) {
      let r = (f32(s) + start) / f32(STEPS);
      let off = way * vec2f(lens.screen.y / lens.screen.x, 1.0) * r * r * reach;
      for (var k = 0; k < 2; k++) {
        let uv = i.uv + select(-off, off, k == 1);
        let v = place(uv, far_at(uv)) - p;
        let dist = length(v);
        let c = dot(v / max(dist, 1e-4), view);
        horizon[k] = max(horizon[k], mix(c, -1.0, smoothstep(lens.screen.w * 0.4, lens.screen.w, dist)));
      }
    }
    let h = acos(clamp(horizon, vec2f(-1.0), vec2f(1.0)));
    let h1 = tilt + max(-h.x - tilt, -1.57079633);
    let h2 = tilt + min(h.y - tilt, 1.57079633);
    let c = cos(tilt);
    let s = sin(tilt);
    seen += len * 0.25 * ((c + 2.0 * h1 * s - cos(2.0 * h1 - tilt)) + (c + 2.0 * h2 * s - cos(2.0 * h2 - tilt)));
  }
  return saturate(seen * 0.5);
}
