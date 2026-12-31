// One of the six sides of a lamp's shadows: where a place comes to lie on it. It stands in the sun's CAST_WGSL's place, before
// shade.wgsl. thing.wgsl reads the maps with the same ways. After a change: node kit/plain/make-shader.mjs

struct Side {
  // to the right, up and ahead as this side looks; right.w and up.w: how depth goes with distance
  right: vec4f,
  up: vec4f,
  ahead: vec4f,
  // the lamp, seen from the camera, and how much narrower than its side the picture is
  lamp: vec4f,
}
@group(1) @binding(0) var<uniform> side: Side;
fn shadow_place(rel: vec3f) -> vec4f {
  let p = rel - side.lamp.xyz;
  let far = dot(p, side.ahead.xyz);
  return vec4f(vec2f(dot(p, side.right.xyz), dot(p, side.up.xyz)) * side.lamp.w, side.right.w * far + side.up.w, far);
}
