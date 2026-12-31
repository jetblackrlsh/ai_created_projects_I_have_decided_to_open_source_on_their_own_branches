@group(1) @binding(1) var shadows: texture_depth_2d_array;
@group(1) @binding(2) var shadow_sampler: sampler_comparison;

// Fine noise that differs per pixel and per picture, for spreading samples (Jimenez).
fn dither(at: vec2f) -> f32 {
  let p = at + 5.588238 * (sun.maps.z % 64.0);
  return fract(52.9829189 * fract(dot(p, vec2f(0.06711056, 0.00583715))));
}
