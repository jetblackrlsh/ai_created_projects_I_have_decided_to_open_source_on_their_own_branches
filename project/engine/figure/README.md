# figure

Figures with a skeleton, out of any `.glb`: posed, drawn, and with a shadow.

**A game doesn't need any of this.** It names its files in `figures`, keeps a `kit.Actor` and draws it with `p.actor`: see `kit/actor.blood`. This package is what works beneath, for whoever paints by themselves.

```blood
let fox = figure.load(bytes) catch { t => { say("${t.what} ${t.fix}") ; return } }
let _ = fox.once(["jump", "wave"])                        // these play one time; all others repeat
let (neck, shoulder, hand) = (fox.joint("neck"), fox.joint("shoulder.R"), fox.joint("hand.R"))
for name in fox.missing(["neck", "shoulder.R", "hand.R"]) { say("fox.glb has no joint called $name") }

let f = figure.Figure.new(fox)

// every step
f.at = place
f.turn = figure.facing(way)
let _ = f.play(fox, if fast { "run" } else { "walk" }, 0.2)   // the same clip again goes on, so call it always
if sees_you { let _ = f.play_over(fox, "wave", shoulder, 0.15) }
if near { f.look(neck, ball, 1.2) } else { f.look_away(neck) }
f.step(fox, dt)
let lantern = f.holds(fox, hand)                           // where a thing in its hand is
```

| You want | Use |
|---|---|
| Another clip, faded | `play`; `play_again` from its beginning |
| Only the arm, or the upper body | `play_over(body, clip, joint, fade)`: that joint and all that hangs on it. A clip that plays once leaves by itself, `stop_over` ends the others, `play_over_again` begins anew at every blow |
| A head that follows somebody | `look(joint, place, most)`: the figure's front goes there, at most so many radians. A chest and a neck together look better than a neck alone |
| An arm that points | `point(shoulder, hand, place, most)`: the hand comes to lie that way, however the elbow is bent |
| A smile, closed eyes | `shape(body, name, much)`, by the names of the file's morph targets (`body.shapes()`); `unshape()` leaves them to the clips. The eight strongest at once |
| A joint turned by hand | `bend(joint, turn)`, in the figure's axes: x its left, y up, z ahead |
| A thing in a hand | `holds(body, joint)`: put it there as it would be at rest, upright and facing +z |
| Steps that keep up with the ground | `set_speed(speed / the clip's own)` |

**Drawing.** Your pipeline draws both sides (`cull: 0`), because a mirrored limb has its triangles the other way round. `Crew` keeps the meshes and all joints on the graphics card. A hundred of a kind are as many draws as one, and cost 48 bytes for each joint in every picture. Your pipelines, light and pictures stay yours; the head of `crew.blood` shows how it goes together:

```blood
let crew = figure.Crew.new(960, mut c)
let foxes = crew.add(fox, mut c) ?? 0
// each picture
crew.clear(eye)
for f in all { let _ = crew.put(foxes, fox, f, 0) }
let _ = crew.send(mut c)
// in the sun's shadow pass and in your own: your pipeline, then
c.use_group(GROUP, crew.group())
crew.draw(mut c)
```

**When the game keeps what its figures do.** `f.act(body, act)` poses a figure out of plain numbers: clips with their seconds and shares, clips over a joint, and where joints look. Nothing is kept from one picture to the next, so a tool that draws one step in ten shows the same as a fast screen. `body.lacks(act, file)` tells of a name that isn't in the file, `body.at_rest()` how tall it is, `f.around(body)` the box round it now, and `body.glows()` what shines in it.

**What is in a file:** `body.card()` tells it as JSON: height and lowest point in the file's units, clips with their seconds, the joints that each moves, how fast its feet go, when they come down and at which second, or between which two, it stands, joints, shapes, the clip in which it stands still, and which way it seems to face, if its feet tell.

- **Every rig works.** The joints' own axes, which each program lays differently, never matter: all is measured against the resting model, whose front is +z, as glTF asks.
- **Mirrored, squashed and tiny skeletons** are no matter either.
- **Names that aren't there** do nothing, or give `false`; never a crash, and never another joint. `body.clips()` and `body.joints()` list what there is.
- **The same on every computer:** the same steps give the same bits on Apple's chips, x86-64 and in WebAssembly. A test holds that.
- **What it can't take, it says,** with what to do about it: no skeleton, a mesh that isn't bound to it, more than 256 joints, a damaged file. Cameras, lights, extra extensions, missing normals or names are no trouble. A vertex goes with at most four joints.

