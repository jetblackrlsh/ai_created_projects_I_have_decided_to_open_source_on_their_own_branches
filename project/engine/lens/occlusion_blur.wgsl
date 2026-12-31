// Averages the occlusion's 4 by 4 pattern without crossing edges.
@group(1) @binding(0) var depth: texture_depth_2d;
@group(1) @binding(1) var occlusion: texture_2d<f32>;
fn away(d: f32) -> f32 { return select(1e9, lens.screen.z / d, d > 0.0); }
@fragment fn fs(i: Screen) -> @location(0) f32 {
  let size = vec2i(textureDimensions(occlusion));
  let full = vec2f(textureDimensions(depth));
  let at = vec2i(i.clip.xy);
  let z = away(textureLoad(depth, vec2i(i.uv * full), 0));
  var sum = 0.0;
  var total = 0.0;
  for (var y = -2; y <= 1; y++) { for (var x = -2; x <= 1; x++) {
    let q = clamp(at + vec2i(x, y), vec2i(0), size - 1);
    let zq = away(textureLoad(depth, vec2i((vec2f(q) + 0.5) / vec2f(size) * full), 0));
    let w = max(1.0 - abs(zq - z) / (0.04 * z + lens.screen.w / 32.0), 0.0) + 1e-4;
    sum += w * textureLoad(occlusion, q, 0).r;
    total += w;
  } }
  return sum / total;
}
