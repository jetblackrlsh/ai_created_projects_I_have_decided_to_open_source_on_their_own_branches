// Surfaces from pictures, for whatever has no pictures of its own: they tile, and they are laid on from three sides, in metres
// of the thing itself, so that a wall and a ball need no places in a picture. Behind stuff.wgsl. After a change:
// node kit/plain/make-shader.mjs

// One layer for each stuff (surfaces.blood). The colour, a tint, and how open it lies (alpha); how it
// leans to the picture's right and top, how rough it is, how much metal.
@group(3) @binding(3) var laid_colors: texture_2d_array<f32>;
@group(3) @binding(4) var laid_reliefs: texture_2d_array<f32>;
@group(3) @binding(5) var laid_sampler: sampler;

struct Laid {
  tint: vec3f,
  open: f32,
  // along the thing's own sides
  lean: vec3f,
  rough: f32,
  metal: f32,
}

struct Look { color: vec4f, relief: vec4f }
fn look_at(layer: i32, uv: vec2f, right: vec2f, down: vec2f) -> Look {
  return Look(textureSampleGrad(laid_colors, laid_sampler, uv, layer, right, down), textureSampleGrad(laid_reliefs, laid_sampler, uv, layer, right, down));
}
// A large floor would show the same crack every two metres. So it is divided into large soft patches, and each shows another
// place of the picture. `patch_`: which one, and how far it has gone over into the next. Only there one looks twice.
fn look(layer: i32, uv: vec2f, right: vec2f, down: vec2f, patch_: vec2f) -> Look {
  let here = look_at(layer, uv + three(vec3i(i32(patch_.x), 3, 7)).xy, right, down);
  if (patch_.y <= 0.0) { return here; }
  let next = look_at(layer, uv + three(vec3i(i32(patch_.x) + 1, 3, 7)).xy, right, down);
  // what stands out goes first, so that a crack ends at a pore and not in a blur
  let k = smoothstep(0.25, 0.75, patch_.y + 0.5 * (next.color.a - here.color.a) * 4.0 * patch_.y * (1.0 - patch_.y));
  return Look(mix(here.color, next.color, k), mix(here.relief, next.relief, k));
}

// `often`: pictures for each metre. `right` and `down`: how `at` changes from pixel to pixel. `every`: false takes only the
// side that it faces most, and no patches.
fn laid_on(layer: i32, often: f32, at: vec3f, right: vec3f, down: vec3f, side: vec3f, every: bool) -> Laid {
  let a = abs(side);
  var w = a * a * a * a;
  w /= w.x + w.y + w.z;
  if (!every) { w = select(select(vec3f(0.0, 0.0, 1.0), vec3f(1.0, 0.0, 0.0), a.x > a.z), vec3f(0.0, 1.0, 0.0), a.y >= max(a.x, a.z)); }
  // what hardly counts isn't looked at: most of a wall is one side
  w = select(w, vec3f(0.0), w < vec3f(0.05));
  let p = at * often; let r = right * often; let d = down * often;
  var patch_ = vec2f(0.0);
  if (every) {
    let n = cloudy(p * 0.9 + 7.0) * 8.0;
    patch_ = vec2f(floor(n), smoothstep(0.6, 1.0, fract(n)));
  }
  // the other face of a wall shows another place of the picture
  let back = select(vec3f(0.0), vec3f(0.43, 0.29, 0.61), side < vec3f(0.0));
  var color: array<vec4f, 3>;
  var relief: array<vec4f, 3>;
  if (w.x > 0.0) {
    let l = look(layer, vec2f(p.z, -p.y) + 0.17 + back.x, vec2f(r.z, -r.y), vec2f(d.z, -d.y), patch_);
    color[0] = l.color; relief[0] = l.relief;
  }
  if (w.y > 0.0) {
    let l = look(layer, p.xz + 0.37 + back.y, r.xz, d.xz, patch_);
    color[1] = l.color; relief[1] = l.relief;
  }
  if (w.z > 0.0) {
    let l = look(layer, vec2f(p.x, -p.y) + 0.71 + back.z, vec2f(r.x, -r.y), vec2f(d.x, -d.y), patch_);
    color[2] = l.color; relief[2] = l.relief;
  }
  // where two sides meet, what stands out covers what lies deep; mixed evenly both would only be blurred
  let up = select(vec3f(0.0), w + 0.4 * vec3f(color[0].a, color[1].a, color[2].a), w > vec3f(0.0));
  var k = max(up - max(up.x, max(up.y, up.z)) + 0.2, vec3f(0.0));
  k /= k.x + k.y + k.z;
  let c = color[0] * k.x + color[1] * k.y + color[2] * k.z;
  let m = relief[0] * k.x + relief[1] * k.y + relief[2] * k.z;
  let x = relief[0].xy * 2.0 - 1.0; let y = relief[1].xy * 2.0 - 1.0; let z = relief[2].xy * 2.0 - 1.0;
  let lean = vec3f(0.0, x.y, x.x) * k.x + vec3f(y.x, 0.0, -y.y) * k.y + vec3f(z.x, z.y, 0.0) * k.z;
  return Laid(c.rgb, c.a, lean, m.b, m.a);
}
