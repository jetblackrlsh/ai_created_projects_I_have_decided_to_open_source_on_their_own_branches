// A figure's shadow: only where its corners are. Behind the sun's CAST_WGSL and package figure's POSED_WGSL. After a change:
// node kit/plain/make-shader.mjs

@group(0) @binding(1) var<storage, read> figure_joints: array<vec4f>;

@vertex fn vs(
  @builtin(vertex_index) vertex: u32, @location(0) corner: vec3f, @location(1) normal: vec3f,
  @location(10) joints: vec4u, @location(11) weights: vec4f, @location(12) figure: u32, @location(14) shape: u32,
) -> @builtin(position) vec4f {
  return shadow_place(figure_place(figure_rows(figure, joints, weights), figure_corner(shape, vertex, corner, normal).place));
}
