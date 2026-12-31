// The air between here and there, instead of the sun package's: squared, so that near things keep all their colour and only
// the distance fades. Behind frame.wgsl and the sun's functions. After a change: node kit/plain/make-shader.mjs

// How much of the low mist lies between the eye and there: it thins out evenly upwards, so its sum has a formula. It starts at
// the lower of the two ends, where it is thickest, or a high eye would see mist where there is none.
fn mist_to(place: vec3f) -> f32 {
  if (frame.ahead.w <= 0.0) { return 0.0; }
  let thins = frame.sun_color.w;
  let rise = abs(place.y) * thins;
  let low = exp(min((frame.sun.w - min(place.y, 0.0)) * thins, 3.0));
  let sum = select((1.0 - exp(-rise)) / rise, 1.0, rise < 0.001);
  return min(frame.ahead.w * low * sum * length(place), 20.0);
}
fn haze_at(place: vec3f) -> f32 {
  let far = length(place) * frame.more.y;
  return 1.0 - exp(-far * far - mist_to(place));
}
fn in_haze(color: vec3f, place: vec3f) -> vec3f {
  // part: haze => return color;
  // nothing lies between the eye and itself
  if ((frame.more.y <= 0.0 && frame.ahead.w <= 0.0) || dot(place, place) < 1e-8) { return color; }
  return mix(color, haze_color(normalize(place)), haze_at(place));
  // end: haze
}
