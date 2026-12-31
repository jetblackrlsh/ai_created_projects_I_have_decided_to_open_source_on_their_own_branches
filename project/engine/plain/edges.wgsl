// Smooth edges, worked out from the finished picture: where neighbours differ in brightness, find how far the step in the
// edge runs both ways, and take the colour from a little across it. The idea is known as FXAA; the code is our own.
// After a change: node kit/plain/make-shader.mjs

@group(1) @binding(0) var picture: texture_2d<f32>;
@group(1) @binding(1) var smooth_: sampler;

struct Spot {
  @builtin(position) at: vec4f,
  @location(0) uv: vec2f,
}

@vertex fn vs(@builtin(vertex_index) i: u32) -> Spot {
  // one triangle over the whole picture; uv from the top left
  let p = vec2f(f32((i << 1u) & 2u), f32(i & 2u));
  return Spot(vec4f(p * 2.0 - 1.0, 0.0, 1.0), vec2f(p.x, 1.0 - p.y));
}

// How many steps along an edge, each way. The low level puts another number here.
const LOOKS = 12;

fn bright(uv: vec2f) -> f32 { return textureSampleLevel(picture, smooth_, uv, 0.0).a; }

@fragment fn fs(p: Spot) -> @location(0) vec4f {
  let one = 1.0 / vec2f(textureDimensions(picture));
  let here = textureSampleLevel(picture, smooth_, p.uv, 0.0);
  // part: smooth edges => return vec4f(here.rgb, 1.0);
  let c = here.a;
  let n = bright(p.uv + vec2f(0.0, -one.y)); let s = bright(p.uv + vec2f(0.0, one.y));
  let w = bright(p.uv + vec2f(-one.x, 0.0)); let e = bright(p.uv + vec2f(one.x, 0.0));
  let most = max(c, max(max(n, s), max(w, e)));
  let range = most - min(c, min(min(n, s), min(w, e)));
  // Restore contrast in proportion to the stretch, including when the pace changes.
  let strength = clamp(2.0 * (1.0 - frame.size.y / f32(textureDimensions(picture).y)), 0.0, 0.6);
  let edge = (c - (n + s + w + e) * 0.25) / max(c, 0.02);
  let gain = clamp(1.0 + strength * edge, 0.75, 1.30);
  let at = vec2u(p.at.xy);
  let noise = f32((at.x * 7u + at.y * 11u + (at.x ^ at.y) * 5u) & 15u) / 16.0 - 0.47;
  let grain = select(0.0, noise / 255.0, frame.size.y < f32(textureDimensions(picture).y));
  if (range < max(0.03, most * 0.09)) { return vec4f(here.rgb * gain + grain, 1.0); }
  let nw = bright(p.uv - one); let se = bright(p.uv + one);
  let ne = bright(p.uv + vec2f(one.x, -one.y)); let sw = bright(p.uv + vec2f(-one.x, one.y));

  // does the edge lie or stand?
  let lies = abs(n + s - 2.0 * c) * 2.0 + abs(ne + se - 2.0 * e) + abs(nw + sw - 2.0 * w)
          >= abs(w + e - 2.0 * c) * 2.0 + abs(nw + ne - 2.0 * n) + abs(sw + se - 2.0 * s);
  let a = select(w, n, lies); let b = select(e, s, lies);
  let side = select(1.0, -1.0, abs(a - c) >= abs(b - c));
  let across = select(vec2f(one.x, 0.0), vec2f(0.0, one.y), lies) * side;
  let along = select(vec2f(0.0, one.y), vec2f(one.x, 0.0), lies);
  let middle = (c + select(b, a, side < 0.0)) * 0.5;
  let enough = max(abs(a - c), abs(b - c)) * 0.25;

  // along the line between the two rows of pixels, until one of them changes
  let line = p.uv + across * 0.5;
  var ends = vec2f(0.0);
  var found = vec2f(0.0);
  for (var way = 0; way < 2; way++) {
    let go = along * select(1.0, -1.0, way == 0);
    var far = 0.0;
    var differs = 0.0;
    for (var i = 0; i < LOOKS; i++) {
      far += select(select(4.0, 1.5, i < 8), 1.0, i < 4);
      differs = bright(line + go * far) - middle;
      if (abs(differs) >= enough) { break; }
    }
    ends[way] = far;
    found[way] = differs;
  }
  let near = select(found.y, found.x, ends.x <= ends.y);
  // only on the side of the step that sticks out
  let steps_out = (c < middle) != (near < 0.0);
  let shift = select(0.0, 0.5 - min(ends.x, ends.y) / (ends.x + ends.y), steps_out);
  // single dots and thin lines: towards what is around them
  let around = (2.0 * (n + s + w + e) + nw + ne + sw + se) / 12.0;
  let lonely = smoothstep(0.0, 1.0, clamp(abs(around - c) / range, 0.0, 1.0));
  let smooth_color = textureSampleLevel(picture, smooth_, p.uv + across * max(shift, lonely * lonely * 0.7), 0.0).rgb;
  return vec4f(smooth_color * gain + grain, 1.0);
  // end: smooth edges
}
