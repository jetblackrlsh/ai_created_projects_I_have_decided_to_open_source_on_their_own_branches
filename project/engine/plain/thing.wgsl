// The things. Behind frame.wgsl, wind.wgsl, the sun's functions (packages/sun), stuff.wgsl and laid.wgsl. After a change: node kit/plain/make-shader.mjs

// Only for solids whose normal map is already on the card.
const PAINTED = false;

@group(2) @binding(0) var color_picture: texture_2d<f32>;
@group(2) @binding(1) var normal_picture: texture_2d<f32>;
// how closed in (red), how rough (green), how much metal (blue)
@group(2) @binding(2) var surface_picture: texture_2d<f32>;
@group(2) @binding(3) var glow_picture: texture_2d<f32>;
@group(2) @binding(4) var pictures: sampler;
// how much of the sky each point sees (package lens)
@group(3) @binding(0) var sky_seen: texture_2d<f32>;
@group(3) @binding(1) var soft_: sampler;
// what a mirror sees, blurred more in each smaller size (around.wgsl)
@group(3) @binding(2) var around: texture_2d<f32>;
// six for each lamp that throws shadows (lamps.blood)
@group(3) @binding(6) var lamp_maps: texture_depth_2d_array;
@group(3) @binding(7) var lamp_look: sampler_comparison;
// what a wet floor mirrors, right and left changed, blurred more in each smaller size (mirror.blood)
@group(3) @binding(8) var in_floor: texture_2d<f32>;
// What this pixel sees in the floor instead of the sky, and how much of it.
var<private> mirrored: vec4f = vec4f(0.0);

// A file says at most 1 for a light; this is what it means.
const MADE_TO_SHINE = 4.0;
// Kinds of thing: a model or an own shape, a box, a cylinder.
const BOX = 1u;
const CYLINDER = 2u;
const SKIN = 3u;

struct Point {
  // mask varying
  // 0 for ordinary winding, 1 for a mirrored limb, 2 to keep the figure's own normal on either side
  @location(12) @interpolate(flat) face: u32,
  // the same to the bit as in form.wgsl
  @invariant @builtin(position) at: vec4f,
  @location(0) place: vec3f,
  @location(1) normal: vec3f,
  @location(2) color: vec3f,
  @location(3) glow: vec3f,
  @location(4) uv: vec2f,
  // how rough, how much metal
  @location(5) surface: vec2f,
  // metres from its middle, along its own sides; half its size; which kind it is, and what it is made of
  @location(6) within: vec3f,
  @location(7) @interpolate(flat) half_size: vec3f,
  // and the number that a game gave it to look unlike others; flags 1: unshaded, 2: opens
  @location(8) @interpolate(flat) kind: vec4u,
  // its own sides, one metre long
  @location(9) @interpolate(flat) side_x: vec3f,
  @location(10) @interpolate(flat) side_y: vec3f,
  @location(11) @interpolate(flat) side_z: vec3f,
}

