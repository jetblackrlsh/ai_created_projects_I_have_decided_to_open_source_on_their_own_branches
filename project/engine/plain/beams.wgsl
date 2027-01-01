// Light in dusty air: how much sunlight on the way from the eye to what it sees is scattered towards it. Half the size of the light,
// one ray for each pixel, with looks into the sun's shadow maps along it. Behind frame.wgsl and the sun's functions; beams.blood
// says what comes after it. After a change: node kit/plain/make-shader.mjs

@group(2) @binding(0) var depth_picture: texture_depth_2d;

struct Ray {
  @builtin(position) at: vec4f,
  // one metre ahead
  @location(0) way: vec3f,
}

@vertex fn vs(@builtin(vertex_index) i: u32) -> Ray {
  let p = vec2f(f32((i << 1u) & 2u), f32(i & 2u)) * 2.0 - 1.0;
  return Ray(vec4f(p, 0.0, 1.0), frame.ahead.xyz + frame.right.xyz * p.x + frame.up.xyz * p.y);
}

// Dust is never spread evenly, and what it hides it hides all along the beam: so a beam has streaks. They hang on the place across
// it, in the world, and drift slowly.
fn grain(cell: vec2i) -> f32 {
  var h = u32(cell.x) * 0xc4d1e96bu + u32(cell.y) * 0x8f27b5d3u;
  h = (h ^ (h >> 15u)) * 0x9d3c6f2bu;
  return f32((h ^ (h >> 14u)) >> 8u) / 16777216.0;
}
fn even(q: vec2f) -> f32 {
  let c = vec2i(floor(q));
  let f = fract(q);
  let k = f * f * (3.0 - 2.0 * f);
  return mix(mix(grain(c), grain(c + vec2i(1, 0)), k.x), mix(grain(c + vec2i(0, 1)), grain(c + vec2i(1, 1)), k.x), k.y);
}
fn streaks(place: vec3f) -> f32 {
  let k = sun.cascades[0];
  let at = place + sun.eye.xyz;
  let q = vec2f(dot(at, normalize(k.right.xyz)), dot(at, normalize(k.up.xyz)));
  return 0.45 + 0.70 * even(q * 4.0 + frame.more.w * 0.05) + 0.40 * even(q * 11.0 - frame.more.w * 0.04);
}

// Whether the sun gets there. One look, and past the last map it does, as for surfaces.
fn sunny(place: vec3f) -> f32 {
  let count = u32(sun.maps.x);
  for (var c = 0u; c < count; c++) {
    let k = sun.cascades[c];
    let q = vec3f(dot(place, k.right.xyz) + k.right.w, dot(place, k.up.xyz) + k.up.w, dot(place, k.depth.xyz) + k.depth.w);
    if (q.z < 0.999 && max(abs(q.x), abs(q.y)) < 0.97) {
      return textureSampleCompareLevel(shadows, shadow_sampler, q.xy * vec2f(0.5, -0.5) + 0.5, u32(k.size.z), q.z);
    }
  }
  return 1.0;
}

@fragment fn fs(p: Ray) -> @location(0) vec4f {
  // the one of the four pixels here that is farthest; the edges are put right when it is laid over the picture
  let at = vec2i(p.at.xy) * 2;
  let last = vec2i(textureDimensions(depth_picture)) - 1;
  let deep = min(min(textureLoad(depth_picture, min(at, last), 0), textureLoad(depth_picture, min(at + vec2i(1, 0), last), 0)),
                 min(textureLoad(depth_picture, min(at + vec2i(0, 1), last), 0), textureLoad(depth_picture, min(at + vec2i(1, 1), last), 0)));
  let ahead = min(frame.matrix[3].z / max(deep, 0.0000001), 60000.0);
  // part: light beams => return vec4f(0.0, 0.0, 0.0, ahead);
  let long = length(p.way);
  let far = min(ahead * long, frame.beams.y);
  let looks = i32(frame.beams.z);
  // sixteen places in a square of four by four begin differently, and the step after this one takes their mean
  let cell = vec2u(p.at.xy) & vec2u(3u);
  let mixed = cell.x ^ cell.y;
  let first = (f32(((mixed & 1u) << 3u) | ((cell.y & 1u) << 2u) | ((mixed & 2u)) | ((cell.y & 2u) >> 1u)) + 0.5) / 16.0;
  let way = p.way / long;
  var sum = 0.0;
  for (var i = 0; i < looks; i++) {
    // nearer looks stand closer together, for there a beam is wide in the picture
    let t = (f32(i) + first) / f32(looks);
    let d = far * t * (0.4 + 0.6 * t);
    let lit = sunny(way * d);
    if (lit > 0.0) { sum += lit * streaks(way * d) * (0.4 + 1.2 * t) * exp(-d * frame.beams.x * 0.15); }
  }
  // dust throws most of the light on, less to the side and back (Henyey and Greenstein, 0.45)
  let c = dot(way, sun.to_sun.xyz);
  let thrown = 0.0635 / pow(1.2025 - 0.9 * c, 1.5) + 0.02;
  return vec4f(sun.sun_light.rgb * (sum / f32(looks) * far * frame.beams.x * thrown), ahead);
  // end: light beams
}
