// Physically based light, linear and unbounded. Tone mapping happens once, at the very end.
const PI = 3.14159265359;

struct Surface {
  albedo: vec3f,
  roughness: f32,
  metallic: f32,
  normal: vec3f,
  occlusion: f32,
  soft: f32,            // 1 is snow or ice: light passes through its edges, and comes out bluish; 0 for all else
}

// The haze's colour: cool, with a warm glow around the sun. The horizon has the same colour, so
// distant ground melts into the sky.
fn haze_color(dir: vec3f) -> vec3f {
  let s = pow(max(dot(dir, sun.to_sun.xyz), 0.0), sun.fog_warm.w);
  return mix(sun.fog_cool.rgb, sun.fog_warm.rgb, saturate(s));
}
fn sky_color(dir: vec3f) -> vec3f {
  return mix(haze_color(dir), sun.sky_top.rgb, smoothstep(0.02, 0.60, dir.y));
}

// Light arriving from all of the sky and the lit ground on a surface facing `n`, for a white surface.
fn ambient_from(n: vec3f) -> vec3f {
  let flat_sun = normalize(vec3f(sun.to_sun.x, 0.0, sun.to_sun.z));
  let s = dot(n, flat_sun);
  let q = n * n;
  let side = max(1.0 - n.y * n.y - s * s, 0.0);
  return select(sun.ambient_down.rgb, sun.ambient_up.rgb, n.y > 0.0) * q.y
    + select(sun.ambient_far.rgb, sun.ambient_sun.rgb, s > 0.0) * s * s
    + sun.ambient_side.rgb * side;
}

// GGX distribution, Smith visibility, Schlick Fresnel, Lambert diffuse. `light` already includes
// shadowing and distance.
fn direct_light(s: Surface, view: vec3f, to_light: vec3f, light: vec3f) -> vec3f {
  let raw = dot(s.normal, to_light);
  // In snow and the like, light wanders a few centimetres and comes out blue past the edge of the shade.
  let wrap = vec3f(0.10, 0.16, 0.24) * s.soft;
  let soft = saturate((vec3f(raw) + wrap) / ((1.0 + wrap) * (1.0 + wrap)));
  let nl = saturate(raw);
  let both = view + to_light;             // nothing at all when one looks straight against the light
  let h = select(s.normal, normalize(both), dot(both, both) > 1e-8);
  let nv = max(dot(s.normal, view), 1e-4);
  let nh = saturate(dot(s.normal, h));
  let vh = saturate(dot(view, h));
  let a = max(s.roughness * s.roughness, 0.002);
  let a2 = a * a;
  let d = nh * nh * (a2 - 1.0) + 1.0;
  let ndf = a2 / (PI * d * d);
  let vis = 0.5 / max(nl * sqrt(nv * nv * (1.0 - a2) + a2) + nv * sqrt(nl * nl * (1.0 - a2) + a2), 1e-4);
  let f0 = mix(vec3f(0.04), s.albedo, s.metallic);
  let f = f0 + (1.0 - f0) * pow(1.0 - vh, 5.0);
  let diffuse = (1.0 - f) * (1.0 - s.metallic) * s.albedo / PI;
  return (diffuse * soft + ndf * vis * f * nl) * light;
}

fn ambient_light(s: Surface, view: vec3f) -> vec3f {
  let f0 = mix(vec3f(0.04), s.albedo, s.metallic);
  let nv = saturate(dot(s.normal, view));
  let f = f0 + (max(vec3f(1.0 - s.roughness), f0) - f0) * pow(1.0 - nv, 5.0);
  let around = ambient_from(s.normal);
  let r = reflect(-view, s.normal);
  let mirror = mix(select(sun.ambient_down.rgb, sky_color(r), r.y > 0.0), around, s.roughness);
  // Light bounces on between bright surfaces, so their hollows go less dark (Jimenez et al.).
  let ao = vec3f(s.occlusion);
  let many = max(ao, ((ao * (2.0404 * s.albedo - 0.3324) + (-4.7951 * s.albedo + 0.6417)) * ao + (2.7552 * s.albedo + 0.6903)) * ao);
  return (1.0 - f) * (1.0 - s.metallic) * s.albedo * around * many + f * mirror * s.occlusion * (1.0 - 0.5 * s.roughness);
}

// Two layers of fog along the ray from the camera: wide haze, and mist that lies
// low. `rel` is camera-relative.
fn fog_depth(rel: vec3f, dist: f32, density: f32, height: f32, start: f32, base: f32) -> f32 {
  let k = rel.y / height;
  let b = max(select(k, select(-1e-3, 1e-3, k >= 0.0), abs(k) < 1e-3), -2.0);
  return max(dist - start, 0.0) * density * exp(-max(sun.eye.y - base, 0.0) / height) * (1.0 - exp(-b)) / b;
}
fn fog_amount(rel: vec3f) -> f32 {
  let dist = length(rel);
  let deep = dist * sun.air.z;            // squared: what is near stays clear, and what is far goes
  return 1.0 - exp(-sun.air.x * dist - fog_depth(rel, dist, sun.haze.x, sun.haze.y, 0.0, sun.air.y) - fog_depth(rel, dist, sun.haze.z, sun.haze.w, sun.fog_cool.w, sun.air.y) - deep * deep);
}
fn add_fog(color: vec3f, rel: vec3f) -> vec3f {
  if (dot(rel, rel) < 1e-8) { return color; }
  return mix(color, haze_color(normalize(rel)), fog_amount(rel));
}