@vertex fn vs(
  // mask input
  // a corner: place, normal, place in its pictures; its own colour and roughness; its own light and metal. A roughness
  // below 0 says that the shape has no surface of its own and takes the thing's.
  @location(0) corner: vec3f, @location(1) normal: vec3f, @location(2) uv: vec2f, @location(3) paint: vec4f, @location(4) shine: vec4f,
  // the thing: three rows that place it, its colour and glow, its roughness, metal and kind
  @location(5) x: vec4f, @location(6) y: vec4f, @location(7) z: vec4f, @location(8) color: vec4f, @location(9) surface: vec4f,
) -> Point {
  let c = vec4f(corner, 1.0);
  let still = vec3f(dot(x, c), dot(y, c), dot(z, c));
  let foot = vec3f(x.w, y.w, z.w);
  let wind = swayed(corner, foot, still.y - foot.y, uv.y, sway_of(surface.w));
  let place = still + wind.xyz;
  // the thing's own sides; a normal is stretched the other way round than a place
  let a = vec3f(x.x, y.x, z.x);
  let b = vec3f(x.y, y.y, z.y);
  let d = vec3f(x.z, y.z, z.z);
  let long = vec3f(length(a), length(b), length(d));
  let plain = paint.a < 0.0;
  var out: Point;
  // thing_bytes takes absolute sizes. pieces already reversed any mirrored node.
  out.face = 0u;
  out.at = frame.matrix * vec4f(place, 1.0);
  out.place = place;
  // it is shorter the larger the thing is, and so has to be what a fluttering leaf adds, or the light on a large plant would flicker
  let n = a * (normal.x / dot(a, a)) + b * (normal.y / dot(b, b)) + d * (normal.z / dot(d, d));
  out.normal = n + vec3f(0.45, 0.0, 0.3) * (wind.w * length(n));
  out.color = paint.rgb * color.rgb;
  // a shape shines in its colour, a model where it was made to
  out.glow = select(shine.rgb * color.rgb * MADE_TO_SHINE * max(1.0 + color.a, 0.0), out.color * max(color.a, 0.0), plain);
  // a mark for the wind is no place in a picture
  out.uv = select(uv, vec2f(uv.x, -1.0), uv.y <= WIND_MARK);
  out.surface = select(vec2f(paint.a, shine.a), surface.xy, plain);
  out.within = corner * long;
  out.half_size = long * 0.5;
  // a corner without pictures may say what it is made of where its place in them would stand
  // surface.w: what it is made of, 0 to 31, 32 when unshaded, 64 when it opens, and its sway from 128 on (thing_bytes in plain.blood)
  out.kind = vec4u(u32(surface.z) & 3u, max(u32(surface.w) & 31u, select(0u, u32(max(-uv.x - 1.0, 0.0)), uv.y < -0.5)), u32(surface.z) >> 2u, (u32(surface.w) >> 5u) & 3u);
  out.side_x = a / long.x;
  out.side_y = b / long.y;
  out.side_z = d / long.z;
  // mask corner
  return out;
}

// Nothing real has an edge like a knife. Near the edges of a box and of a cylinder's lids the normal turns towards the
// next side, so that the edge catches the light. It costs no triangles.
fn worn(p: Point, n: vec3f) -> vec3f {
  let h = p.half_size;
  var own: vec3f;
  if (p.kind.x == BOX) {
    let r = min(0.035, 0.25 * min(h.x, min(h.y, h.z)));
    own = sign(p.within) * clamp((abs(p.within) - h + r) / r, vec3f(0.0), vec3f(1.0));
  } else {
    let r = min(0.03, 0.25 * min(h.x, h.y));
    let out = length(p.within.xz);
    let round = p.within.xz / max(out, 0.0001) * clamp((out - h.x + r) / r, 0.0, 1.0);
    own = vec3f(round.x, sign(p.within.y) * clamp((abs(p.within.y) - h.y + r) / r, 0.0, 1.0), round.y);
  }
  let turned = p.side_x * own.x + p.side_y * own.y + p.side_z * own.z;
  let size = length(turned);
  if (size < 0.5) { return n; }
  // from far away an edge is thinner than a pixel and would only flicker
  return normalize(mix(n, turned / size, clamp(1.6 - length(p.place) * 0.02, 0.0, 1.0)));
}

