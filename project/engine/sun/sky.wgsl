// The sky behind everything, with the sun in it.
fn sky_light(dir: vec3f) -> vec3f {
  let c = dot(dir, sun.to_sun.xyz);
  let glow = 0.02 * pow(saturate(c), 32.0) + 0.06 * pow(saturate(c), 256.0) + 8.0 * smoothstep(0.99985, 0.99995, c);
  return sky_color(dir) + sun.sun_light.rgb * glow;
}
