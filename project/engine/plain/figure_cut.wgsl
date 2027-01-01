// The same skinning as figure_shade, passing texture coordinates and coverage to the shadow fragment.
@group(0) @binding(1) var<storage, read> figure_joints: array<vec4f>;
@vertex fn vs(
  @builtin(vertex_index) vertex: u32, @location(0) corner: vec3f, @location(1) normal: vec3f, @location(2) uv: vec2f,
  @location(10) joints: vec4u, @location(11) weights: vec4f, @location(12) figure: u32, @location(14) shape: u32, @location(15) cut: vec2f,
) -> CutPoint {
  let c = figure_corner(shape, vertex, corner, normal);
  return CutPoint(shadow_place(figure_place(figure_rows(figure, joints, weights), c.place)), vec4f(uv, cut));
}
