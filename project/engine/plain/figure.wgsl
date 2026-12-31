// A figure's corners in the light: the same surface as a thing's, on joints. Behind frame.wgsl, the sun's functions, air.wgsl,
// stuff.wgsl, thing.wgsl (its `vs` under another name) and package figure's POSED_WGSL. After a change: node kit/plain/make-shader.mjs

@group(0) @binding(1) var<storage, read> figure_joints: array<vec4f>;
// for each figure its tint as light, and its glow
@group(0) @binding(2) var<storage, read> figure_looks: array<vec4f>;

@vertex fn vs(
  // mask input
  @builtin(vertex_index) vertex: u32,
  @location(0) corner: vec3f, @location(1) normal: vec3f, @location(2) uv: vec2f, @location(3) paint: vec4f, @location(4) shine: vec4f,
  @location(10) joints: vec4u, @location(11) weights: vec4f, @location(12) figure: u32, @location(13) number: u32, @location(14) shape: u32,
) -> Point {
  let r = figure_rows(figure, joints, weights);
  let c = figure_corner(shape, vertex, corner, normal);
  let place = figure_place(r, c.place);
  let look = figure_looks[number];
  let a = vec3f(r.a.x, r.b.x, r.c.x);
  let b = vec3f(r.a.y, r.b.y, r.c.y);
  let d = vec3f(r.a.z, r.b.z, r.c.z);
  let long = max(vec3f(length(a), length(b), length(d)), vec3f(1e-9));
  var out: Point;
  out.face = 2u;
  out.at = frame.matrix * vec4f(place, 1.0);
  out.place = place;
  out.normal = figure_normal(r, c.normal);
  out.color = paint.rgb * look.rgb;
  out.glow = shine.rgb * look.rgb * MADE_TO_SHINE * max(1.0 + look.a, 0.0);
  // a file that was made for the wind stands still as a figure
  out.uv = select(uv, vec2f(uv.x, -1.0), uv.y <= WIND_MARK);
  out.surface = vec2f(paint.a, shine.a);
  // in metres, and by the corner as it was made: so the pattern of a cloth goes along with an arm
  out.within = corner * long;
  out.half_size = long * 0.5;
  out.kind = vec4u(SKIN, select(0u, u32(max(-uv.x - 1.0, 0.0)), uv.y < -0.5), 0u, 0u);
  out.side_x = a / long.x;
  out.side_y = b / long.y;
  out.side_z = d / long.z;
  // mask corner
  return out;
}
