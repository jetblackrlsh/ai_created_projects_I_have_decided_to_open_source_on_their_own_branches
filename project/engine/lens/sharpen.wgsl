// Gives back some of the sharpness that averaging pictures or smoothing edges takes away. `around`: the mean of the four pixels beside
// it; `much`: 0 nothing, 0.35 usual. Bounded, so that bright edges get no halo.
fn sharpened(mid: vec3f, around: vec3f, much: f32) -> vec3f { return clamp(mid + (mid - around) * much, mid * 0.6, mid * 1.5); }