// Light from everywhere. Package sun gives it for the plain sky; here it takes the sky's own colour more, so that shade is
// cool beside warm sunlight, and what is smooth mirrors all that is really there (around.wgsl).
fn from_everywhere(s: Surface, view: vec3f) -> vec3f {
  // part: light from around => return s.albedo * 0.1;
  let bright = dot(frame.sky.rgb, vec3f(0.3, 0.5, 0.2));
  let cool = min(mix(vec3f(1.0), frame.sky.rgb / max(bright, 0.004), 0.62), vec3f(1.9));
  let r = reflect(-view, s.normal);
  var q = r.xz / (abs(r.x) + abs(r.y) + abs(r.z));
  if (r.y < 0.0) { q = (1.0 - abs(q.yx)) * select(vec2f(-1.0), vec2f(1.0), q >= vec2f(0.0)); }
  let there = textureSampleLevel(around, soft_, q * 0.5 + 0.5, s.roughness * (f32(textureNumLevels(around)) - 1.5)).rgb * (1.0 - mirrored.a) + mirrored.rgb * mirrored.a;
  let f0 = mix(vec3f(0.04), s.albedo, s.metallic);
  let f = f0 + (max(vec3f(1.0 - s.roughness), f0) - f0) * pow(1.0 - saturate(dot(s.normal, view)), 5.0);
  // The actual reflection already contains the sky or the game's reflection map.
  // Mixing a second sky in and taking it away after tinting leaves blue on metal.
  let rough = s.roughness;
  let diffuse = ambient_from(s.normal);
  let mirror = mix(there, diffuse, rough * rough);
  // Same bounce in hollows as ambient_light in package sun.
  let ao = vec3f(s.occlusion);
  let bounce = max(ao, ((ao * (2.0404 * s.albedo - 0.3324) + (-4.7951 * s.albedo + 0.6417)) * ao + (2.7552 * s.albedo + 0.6903)) * ao);
  let paint = (1.0 - f) * (1.0 - s.metallic) * s.albedo * diffuse * bounce * cool;
  return max(paint + mirror * f * s.occlusion * (1.0 - 0.5 * rough), vec3f(0.0));
  // end: light from around
}

// A side of a lamp's maps is this much narrower than a quarter of the way round, so that a look past its edge still finds something.
const LAMP_NARROW = 0.97;
// How much of a lamp's light comes to a place. `n`: the way out of the triangle itself. The same sides as in lamps.blood.
fn lamp_shadow(i: u32, place: vec3f, n: vec3f, turn: f32) -> f32 {
  let how = frame.lamp_shades[i];
  if (how.x < 0.0 || turn < 0.0) { return 1.0; }
  let raw = place - frame.lamps[i * 2u].xyz;
  let far = max(abs(raw.x), max(abs(raw.y), abs(raw.z)));
  let texel = 1.0 / f32(textureDimensions(lamp_maps).x);
  // look a little above the surface, more where the light grazes it, so that it doesn't shade itself
  let grazed = 1.0 - saturate(dot(n, -raw) / max(length(raw), 0.001));
  let p = raw + n * far * texel * (2.0 + 5.0 * grazed);
  let a = abs(p);
  var q: vec3f;
  var side = 0.0;
  if (a.x >= a.y && a.x >= a.z) { q = vec3f(p.z, p.y, a.x); side = select(0.0, 1.0, p.x < 0.0); }
  else if (a.y >= a.z) { q = vec3f(p.x, p.z, a.y); side = select(2.0, 3.0, p.y < 0.0); }
  else { q = vec3f(p.x, p.y, a.z); side = select(4.0, 5.0, p.z < 0.0); }
  let uv = q.xy / max(q.z, 0.0001) * LAMP_NARROW * vec2f(0.5, -0.5) + 0.5;
  // a hair nearer to the lamp, in metres, whatever the distance
  let near = max(q.z - q.z * texel * 2.0 - 0.002, 0.001);
  let deep = how.y + how.z / near;
  var open = 0.0;
  var way = vec2f(cos(turn), sin(turn));
  // from the outermost look inwards. If the first three agree there is no edge of a shadow here, and that is most of a picture
  for (var k = i32(how.w) - 1; k >= 0; k--) {
    let r = sqrt((f32(k) + 0.5) / how.w) * 2.6 * texel;
    open += textureSampleCompareLevel(lamp_maps, lamp_look, uv + way * r, i32(how.x + side), deep);
    if (k == i32(how.w) - 3 && (open <= 0.0 || open >= 3.0)) { return open / 3.0; }
    way = vec2f(way.x * -0.73736888 - way.y * 0.67549030, way.x * 0.67549030 + way.y * -0.73736888);
  }
  return open / how.w;
}

