struct Lens {
  ray_right: vec4f,       // the view ray through a screen point is
  ray_up: vec4f,          //   forward + x * ray_right + y * ray_up
  ray_forward: vec4f,
  jitter: vec4f,          // how far this picture is shifted, in clip space; z: number of the picture
  screen: vec4f,          // size of the picture; the camera's near distance; how far around a point hides sky from it, metres
}
@group(0) @binding(0) var<uniform> lens: Lens;
fn dither(at: vec2f) -> f32 {
  let p = at + 5.588238 * (lens.jitter.z % 64.0);
  return fract(52.9829189 * fract(dot(p, vec2f(0.06711056, 0.00583715))));
}
