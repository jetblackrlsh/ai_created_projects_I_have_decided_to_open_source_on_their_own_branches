// Light becomes colours of the screen: glow, exposure, tone curve. How bright a pixel looks goes into alpha, for
// edges.wgsl. Behind frame.wgsl and tone.wgsl. After a change: node kit/plain/make-shader.mjs

@group(1) @binding(0) var light: texture_2d<f32>;
@group(1) @binding(1) var glow: texture_2d<f32>;
@group(1) @binding(2) var smooth_: sampler;

struct Spot {
  @builtin(position) at: vec4f,
  @location(0) uv: vec2f,
}

@vertex fn vs(@builtin(vertex_index) i: u32) -> Spot {
  // one triangle over the whole picture; uv from the top left
  let p = vec2f(f32((i << 1u) & 2u), f32(i & 2u));
  return Spot(vec4f(p * 2.0 - 1.0, 0.0, 1.0), vec2f(p.x, 1.0 - p.y));
}

fn on_screen(c: vec3f) -> vec3f { return select(1.055 * pow(c, vec3f(1.0 / 2.4)) - 0.055, c * 12.92, c < vec3f(0.0031308)); }

@fragment fn fs(p: Spot) -> @location(0) vec4f {
  // part: glow composite => let around = vec3f(0.0);
  let around = textureSampleLevel(glow, smooth_, p.uv, 0.0).rgb * frame.tone.y;
  // end: glow composite
  // a little darker towards the corners, so that the eye stays in the middle
  let off = p.uv - 0.5;
  let gain = frame.tone.x * (1.0 - 0.45 * dot(off, off));
  // the light may be worked out larger than the screen. Each look goes through the tone curve before they are averaged:
  // a lamp's edge would stay jagged otherwise, because it is so much brighter than what is beside it
  let pixel = fwidth(p.uv);
  let apart = pixel * select(0.0, 0.25, pixel.x * frame.size.x > 1.1);
  var c = vec3f(0.0);
  if (pixel.x * frame.size.x <= 1.1) {
    // All four samples coincide. Restore contrast later using the edge pass's neighbours.
    let light_here = textureSampleLevel(light, smooth_, p.uv, 0.0).rgb;
    c = 4.0 * toned(clamp((light_here + around) * gain, vec3f(0.0), vec3f(60000.0)), frame.up.w);
  } else {
    for (var y = -1.0; y < 2.0; y += 2.0) {
      for (var x = -1.0; x < 2.0; x += 2.0) {
        c += toned(clamp((textureSampleLevel(light, smooth_, p.uv + apart * vec2f(x, y), 0.0).rgb + around) * gain, vec3f(0.0), vec3f(60000.0)), frame.up.w);
      }
    }
  }
  let s = on_screen(clamp(c * 0.25, vec3f(0.0), vec3f(1.0)));
  // half a step of the screen's 256, in a fixed pattern, or wide skies show bands
  let at = vec2u(p.at.xy);
  let grain = f32(((at.x * 7u + at.y * 11u + (at.x ^ at.y) * 5u) & 15u)) / 16.0 - 0.47;
  // For enlarged pictures the grain comes after sharpening instead.
  let enlarged = frame.size.y < round(1.0 / pixel.y);
  return vec4f(s + select(grain / 255.0, 0.0, enlarged), dot(s, vec3f(0.299, 0.587, 0.114)));
}
