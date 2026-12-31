// The light of this moment, group 1. Places are relative to the camera, in metres; light is linear and has no upper end.
struct Cascade {
  right: vec4f,           // light-space x of a camera-relative point is dot(rel, right.xyz) + right.w,
  up: vec4f,              //   and so on; x and y run from -1 to 1, depth from 0 (near the sun) to 1
  depth: vec4f,
  size: vec4f,            // metres per texel, metres of depth range, layer, unused
}
struct Sun {
  to_sun: vec4f,
  sun_light: vec4f,       // what a white surface facing it gives back, times pi
  ambient_up: vec4f,      // light from everywhere on a white surface facing up, down, to the sun,
  ambient_down: vec4f,    //   away from it and across
  ambient_sun: vec4f,
  ambient_far: vec4f,
  ambient_side: vec4f,
  haze: vec4f,            // density per metre, scale height, density of a lower mist, its scale height
  fog_cool: vec4f,        // colour away from the sun; w: where the mist starts, in metres from the eye
  fog_warm: vec4f,        // colour towards the sun; w: how narrow the glow is
  sky_top: vec4f,
  eye: vec4f,             // the camera in the world, seconds
  air: vec4f,             // thickness everywhere alike, per metre; the height of the mist's floor; a haze that thickens with the square of the
                          //   distance: 1.732 over the metres at which a twentieth is left
  maps: vec4f,            // shadow maps, looks into them for a pixel, number of the picture
  cascades: array<Cascade, 8>,
}
@group(1) @binding(0) var<uniform> sun: Sun;
