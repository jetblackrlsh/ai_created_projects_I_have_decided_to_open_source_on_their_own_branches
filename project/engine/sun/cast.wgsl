@group(1) @binding(1) var<uniform> slot: vec4u;
// Where a place comes to lie in the shadow map that is being drawn.
fn shadow_place(rel: vec3f) -> vec4f {
  let k = sun.cascades[slot.x];
  return vec4f(dot(rel, k.right.xyz) + k.right.w, dot(rel, k.up.xyz) + k.up.w, dot(rel, k.depth.xyz) + k.depth.w, 1.0);
}