// Everything that throws light on it: the sun, the sky and what is in it, the lamps. `even`: its normal without the relief,
// and how steep a lamp has to stand for all of the relief to show.
// `flat_`: the way out of the triangle itself; `turn`: another one for each pixel, below 0 where no shadow falls.
fn lit(s: Surface, even: vec4f, view: vec3f, place: vec3f, shade: f32, flat_: vec3f, turn: f32) -> vec3f {
  // what a lamp gives to paint and what it mirrors in it are kept apart
  var given = vec3f(0.0);
  var glint = vec3f(0.0);
  var bare = s;
  bare.albedo = s.albedo * s.metallic;
  // part: lamps => var lamps = vec3f(0.0);
  for (var i = 0u; i < u32(frame.nebula.w); i++) {
    let lamp = frame.lamps[i * 2u];
    let way = lamp.xyz - place;
    if (dot(way, way) >= lamp.w * lamp.w) { continue; }
    let far = length(way);
    // it ends softly at its reach
    let left = clamp(1.0 - pow(far / lamp.w, 4.0), 0.0, 1.0);
    let light = frame.lamps[i * 2u + 1u];
    // a big one is never nearer than its own size
    let to_lamp = way / max(far, 0.001);
    // a lamp behind both the even face and the relief gives nothing, so its shadow needn't be looked up
    let faces = max(dot(even.xyz, to_lamp), dot(s.normal, to_lamp)) + s.soft;
    if (left > 0.0 && faces > 0.0) {
      let come = light.rgb * (left * left / (far * far + light.w * light.w + 0.15) * lamp_shadow(i, place, flat_, turn));
      // near a lamp a face is fully lit at the least tilt. Where the light only grazes it the relief would be nothing but bright
      // and black blotches, so there the even face decides
      let along = dot(even.xyz, to_lamp);
      given += come * max(mix(along, dot(s.normal, to_lamp), smoothstep(0.0, even.w, along)), 0.0) / PI;
      glint += direct_light(bare, view, to_lamp, come);
    }
  }
  // close to a lamp an eye gets used to it: paint keeps its colour and never gets brighter than a third of sunlight, and only
  // what is mirrored may shine. A coloured lamp is a little white too, or red paint would be black beside it
  given = mix(given, vec3f(dot(given, vec3f(0.33))), 0.42);
  given /= 1.0 + max(given.r, max(given.g, given.b)) / 0.34;
  glint /= 1.0 + max(glint.r, max(glint.g, glint.b)) / 2.5;
  let lamps = s.albedo * (1.0 - s.metallic) * given * mix(1.0, s.occlusion, 0.7) + glint;
  // end: lamps
  return direct_light(s, view, sun.to_sun.xyz, sun.sun_light.rgb * shade) + from_everywhere(s, view) + lamps;
}

// Points are thrown away last, after everything is worked out: with a loop after a discard Safari can make NaN of what the shader
// gives, which shows as bright dots. A hole in a cutout comes back with a negative alpha.
@fragment fn fs(incoming: Point, @builtin(front_facing) front_face: bool) -> @location(0) vec4f {
  var p = incoming;
  if (p.face < 2u && front_face == (p.face == 1u)) { p.normal = -p.normal; }
  let light = light_at(p);
  if (hidden(p) || light.a < 0.0) { discard; }
  return light;
}

// under the floor nothing shows in the mirror
fn hidden(p: Point) -> bool {
  if (frame.wet.z > 1.5) { return p.place.y < frame.wet.x + 0.004; }
  return (p.kind.w & 2u) != 0u && opens_here(p.place, p.at.xy);
}

