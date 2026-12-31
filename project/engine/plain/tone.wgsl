// The tone curve, a text of its own. After a change: node kit/plain/make-shader.mjs

// Up to a soft knee colours stay as they are. Above it the strongest part bends towards 1 and the others go with it, so
// that nothing changes its hue. What is far brighter than white turns white itself, as in a photograph, but late: what only
// glows stays red or gold.
fn tone(c: vec3f) -> vec3f {
  let knee = 0.76;
  let top = max(c.r, max(c.g, c.b));
  if (top <= knee) { return c; }
  let bent = 1.0 - (1.0 - knee) * exp((knee - top) / (1.0 - knee));
  let over = top - bent;
  return mix(c * (bent / top), vec3f(bent), 1.0 - exp(-0.16 * over * over / (over + 4.0)));
}

// The vivid one: colours keep their hue and lose the grey veil that every surface mirrors, 0.04 of white, so the dark is really
// dark. It follows PBR Neutral by the Khronos Group (Apache-2.0, see THIRD-PARTY-NOTICES.md); its bright end is the one above.
fn tone_vivid(c: vec3f) -> vec3f {
  let least = min(c.r, min(c.g, c.b));
  // the one number for how dark the dark gets: a smaller 0.04 (and 0.08, twice that, and 6.25 = 0.25 / 0.04) keeps more in it
  let toe = select(0.04, least - 6.25 * least * least, least < 0.08);
  let low = c - toe;
  let top = max(low.r, max(low.g, low.b));
  let knee = 0.8 - 0.04;
  if (top < knee) { return low; }
  let d = 1.0 - knee;
  let bent = 1.0 - d * d / (top + d - knee);
  // later than the original's, or a glowing red would be pink
  let over = top - bent;
  let white = 1.0 - exp(-0.16 * over * over / (over + 4.0));
  return mix(low * (bent / top), vec3f(bent), white);
}

// `vivid`: 0 the first curve, 1 the vivid one.
fn toned(c: vec3f, vivid: f32) -> vec3f {
  if (vivid <= 0.0) { return tone(c); }
  return mix(tone(c), tone_vivid(c), vivid);
}
