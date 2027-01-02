// Water up to the horizon, laid over the finished picture: it reads how far away things are, so whatever stands in it gets a
// shore. Behind frame.wgsl, the sun's functions, air.wgsl and heavens.wgsl. After a change: node kit/plain/make-shader.mjs

@group(2) @binding(0) var depth_picture: texture_depth_2d;
@group(3) @binding(1) var soft_: sampler;
@group(3) @binding(2) var around: texture_2d<f32>;

struct Spot {
  @builtin(position) at: vec4f,
  @location(0) way: vec3f,
}

@vertex fn vs(@builtin(vertex_index) i: u32) -> Spot {
  let p = vec2f(f32((i << 1u) & 2u), f32(i & 2u)) * 2.0 - 1.0;
  return Spot(vec4f(p, 0.0, 1.0), frame.ahead.xyz + frame.right.xyz * p.x + frame.up.xyz * p.y);
}

// How steep the water is at a place: waves of many lengths, each from a little further round. Those that are shorter than
// `finest` metres are left out, for far away they would only flicker.
fn slope_at(p: vec2f, finest: f32) -> vec2f {
  var sum = vec2f(0.0);
  var long = 7.0;
  var steep = 0.055;
  var turn = 0.4;
  // the wind pushes the long ones along, and bends them so that no wave is straight
  let bend = (vec2f(cloudy(vec3f(p * 0.13, 1.0)), cloudy(vec3f(p * 0.13, 9.0))) - 0.5) * 0.55;
  // gusts: here the ones run higher and there the others, or all of it would look combed
  let gust = vec3f(cloudy(vec3f(p * 0.33, 21.0)), cloudy(vec3f(p * 0.52, 33.0)), cloudy(vec3f(p * 0.9, 45.0)));
  for (var i = 0; i < 9; i++) {
    let way = vec2f(cos(turn), sin(turn));
    let k = 6.2832 / long;
    // by a part of its own length: more would wind the short ones up into rings
    let phase = dot(p + bend * long, way) * k + frame.more.w * sqrt(9.8 * k) * 0.8 + f32(i) * 1.7;
    sum += way * cos(phase) * steep * select(1.0, 0.55, i > 3) * (0.25 + 1.5 * gust[i % 3]) * smoothstep(finest * 1.5, finest * 5.0, long);
    // every length has a wind of its own near the first, a few run across
    turn = 0.4 + sin(f32(i) * 2.4 + 1.0) * select(1.15, 2.4, i % 3 == 2);
    long *= 0.67;
    steep *= 0.96;
  }
  // between them the water is only uneven: without it many small waves weave a cloth
  let drift = vec2f(frame.more.w * 0.55, frame.more.w * 0.32);
  var many = 0.9;
  for (var i = 0; i < 2; i++) {
    let seen = smoothstep(finest * 1.2, finest * 4.0, 1.6 / many);
    if (seen > 0.0) {
      let q = p * many + drift * (1.0 + f32(i) * 0.6);
      let t = frame.more.w * 0.45 + f32(i) * 17.0;
      let here = cloudy(vec3f(q, t));
      sum += vec2f(cloudy(vec3f(q + vec2f(0.35, 0.0), t)) - here, cloudy(vec3f(q + vec2f(0.0, 0.35), t)) - here) * 0.34 * seen;
    }
    many *= 2.7;
  }
  return sum * frame.sea.w * 1.6;
}

// Whether something stands in the water at a pixel beside this one: 1 where it does, near the height of the water. What is
// only before or behind the water in the picture doesn't count.
fn stands(pixel: vec2f, to_water: f32) -> f32 {
  let at = clamp(pixel, vec2f(0.0), frame.size.xy - 1.0);
  let there = frame.matrix[3].z / max(textureLoad(depth_picture, vec2i(at), 0), 0.0000001);
  let uv = (at + 0.5) * frame.size.zw * 2.0 - 1.0;
  let high = (frame.ahead.y + frame.right.y * uv.x - frame.up.y * uv.y) * there - frame.sea_at.x;
  return step(abs(high), 0.16) * step(abs(there - to_water), 0.6 + to_water * 0.05);
}

// What isn't water is thrown away last: with a loop after a discard Safari can make NaN of what the shader gives, which shows as
// bright dots.
@fragment fn fs(s: Spot) -> @location(0) vec4f {
  let water = water_at(s);
  if (water.a < 0.0) { discard; }
  return water;
}