fn light_at(p: Point) -> vec4f {
  let in_mirror = frame.wet.z > 1.5;
  let across = dpdx(p.place); let down = dpdy(p.place);
  // what is finer than a pixel would only flicker
  let within_right = dpdx(p.within); let within_down = dpdy(p.within);
  let size_of_pixel = abs(within_right) + abs(within_down);
  let uv_across = dpdx(p.uv); let uv_down = dpdy(p.uv);
  let paint = textureSample(color_picture, pictures, p.uv);
  let bump = textureSample(normal_picture, pictures, p.uv).xyz * 2.0 - 1.0;
  let more = textureSample(surface_picture, pictures, p.uv);
  let shine = textureSample(glow_picture, pictures, p.uv);

  var n = normalize(p.normal);
  // where the picture's right and its top point to, in the world
  let area = uv_across.x * uv_down.y - uv_down.x * uv_across.y;
  let right = (across * uv_down.y - down * uv_across.y) * sign(area);
  let flat_right = right - n * dot(n, right);
  // measured against how far a pixel reaches here: a fixed limit would take the relief away from whatever is seen from very near
  let reach = dot(uv_across, uv_across) + dot(uv_down, uv_down);
  if (dot(flat_right, flat_right) > 1e-8 * (dot(across, across) + dot(down, down)) * reach && abs(area) > 1e-5 * reach) {
    let t = normalize(flat_right);
    let top = -(down * uv_across.x - across * uv_down.x) * sign(area);
    let b = cross(n, t);
    n = normalize(t * bump.x + b * select(-1.0, 1.0, dot(b, top) > 0.0) * bump.y + n * max(bump.z, 0.05));
  }
  if (p.kind.x == BOX || p.kind.x == CYLINDER) { n = worn(p, n); }
  // what it is made of. Whatever brings normals of its own has said that already
  let painted_on = PAINTED || textureDimensions(normal_picture).x > 1u;
  // places in a picture may be below 0 too, and then they say nothing about what it is made of
  let kind = select(p.kind.y, 0u, max(max(textureDimensions(color_picture).x, textureDimensions(surface_picture).x), textureDimensions(glow_picture).x) > 1u);
  let side = vec3f(dot(n, p.side_x), dot(n, p.side_y), dot(n, p.side_z));
  let h = p.half_size;
  // wood grows along the longest side
  let long = select(select(vec3f(0.0, 0.0, 1.0), vec3f(1.0, 0.0, 0.0), h.x > h.z), vec3f(0.0, 1.0, 0.0), h.y >= max(h.x, h.z));
  let pixel = length(size_of_pixel);
  let near = 1.0 - clamp(pixel * 40.0, 0.0, 1.0);
  let fine = 1.0 - clamp(pixel * 90.0, 0.0, 1.0);
  var made = Made(vec3f(1.0), vec4f(0.0), 0.0, 1.0, 0.0, 1.0);
  // a picture of its stuff, if there is one, or else a pattern
  let picture_of = frame.laid[min(kind, 15u)];
  let is_laid = !painted_on && picture_of.x > 0.0;
  var lean = vec3f(0.0);
  // part: surface patterns =>
  if (is_laid) {
    let here = p.within + select(vec3f(0.0), three(vec3i(i32(p.kind.z), 11, 5)) * 8.0, p.kind.z > 0u);
    let on = laid_on(i32(picture_of.x) - 1, picture_of.y, here, within_right, within_down, side, frame.right.w > 0.0);
    // large soft spots, so that one doesn't see the picture come again
    made.tint = on.tint * picture_of.z * (0.86 + 0.28 * cloudy(here * 0.6 + 19.0));
    made.open = on.open;
    // the game's own roughness still counts: 0.6, what a thing has if nobody says anything, is the picture as it was made.
    // Pits, and the dark between leaves, don't shine
    made.rough = on.rough - 0.6 + 0.4 * (1.0 - on.open);
    made.metal = select(1.0, on.metal, kind == METAL || kind == RUST);
    lean = on.lean;
  } else if (!painted_on) { made = made_of(kind, p.within, side, long, select(1.0, h.y - p.within.y, p.kind.x == BOX || p.kind.x == CYLINDER), near, fine, frame.right.w > 0.0); }
  // end: surface patterns
  // a step from one pixel to the next can't be steeper than this, or edges of things would sparkle
  let most = pixel * 0.7;
  // smooth paint and glass have no grain to see
  let much = select(1.0, smoothstep(0.1, 0.5, p.surface.x * more.g), kind == 0u);
  let by_x = clamp(dpdx(made.high), -most, most) * much;
  let by_y = clamp(dpdy(made.high), -most, most) * much;
  // every blade of grass would throw its own dark edge in the low light of a lantern
  // `n` leans already where a picture has said how
  let even = vec4f(select(n, normalize(p.normal), painted_on), select(0.3, 1.4, kind == GRASS));
  if (is_laid) { n = normalize(n + p.side_x * lean.x + p.side_y * lean.y + p.side_z * lean.z); }
  else if (!painted_on && frame.right.w > 0.0) { n = bumped(n, across, down, by_x, by_y); }

  // the last slope is taken, and the lamps needn't be worked out for what is thrown away
  // mask test
  if (hidden(p)) { return vec4f(0.0); }
  var s: Surface;
  s.albedo = p.color * paint.rgb;
  s.roughness = clamp(p.surface.x * more.g, 0.045, 1.0);
  s.metallic = p.surface.y * more.b;
  s.normal = n;
  let seen = textureSampleLevel(sky_seen, soft_, p.at.xy * frame.size.zw, 0.0).r;
  s.occlusion = more.r * seen;
  // nothing throws back more light than comes, however bright a spot of a surface's picture is
  let limit = select(1e9, max(0.92, max(s.albedo.r, max(s.albedo.g, s.albedo.b))), is_laid);
  s.albedo = min(mix(s.albedo * made.tint, made.over.rgb, made.over.a), vec3f(limit));
  s.roughness = clamp(s.roughness + made.rough * smoothstep(0.0, 0.3, s.roughness), 0.045, 1.0);
  s.metallic = select(s.metallic * made.metal, s.metallic, s.metallic < 0.0);
  s.occlusion *= made.open;
  // dirt gathers where little sky comes in
  if (kind == OLD_STONE) { s.albedo *= mix(vec3f(0.42, 0.37, 0.28), vec3f(1.0), smoothstep(0.30, 0.92, seen)); }

  // the mirror's eye is as far below the floor as the camera is above it
  let view = normalize(vec3f(0.0, select(0.0, 2.0 * frame.wet.x, in_mirror), 0.0) - p.place);
  // part: wet floor shading =>
  if (frame.wet.y > 0.0 && !in_mirror && abs(p.place.y - frame.wet.x) < 0.03 && normalize(p.normal).y > 0.95) {
    // water stands where the floor is lowest, and in soft spots a few steps wide
    let ground = (p.place + sun.eye.xyz) * vec3f(1.0, 0.0, 1.0);
    let deep = 0.62 * cloudy(ground * 0.8 + 31.0) + 0.38 * cloudy(ground * 2.3 + 7.0) + 0.30 * (1.0 - s.occlusion);
    let much = frame.wet.y;
    let water = smoothstep(1.0 - much, 1.12 - much, deep);
    let damp = saturate(much * 1.6 + 0.4 * water) * smoothstep(0.0, 0.05, much);
    s.albedo *= mix(1.0, 0.55, damp);
    s.roughness = mix(mix(s.roughness, min(s.roughness, 0.34), damp), 0.045, water);
    s.normal = normalize(mix(s.normal, vec3f(0.0, 1.0, 0.0), water * 0.97));
    // without a mirror, on the low level or while pictures come too late, it is as wet and shows the sky
    if (frame.wet.z > 0.5) {
      // a tilted normal looks to the side, as the camera sees it, whichever way that looks
      let right = normalize(frame.right.xyz);
      let front = cross(vec3f(0.0, 1.0, 0.0), right);
      let there = vec2f(1.0 - p.at.x * frame.size.z, p.at.y * frame.size.w) - vec2f(dot(s.normal, right), dot(s.normal, front)) * 0.10;
      mirrored = vec4f(textureSampleLevel(in_floor, soft_, there, sqrt(max(s.roughness - 0.045, 0.0)) * (frame.wet.w + 1.5)).rgb, 1.0);
    }
  }
  // end: wet floor shading
  // A joint can stretch the skin around a bend until its normal faces away.
  // Only repair those pixels. Leave ordinary grazing highlights alone.
  if (p.kind.x == SKIN && dot(s.normal, view) < 0.0) {
    // A flat sheet seen from behind is no fold. Compare the interpolated
    // normal with the triangle itself, independent of winding.
    let axis = cross(across, down);
    let aligned = dot(axis, normalize(p.normal));
    let fold = 1.0 - smoothstep(0.80, 0.99, aligned * aligned / max(dot(axis, axis), 1e-30));
    let facing = smoothstep(-1.0, -0.90, dot(s.normal, view));
    let fixed = normalize(s.normal + view * (0.10 - dot(s.normal, view)));
    s.normal = normalize(mix(s.normal, fixed, fold * facing));
  }
  let shine_of_its_own = p.glow * shine.rgb;
  // the way out of the triangle itself, or the bent edges would shade themselves
  let flat_ = normalize(p.normal);
  // without a sun, as in a closed hall by night, nothing has to be looked up
  let unshaded = p.kind.w & 1u;
  var shade = f32(unshaded);
  // A leaf also takes light from behind. Use the final slope, including any puddle.
  let faces_sun = kind == LEAF || dot(s.normal, sun.to_sun.xyz) > -0.24 * s.soft;
  // part: sun shadow sampling => shade = 1.0;
  if (faces_sun && unshaded == 0u && any(sun.sun_light.rgb > vec3f(0.0))) { shade = sun_shadow(p.place, flat_, p.at.xy); }
  // end: sun shadow sampling
  let turn = select(dither(p.at.xy) * 6.2831853, -1.0, unshaded == 1u);
  if (p.surface.y < 0.0) {
    // the tint darkens what is behind it more than it shines itself, or the pane would look like milk
    // glass: its colour covers a part of what is behind it, and what it mirrors lies on top, most at a flat angle
    let tint = clamp(-p.surface.y * paint.a, 0.0, 1.0);
    s.metallic = 0.0;
    s.occlusion = 1.0;
    let painted = lit(s, even, view, p.place, shade, flat_, turn);
    s.albedo = vec3f(0.0);
    let bare = lit(s, even, view, p.place, shade, flat_, turn);
    let flat_on = 0.04 + 0.96 * pow(1.0 - saturate(dot(s.normal, view)), 5.0);
    let cover = tint + (1.0 - tint) * flat_on;
    return vec4f(min(in_haze((mix(bare, painted, 0.35) * tint + bare * (1.0 - tint)) / cover + shine_of_its_own, p.place), vec3f(20000.0)), cover);
  }
  // in a narrow corner a little of the sun is lost too, finer than a shadow map can tell
  var c = lit(s, even, view, p.place, shade * mix(1.0, s.occlusion, 0.35), flat_, turn);
  if (kind == LEAF) {
    // the sun shines through a leaf, warm and yellow green, most where one looks towards it
    let through = 0.55 * saturate(-dot(n, sun.to_sun.xyz)) + 0.75 * pow(saturate(-dot(view, sun.to_sun.xyz)), 5.0);
    c += s.albedo * vec3f(1.5, 1.25, 0.35) * sun.sun_light.rgb * (shade * s.occlusion * through / PI);
  }
  // brighter than this the card has no number for
  return vec4f(min(in_haze(c + shine_of_its_own, p.place), vec3f(20000.0)), 1.0);
}
