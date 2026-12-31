// A figure before the light: depth and normals. Behind frame.wgsl, lens' NORMAL_WGSL, form.wgsl (its `vs` under another name) and package
// figure's POSED_WGSL. After a change: node kit/plain/make-shader.mjs

@group(0) @binding(1) var<storage, read> figure_joints: array<vec4f>;

@vertex fn vs(
  // mask input
  @builtin(vertex_index) vertex: u32, @location(0) corner: vec3f, @location(1) normal: vec3f,
  @location(10) joints: vec4u, @location(11) weights: vec4f, @location(12) figure: u32, @location(14) shape: u32,
) -> Point {
  let r = figure_rows(figure, joints, weights);
  let c = figure_corner(shape, vertex, corner, normal);
  let place = figure_place(r, c.place);
  var out: Point;
  out.face = 2u;
  out.at = frame.matrix * vec4f(place, 1.0);
  out.normal = figure_normal(r, c.normal);
  // mask corner
  return out;
}