// alpha -1: no water here
fn water_at(s: Spot) -> vec4f {
  // the middle of the picture is one metre ahead, so this counts metres ahead and not along the ray
  let to_water = frame.sea_at.x / min(s.way.y, -0.00001);
  let there = frame.matrix[3].z / max(textureLoad(depth_picture, vec2i(s.at.xy), 0), 0.0000001);
  // a pixel that shows none stops here, or the chip would work out all of the water below for nothing
  if (s.way.y >= -0.00001 || to_water <= 0.0 || to_water >= there) { return vec4f(0.0, 0.0, 0.0, -1.0); }
  // part: sea shading => return vec4f(frame.sea.rgb, 0.7);
  let place = s.way * to_water;
  let far = length(place);
  let world = place.xz + sun.eye.xz;
  let view = normalize(-place);

  // one pixel covers more water the flatter one looks at it
  let pixel = far * length(frame.up.xyz) * 2.0 * frame.size.w / max(view.y, 0.03);
  let slope = slope_at(world, pixel * 0.5);
  let n = normalize(vec3f(-slope.x, 1.0, -slope.y));

  // how much water one looks through, straight down
  let deep = min((there - to_water) * length(s.way) * view.y, 1000.0);
  let clear = max(frame.sea_at.z, 0.05);
  let cover = 1.0 - exp(-deep / clear * 1.6);

  let shade = sun_shadow(place, vec3f(0.0, 1.0, 0.0), s.at.xy);
  let day = sun.sun_light.rgb / PI * max(sun.to_sun.y, 0.05) * shade + ambient_from(vec3f(0.0, 1.0, 0.0));
  // light comes through the tops of the waves
  let through = 0.8 + 0.9 * saturate(slope.x * 2.0 + slope.y);
  // the deeper, the more of the red and then of the green is swallowed
  let shallow = frame.sea.rgb * (0.75 + 2.6 * exp(-deep / clear * vec3f(3.2, 1.0, 0.8))) + vec3f(0.0, 0.05, 0.045) * exp(-deep / clear * 1.3);
  var body = shallow * day * through;

  var r = reflect(-view, n);
  r.y = abs(r.y) + 0.01;
  r = normalize(r);
  var q = r.xz / (abs(r.x) + abs(r.y) + abs(r.z));
  let blur = clamp(log2(1.0 + pixel * 3.0) * 0.5, 0.0, 2.5);
  let sky = textureSampleLevel(around, soft_, q * 0.5 + 0.5, blur).rgb;
  let facing = saturate(dot(n, view));
  let mirrored = 0.02 + 0.98 * pow(1.0 - facing, 5.0) * (1.0 - 0.45 * frame.sea.w);
  // the sun breaks into sparks: near ones sharp, far ones a broad path of light
  let both = view + sun.to_sun.xyz;
  let half_way = both / max(length(both), 1e-4);
  let risen = smoothstep(0.0, 0.06, sun.to_sun.y);
  let sharp = mix(900.0, 90.0, saturate(pixel * 1.5));
  var glitter = pow(saturate(dot(n, half_way)), sharp) * (sharp + 8.0) / 25.0 * 0.05 * shade;
  // and near by into single stars on the crests
  // they stand on a grid of a size that suits the distance, and each lives for a moment. Only where the sun lies on the
  // water: anywhere else they would look strewn
  let grid = exp2(floor(log2(max(pixel * 2.5, 0.02))));
  let cell = floor(world / grid);
  let born = chance(vec3i(vec2i(cell), 5), 7u);
  let star = chance(vec3i(vec2i(cell), i32(floor(frame.more.w * 5.0 + born * 5.0))), 8u);
  let toward = saturate(dot(n, half_way));
  let dot_ = 1.0 - smoothstep(0.08, 0.36, length(fract(world / grid) - 0.5));
  glitter += step(1.0 - 0.035 * pow(toward, 70.0) - 0.16 * pow(toward, 220.0), star) * dot_ * 1.5 * shade * saturate(slope.x + slope.y + 0.35);

  // foam where it gets thin, and it comes and goes
  // at a steep wall the depth jumps, so the way over the water counts too, as far as a pixel beside it can tell
  let beside = max(max(stands(s.at.xy + vec2f(7.0, 2.0), to_water), stands(s.at.xy - vec2f(6.0, 3.0), to_water)), max(stands(s.at.xy + vec2f(-3.0, 8.0), to_water), stands(s.at.xy + vec2f(2.0, -9.0), to_water)));
  let lap = cloudy(vec3f(world * 0.9, frame.more.w * 0.35));
  let torn = cloudy(vec3f(world * 3.7, frame.more.w * 0.3)) * 0.55 + cloudy(vec3f(world * 11.0, frame.more.w * 0.5)) * 0.3 + cloudy(vec3f(world * 29.0, frame.more.w * 0.8)) * 0.15;
  let edge = max(1.0 - smoothstep(0.0, 0.05 + 0.40 * lap * lap, deep), beside * 0.8 * lap);
  // bubbles in clumps, thick at the shore and torn into lace further out
  let foam = saturate(smoothstep(0.62, 0.86, torn + edge * 0.30) * saturate(edge * 2.5) * (1.0 - saturate(pixel * 5.0)) * 0.9 * frame.sea_at.w);

  var c = mix(body, sky, mirrored) + sun.sun_light.rgb * glitter * risen;
  c = mix(c, vec3f(0.85) * day, foam);
  return vec4f(min(in_haze(c, place), vec3f(20000.0)), max(max(cover, mirrored), foam));
  // end: sea shading
}
