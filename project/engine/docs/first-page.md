# First page: what cannot be guessed

Start every game by implementing `impl kit.Game for Play` in `game/game.blood`, leaving `game/web.blood` untouched, and reading `engine/kit/README.md`.

## Game conventions (`kit` and `engine/plain`)

| Rule | Exact convention |
|---|---|
| **Up, ahead, right** | **Right-handed: `+Y` is up (`kit.UP`), `-Z` is ahead (`kit.AHEAD`), `+X` is right (`kit.RIGHT`).** Yaw `0` looks ahead (`-Z`), positive `yaw` turns **left**, positive `tilt`/`pitch` looks **up**. |
| **Units and angles** | **Metres, seconds, radians.** `kit.block(middle, size)` takes whole sizes; only a radius is a half. Exception: `kit.camera(from, to, lens)`, `kit.Follow.lens`, `kit.FirstPerson.lens` and `kit.ShotKey.lens` take **`lens` in degrees** (`kit.Camera.lens` and `orc_camera`/`orc_free_camera` use **radians**). |
| **Triangle winding** | **Front faces are counter-clockwise (CCW).** Back faces are hidden (`cull: 1`, `clockwise: false`). |
| **Places relative to camera** | **Positions are shifted relative to the camera before GPU upload** (`world_pos - camera.at`). `kit.Camera.matrix(aspect)` maps camera-relative metres to clip space (column-major `[f32; 16]`). |
| **Depth reversed** | **Infinite reverse-Z:** depth is **`1.0`** at `near` (`0.1` m) and **`0.0`** infinitely far (`Depth32`, clear `0.0`, compare `Greater`). |
| **Light is linear** | **`kit.rgb(0xRRGGBB)` stores sRGB bytes**; `kit.Color.light()` converts to linear light (`0..1`). `engine/plain` shades in linear light and encodes sRGB itself in `on_screen`. |
| **Fixed step and seeds** | **`step` is always `1/60` s (`kit.STEP`).** Never read a clock; use `kit.dice(seed, "name")`. `fn step(mut g: Self, i: kit.Input, mut s: kit.Sound)`. `draw` starts from an empty `kit.Picture` and must not mutate game state. |
| **Input signs** | `i.now.look_x` / `look_y` (radians/step) and `point_x` / `point_y` (`-1..1`) are positive **right** and **up** (`Follow.step` subtracts `look_x` from `yaw`). With `.even()` in `about`, `point_x` goes beyond 1 in a wide window. `wheel` is notches, positive **up**. |
| **HUD (`p.words`)** | `p.words.text` / `.box` / `.bar` anchor to corners/edges (`.TopLeft` .. `.BottomRight`) in hundredths of `min(width, height)` — never pixels (keep text `size >= 4`, `5` for main numbers). `x`/`y` go inward from edges, or right/down from a middle. Colours are sRGB (`kit.rgb(...).faded(...)`). Plain text only. |
| **State and numbers** | `fn state(g: Self) -> kit.State` returns `.Menu`, `.Playing`, `.Won`, or `.Lost`. In `fn numbers(g: Self, mut n: kit.Numbers)`, emit the same names in the same order every step (`n.number`, `n.count`, `n.flag`, `n.word`, `n.place`); non-finite numbers become a problem report. |

## Engine packages and host contract (when working below `kit`)

- **`render` (`Camera`, `Commands`, `Pipeline`):** same axes (`+Y` up, `-Z` ahead, positive `yaw` left), metres (`NEAR_M = 0.1`), camera-relative `view_proj()` / `shifted_proj()` / `sees()`, infinite reverse-Z (`1.0` near to `0.0` far), default `cull: 1` and `clockwise: false` (terrain sets `clockwise: true`). `render` carries no shaders; WGSL shaders use entry points `vs` and `fs`.
- **`texture` and `model`:** `texture.Use.Color` filters mips in linear light and emits `RGBA8_SRGB`; `Use.Normal` and `Use.Data` stay linear `RGBA8`. `model.Mesh.indices` is a CCW triangle list, `Mesh.colors` is linear RGBA, base/emissive images are sRGB, and normal/roughness/metallic/occlusion images are linear.
- **Host contract (`engine/cli/CONTRACT.md`):** `game/web.blood` forwards the `@export`s to `plain` and `kit.Run<Play>`; games using `kit` do not edit it. The engine core and game code are pure Blood (`caps: []`) emitting a portable drawing command stream and WGSL shaders; `orc` ships with a WebGPU browser runner and headless software rendering (`orc see`), and another host (such as a native desktop runner, not shipped in `orc` yet) is meant to read the same contract without changing game code.

## Next to read

- To play a game with the built-in browser runner: `orc open` in its folder (`orc help open`)
- Language traps (verified against Blood 0.0.26): [blood.md](blood.md)
