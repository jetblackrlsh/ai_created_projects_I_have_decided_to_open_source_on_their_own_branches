# Models out of formulas: orc make

A model is one Blood file, `models/NAME.blood`. It says two things: how far any place is from the thing's skin, and what colour the skin has there. `orc make NAME` makes the triangles, unwraps them, bakes the fine shape into pictures, writes `assets/NAME.glb` and draws a sheet of it from all sides. It needs clang 16 or newer; `orc doctor` tells whether it is there. Without it `engine/art/sculpt.mjs` makes models with Node only: [looks.md](looks.md), part 2.

The file is a program of its own for this computer. It is no part of the game, never uses `kit`, and the game never uses it.

**`orc make` builds what lies in `models/` into a program and runs it on this computer.** Blood gives a shape no rights to files, programs or the network, and refuses to build one that takes them; the program sees nothing of the person's environment and has 15 minutes at most. Still, don't call it in a game whose files you haven't read and don't trust.

## A whole one

`models/baluster.blood`, then `orc make baluster --draft`:

```blood
/// A stone baluster, 0.72 m high: turned, with 12 flutes in its belly.
namespace models

@derive(Copy)
pub struct Baluster {}

/// Half of its outline from the foot up: (radius, height). It begins and ends at radius 0.
priv const SIDE: [(f32, f32); 14] = [(0.0, 0.0), (0.095, 0.0), (0.095, 0.05), (0.07, 0.07), (0.05, 0.10), (0.085, 0.20), (0.095, 0.28),
    (0.075, 0.40), (0.045, 0.52), (0.042, 0.60), (0.07, 0.64), (0.09, 0.66), (0.09, 0.72), (0.0, 0.72)]

impl carve.Shape for Baluster {
    fn room(f: Self) -> (carve.V3, carve.V3) { (carve.at3(-0.12, -0.02, -0.12), carve.at3(0.12, 0.74, 0.12)) }
    fn body(f: Self, p: carve.V3) -> f32 {
        let whole = carve.sdf_lathe(p, SIDE) - 0.003                        // 3 mm larger all round, so every edge is round
        let flute = carve.sdf_capsule(carve.ring(p, 12.0), carve.at3(0.108, 0.17, 0.0), carve.at3(0.094, 0.38, 0.0), 0.018)
        carve.sdf_smax_cubic(whole, -flute, 0.006)                          // cut out, with a soft edge
    }
    fn dist(f: Self, p: carve.V3) -> f32 {
        let grain = carve.Noise { seed: 5 }.perlin3(p.x * 90.0, p.y * 90.0, p.z * 90.0).value
        let worn = carve.Noise { seed: 6 }.perlin3(p.x * 14.0, p.y * 14.0, p.z * 14.0).value
        f.body(p) + 0.0008 * grain + 0.003 * carve.ramp(0.25, 0.6, worn)
    }
    fn paint(f: Self, at: carve.Place) -> carve.Paint {
        let patch = carve.Noise { seed: 7 }.perlin3(at.p.x * 6.0, at.p.y * 6.0, at.p.z * 6.0).value
        let stone = carve.blend(carve.V3.srgb(150u8, 141u8, 124u8), carve.V3.srgb(186u8, 176u8, 156u8), carve.ramp(-0.4, 0.4, patch))
        let dirt = carve.held((1.0 - at.open) * 1.2 + 0.5 * carve.ramp(0.12, 0.0, at.p.y), 0.0, 0.85)
        let rubbed = carve.held(at.edge * 0.5, 0.0, 0.4)
        let color = carve.blend(carve.blend(stone, carve.V3.srgb(62u8, 52u8, 42u8), dirt), carve.V3.srgb(206u8, 198u8, 180u8), rubbed)
        carve.Paint { color, rough: 0.82 - 0.2 * rubbed }
    }
}
```

The struct has the file's name in capitals: `Baluster` for `baluster.blood`, `RoofBeam` for `roof_beam.blood`. Metres, +y up, **front to -z** (only a figure looks to +z, see below), the origin where the game puts it, mostly the middle of its foot.

## What it has to say

| | |
|---|---|
| `room(f) -> (carve.V3, carve.V3)` | The box that all of it lies in, a little larger: lowest corner, highest corner. A shape that reaches its side is an error |
| `body(f, p: carve.V3) -> f32` | Metres from `p` to the skin, below 0 inside. What the triangles show |
| `dist(f, p: carve.V3) -> f32` | The same with all that is finer than a centimetre: grain, cracks, chisel marks, folds. It becomes relief in the picture and costs no triangles. Without it, `body` |
| `paint(f, at: carve.Place) -> carve.Paint` | `carve.Paint { color, rough: 0.7, metal: 0.0 }`. `at.p` the place, `at.n` where its skin looks, `at.open` from 1 where all light comes in to 0 deep in a corner, `at.edge` above 0 on what stands out and below 0 in a groove |
| `grain(f) -> f32` | Metres between two looks at `body`. Without it, the longest side by 260. Take half of the thinnest part, or that part goes missing. At most 1000 looks along the longest side |
| `finer(f, p: carve.V3) -> f32` | 2.0 where the picture is to be twice as fine, as in a face. Without it 1.0 |
| `zone(f, p: carve.V3) -> u32` | A number for each part that lies close to another, such as an arm beside a body, so that they get pieces of picture of their own |

`body` may be wrong away from the skin, but never by more than twice too far. Squeezing or bending space, a large noise or a steep step does that: then multiply the whole by 0.6. Otherwise thin parts can go missing.

`carve.V3.srgb(150u8, 141u8, 124u8)` is a colour as one picks it; `color` itself is linear light. Brass, bronze and gold: `metal: 1.0` and `rough` from 0.3 where rubbed to 0.6.

## What there is to build with

All with `carve.` before them. `a`, `b` are places, `r` a radius, `k` how many metres soft. This table is all there is for a shape: `orc blood map` knows only the game's own packages and not `carve`.

| | |
|---|---|
| `at3(x, y, z)`, `a.add(b)`, `a.sub(b)`, `a.mul(2.0)`, `a.dot(b)`, `a.length()` | Places. A thing stands elsewhere when it gets `p.sub(at3(..))` |
| `sdf_sphere(p, r)`, `sdf_ellipsoid(p, half)`, `sdf_round_box(p, half, r)`, `sdf_torus(p, major, minor)` | With the middle at 0. `half` are half lengths, a box's with its round edges in them; a torus lies flat |
| `sdf_cylinder(p, a, b, r)`, `sdf_capsule(p, a, b, r)` | From `a` to `b`; a capsule has round ends beyond them |
| `sdf_lathe(p, SIDE)` | Turned about the upright axis, from half of its outline. Bases, vases, lamps, pillars, bells |
| `low(d, e)`, `high(d, e)`, `high(d, -e)` | Both; only where both are; `d` without `e`. With a sharp edge |
| `sdf_smin_cubic(d, e, k)`, `sdf_smax_cubic(d, e, k)`, `sdf_smax_cubic(d, -e, k)` | The same three, melted together over `k` metres |
| `d - 0.01`, `d + 0.01`, `sdf_onion(d, 0.01)` | A centimetre fatter and rounder; thinner; a hollow shell 2 cm thick |
| `turned(p, angle)`, `ring(p, 12.0)`, `sdf_repeat(p, at3(0.2, 0.0, 0.0))` | Turned about the upright axis, in radians; 12 in a ring, make the one at +x; without end every 0.2 m along x. Both halves alike: `at3(p.x.abs(), p.y, p.z)` |
| `Noise { seed: 3 }.perlin3(x, y, z).value` | From about -0.7 to 0.7. `p.x * 30.0` makes patches of about 3 cm |
| `layers(p.mul(4.0), 3u32, 4u32)` | Noise in 4 layers, from about -0.6 to 0.6, its largest patches 25 cm: stains, worn and weathered stone, clouds of colour. The 3 is its seed |
| `cells(p.mul(48.0), 3u32)` | How far to the nearest of many points strewn about 2 cm apart, 0 to about 1. `ramp(0.3, 0.1, ..)` of it makes pits and pebbles |
| `sdf_flakes(p.mul(8.0), 4u32, 0.3, 0.0)` | Broken stone: flat pieces at angles, about -0.5 to 0.5 in height; times 0.02 it breaks 1 cm deep |
| `ramp(from, to, x)`, `held(x, low, high)`, `mix(a, b, t)`, `blend(colour, colour, t)` | 0 to 1, softly; kept within; between two numbers; between two colours |

A lathe's outline is straight between two points: a bow that is seen from near wants six or more. Helpers of your own are `priv fn` beside it, constants `priv const NAME: TYPE = ..`. Every file in `models/` sees the others, so a stone that is painted once can be used by all of them. So each name can be there only once. Of the words with an `@` only `@derive` and `@inline` are allowed there, and `namespace` stands only as `namespace models` above everything but comments; both also go for comments.

## How to work

1. **The outline first.** Only `body`, one colour, `--draft`. Look at the black outlines at the foot of the sheet: does one know the thing from them alone?
2. **Then the middle sizes:** rims, panels, folds, a broken corner. What is larger than a centimetre belongs to `body`, everything finer to `dist`.
3. **Then the skin.** The list of a good surface is in [looks.md](looks.md), part 2: large patches, dirt where `at.open` is low, bare edges where `at.edge` is high, streaks, roughness that changes.
4. **Whole:** `orc make NAME --triangles 6000`, then draw it in the game and look at it there, beside the others and in the game's light.
5. A line in `CREDITS.md` for the new file, and `.model("NAME.glb")` in `about` (or name it in `fn figures() -> Vec<str> { ["NAME.glb"] }`, create it with `kit.actor(..)`, step it, and draw it with `p.actor(..)`; see `kit/README.md`, "Figures").

How many triangles: 1,000 for a thing in the hand, 3,000 for a lamp or an urn, 9,000 for a pillar one stands before, 12,000 to 25,000 for a figure or a carved wall. Pictures of 1024 weigh about 0.4 to 0.9 MB, most of it the relief: grain and noise in `dist` finer than two points of the picture cost weight and don't show. What stands there often is one model drawn often: three pillars, one of them broken, turned and stretched a little, make a hall of fourteen.

Messages and what they mean:
- *its body reaches the side +x of its room*: make the room larger there.
- *there is nothing*: `body` is nowhere below 0, or thinner than its grain.
- *its surface falls into .. pieces*: too many crumbs, holes or loose bits for its picture. Bring them from `body` into `dist`, or take a larger `--size`.
- *orc make didn't make it*: `assets/NAME.glb` is from elsewhere, and `orc make` writes only over its own. Give the shape another name.
- *open edges*: `body` says far more than the true distance; multiply it by 0.6.

**A relief on a flat wall** is the shortest way to a carved panel: a function `out(x, y)` that says how many metres the stone stands out there, and `carve.high((p.z - out(p.x, p.y)) * 0.6, -0.1 - p.z)` with the sides cut off by `high`. Nobody sees its back: `finer` 0.06 there leaves the picture to its front.

**Pieces that stand side by side,** such as walls and floors: give every one the same depth at its rim, and no joint of its stones closer to the rim than 5 cm, or two joints meet and make a dark band. Let every noise fade out there, `* carve.ramp(0.0, 0.05, edge)` with `edge` the distance to the rim. Draw them in two or three tints, `color` on the thing, and turned where they can be, so that nobody sees the repeat.

## A figure

A shape with joints becomes a figure that the kit poses: one skin over a skeleton, all in one file. That is for guards in armour, beings of stone or metal, animals without fur (such as a viper), and machines; a bare face, skin and fur come out as a doll's, as [looks.md](looks.md) says in part 2.

```blood part
    fn names(f: Self) -> str { "hips chest arm.L" }
    fn bones(f: Self) -> Vec<carve.Bone> { [
        carve.Bone { up: -1, at: (0.0, 0.9, 0.0), a: (0.0, 0.8, 0.0), b: (0.0, 1.0, 0.0), r: 0.18 },
        carve.Bone { up: 0, at: (0.0, 1.1, 0.0), a: (0.0, 1.1, 0.0), b: (0.0, 1.45, 0.0), r: 0.20 },
        carve.Bone { up: 1, at: (0.2, 1.4, 0.0), a: (0.25, 1.4, 0.0), b: (0.7, 1.4, 0.0), r: 0.07 },
    ] }
```

`up` is the number of the joint it hangs on, `at` its turning point, and the stick from `a` to `b` with the radius `r` is the part of the body that goes with it. **A figure looks to +z**, as files of figures do, and so its left is at +x. Carve it standing as it stands most of the time, with the arms a little away from the body, and give arms and legs a `zone` of their own.

### A figure that walks

Whatever walks needs neither bones nor names: say where the lines through its body run and how fast it goes, and `orc` makes the skeleton and the steps. A foot that stands on the ground stays there, the body goes over it, and arms, neck and tail follow. `orc make` and `orc model` check how the finished clips move (a foot or hand that slides or slips, a foot that hangs or goes into the ground, skin stretched, squeezed, folded or too coarse, a jump or jolt where a round begins anew, an arm that turns over at once, a hand wrung further than people can, an arm that swings along with the leg of its side) and name each fault as a `LOOK` hint with clip, joint, second and amount.

```blood figure
    fn figure(f: Self) -> Option<carve.Figure> { .Some(carve.Figure {
        lines: [
            carve.Line { name: "back", does: .Back, points: [(0.0, 0.86, 0.0), (0.0, 1.02, 0.0), (0.0, 1.20, 0.0)], thick: 0.13 },
            carve.Line { name: "neck", does: .Neck, points: [(0.0, 1.30, 0.0), (0.0, 1.38, 0.0), (0.0, 1.55, 0.0)], thick: 0.08 },
            carve.Line { name: "arm", does: .Arm, points: [(0.20, 1.24, 0.0), (0.22, 0.98, -0.02), (0.23, 0.76, 0.02)], thick: 0.05, both: true },
            carve.Line { name: "leg", does: .Leg, points: [(0.10, 0.82, 0.0), (0.10, 0.44, 0.02), (0.10, 0.08, -0.03), (0.10, 0.03, 0.10)], thick: 0.06, both: true },
        ]
        moves: [.Go("Walk", .Walk, 1.2), .Go("Run", .Trot, 3.0)]
    }) }
```

- **A line goes from joint to joint** through the middle of the body as you carved it, `thick` is the body's radius there, and `both` makes the same on the other side. Put its points where the joints are: a knee, elbow or wrist bends to the side to which it is already bent a little. Carve elbows and wrists slightly bent at rest, or forelegs stay stiff.
- **Carve the soles down to the ground,** heel and ball: a foot comes down on its heel, and one that is carved higher hangs in the air there.
- **Carve it with its limbs apart:** the arms a hand's breadth away from the body, tail and legs free of each other. `orc` puts the arms down at its side for you. Where a hand touches the hip in the shape, they are one piece of skin, and the hand pulls the hip along as soon as it moves. The same with a beast's elbows under its chest: leave room between them, and look from below at the longest step.
- `.Back` from the hips to the chest, lying for a beast and standing for what goes upright (in a gait the back bows by itself and cannot be turned, for the legs hang on it — turn it only in an `.Act`). `.Neck` from the chest over the joint of the head to the end of the head. `.Arm` shoulder, elbow, wrist, and the end of the hand if it has one. `.Leg` hip, knee, heel, ball of the foot; for a paw hip, knee, heel and paw; for a hoof or a peg three points are enough. `.Follow` a tail or chain, from its root to its tip (many joints in a tail follow alike). `.Stiff` goes along with what it hangs on, and **its first point is the pivot it turns about**.
- **Rigid parts that touch need zones of their own:** give each rigid part a number of its own in `zone(f, p)` and the same `zone` on its `Line` (such as `zone: 3`). Otherwise a moving part takes skin of its neighbour along (a jib pulling the cab, or a fang pulling the jaw). Carve them a little into each other, so that no gap shows where one turns.
- A line hangs on the nearest joint of the back. If it is another one, name that: `on: "neck"` for an ear, `on: "jib"` for a chain.
- `.Go(name, gait, speed)`: `.Walk` or `.Trot`, on two legs a run, and how many metres a second. `orc make` tells the line for the game, such as `g.strider.stride("Walk", 0.79, 1.07, 0.0)`: with it the steps keep up with the ground that the actor covers, `kit/README.md`, "Figures". Far from the speed it was made for it looks like slow motion, so write another `.Go` for that; one that its legs can't do is refused with a word on what they can.
- **People walk and run by themselves:** on two legs with an upright back the hips turn with the step, the chest follows a quarter of a round later, running turns the shoulders much further, and the head looks ahead. An arm that carries nothing swings against the leg of its side, bends at the elbow and brings the hand in before the body. So write `.Go` first and look at it from ahead and from the side before you add anything: a `.Turn` of chest, hips or arms in `.GoWith` comes on top of all that. Name both arms as `.Arm` lines, also under a cloak or armour, or they hang stiff.
- The joints are called `hips`, `back.1`, `chest`, `neck.1`, `head`, and for limbs `leg.L.upper`, `.lower`, `.heel`, `.foot` and `arm.L.upper`, `.lower`, `.hand`. `pose`, below, adds to what they do, such as a head that turns.

### More legs, a gallop, and none at all

- **Six and eight legs:** one `.Leg` line with `both: true` for each pair, in any order: `orc` sees by their place which is the front one. `.Walk` moves them one after the other, `.Trot` three and three, or four and four.
- **`.Gallop`** is for four legs: the hind pair, then the front pair, and a leap between, as in `.Go("Gallop", .Gallop, 4.0)`. Two legs, and six or more, run with `.Trot`.
- **`.Swim`: a wave runs through the line**, which has 3 to 24 points. Along z it goes sideways, for a snake or a fish: `carve.Line { name: "body", does: .Swim, points: [..], thick: 0.05 }`, with ten points or more for a long body. Along x it beats up and down: a wing is a line from the shoulder to its tip with `both: true`, and hangs on the back. A line that stands or hangs upright is no `.Swim` but a `.Follow`.
- With legs, `.Go` always walks and wings only stir: a bird that is to fly by `.Go` has its legs as `.Stiff` lines, or none.
- A figure without legs goes by its waves: `.Go("Slither", .Walk, 0.9)` takes a snake along its own track, and its belly doesn't slide sideways. `.Trot` makes its waves steeper, and wings beat faster. `.Rest` keeps it where it lies.
- It gets the line for the game as well, `g.snake.stride("Slither", ..)`. That counts only the ground covered: a bird that hovers or climbs straight up stands still for it, and so do its wings. There use `g.bird.play("Fly")`.
- `orc make` can't see whether something without feet sinks into the ground: look at its sheet.

### Blows, leaps, and things that open

`.Rest("Idle")` stands and breathes. `.Act(name, seconds, keys)` goes from pose to pose, once, in at most 30 seconds. A key says at which second it is reached and what is different then; what it doesn't name stays as it was, and a foot stays on its print.

```blood acts
        moves: [.Rest("Idle"), .Go("Walk", .Walk, 1.2),
            .Act("Strike", 0.9, [
                carve.Key { at: 0.35, does: [.Put("arm.R", (-0.10, 1.45, 0.05)), .Turn("chest", -6.0, -25.0, 0.0), .Body(0.0, -0.05, -0.06)] },
                carve.Key { at: 0.48, does: [.Put("arm.R", (0.04, 0.95, 0.40)), .Turn("chest", 14.0, 22.0, 0.0), .Put("leg.L", (0.10, 0.03, 0.40)), .Body(0.0, -0.10, 0.16)], comes: .Hard },
                carve.Key { at: 0.90, does: [.Stand] },
            ])]
```

- `.Turn(joint, x, y, z)`: degrees from how it stands or hangs: x tips it ahead, y turns it to its left, z tips it to its right. All around is 360. With more than one number it turns about z first, then y, then x; where that gets hard to see, take two joints.
- `.Curl(line, x, y, z)` shares its angle out over **all** joints of a `.Follow`, `.Swim`, or `.Stiff` line with more than one joint, for a tail or a snake that rolls up (not `.Back`, `.Neck`, `.Leg`, or `.Arm`, and not a line that hangs straight down). A `.Turn` after `.Curl` in the same key takes the place of one joint's share. To curl only part of a line, set `.Turn` in a loop instead.
- **Keeping the base of a coiling neck still:** `.Turn` counts from the joint before it, so curling the grounded part of a snake shifts where the front rises. Sum the shift of those joints in one loop and move `.Body` against that sum in each key:

```blood coil
// Joints 1..14 curl flat on the ground by `arc` degrees each (spacing 0.13 m); .Body cancels the shift so joint 14 stays put.
let (x, z) = (0.0f32, 0.0f32)
for i in 1..14u64 {
    let angle = (i.to_f32() - 14.18) * arc * 0.017453293
    x -= 0.13 * angle.sin()
    z += 0.13 * (1.0 - angle.cos())
    turns.push(.Turn("spine.$i", 0.0, if i == 1 { -13.18 * arc } else { arc }, 0.0))
}
turns.push(.Body(x, 0.0, z))
```

- `.Put(limb, place)`: a wrist or the ball of a foot at a place, measured as in `lines`. `.Hold(limb, joint, place)`: a wrist beside a joint, and it goes along with it, such as the second hand on a haft: `.Hold("arm.L", "arm.R.hand", (0.0, 0.0, 0.2))`. `.Free(limb)`: neither any more.
- `.Body(x, y, z)` moves the hips, `.Crouch(0.6)` and `.Sit` lower them, `.Leap(0.5)` is the highest moment of a leap, and the first key without `.Leap` brings it down. It draws the feet up by itself; one that the same key `.Put`s goes exactly there and up with the leap, so a pounce can stretch (put the paws one after the other at three keys of a leap). `.Lean("front.R", -40.0)` folds the last piece of a leg back over the paw, and `.Turn("front.R.foot", x, ..)` pitches the paw. `.Stand`: all as at the begin.
- `comes` says how a key is reached: `.Soft`, `.Hard` for a blow, `.Over` a little too far and back, `.Even` for a wheel, `.Through` for a key that is passed without a stop. After any other one it stands still for a moment, and a blow of such keys looks like poses.
- **A blow with two hands:** the weapon is a line that does `.Stiff` and hangs on the back, both hands `.Hold` it, and only the weapon and the body are moved: `.Turn("haft", ..)` swings it, and `.Hold("haft", "chest", (0.0, 0.36, 0.16))` lifts it over the head, the next key brings it down before the knees. A hand slides along the shaft when the next key holds the same joint at another place: near the head for the lift, beside the lower hand for the hit. The shoulders go along with the hands by themselves; `.Elbow("arm.R", (-0.8, -0.5, 0.0))` says to where an elbow points, as seen from the chest, and stays until `.Free`. `.Late("chest", 0.05)` lets that joint's turns come so much later all through the act: so hips, chest and weapon start one after the other from the same keys, and the last key has to leave that time. The lift is slow and `.Through`, the hit `.Hard`, and after it one key in which arms and body give way under the weight. Arms are long only at the hit: before it the hands stay nearer than nine tenths of the arm.
- **Weight in a blow:** people strike from the ground up, the hips first, then the chest, the arms last. `.Whip(0.025)` in the key where the blow is lifted does that until another key says otherwise: what the hands hold stays where and when its keys say, and the body goes ahead under it. Take it back with `.Whip(0.0)` in the key of the hit. For a heavy weapon 0.02 to 0.03 seconds, at most 0.1: with more the head dives, and an arm may get too short, which is refused with words. A bare hand goes ahead as well and hits by that much before its key, so set the damage by what you see. Leave it out of a blow that is lifted over the head: there it brings the shoulders under the hands, and the arms crowd the face. In such a blow turn hips and chest ahead with keys of their own, as [the engine's example warrior](https://github.com/TheOrcDev/orc-blood/blob/main/carve/example/models/warrior.blood) does. For every blow: at the hit the arms reach ahead, away from the ribs, a second hand slides down the shaft until just before it, and the body goes on sinking after it. Few keys help more than many: lift, hit, give way, back.
- **Hands and elbows:** a hand that is turned about its forearm takes the forearm along by half, as people's do. They get to some 80 to 90 degrees either way: a grip that needs more wants another place for the elbow, `.Elbow`, not more turn of the hand.
- **Who carries something carries it always:** at rest and in a gait only arms `.Hold` something, so carve a weapon where it is carried. `.GoWith("Walk", .Walk, 1.2, [..])` and `.RestWith("Idle", [..])` take `.Turn`, `.Hold` and `.Elbow` that stay so all the while: first `.Hold("arm.R", "chest", ..)`, then the other hand on it. For a snake with folding fangs, `.GoWith("Creep", .Walk, 1.06, [.Turn("fangs", 76.0, 0.0, 0.0)])` keeps the fangs folded back while creeping, and the game moves the body at that speed. A heavy weapon is livelier the other way round: a line of its own before the chest, `.Swing("axe", (3.0, 0.0, 6.0), 2, 0.1)` lets it heave twice in a round, by so many degrees and a tenth of a swing late, and both hands `.Hold` it.
- **What is held can be let go:** a line that does `.Stiff` is held and put like a hand, by its first point: `.Hold("axe", "arm.R.hand", (0.0, 0.0, 0.0))`, and in a later key `.Put("axe", (0.6, 0.02, 0.3))` for the ground, where it stays.
- A thing without legs is lines that do `.Stiff` (with separate `zone` numbers), and an `.Act` with `.Turn`: a door, a crane, a wheel.
- `.Follow` comes after by itself. What hangs straight down is a chain or a rope and swings by its weight, a metre of it back and forth in two seconds: after braking a crane or boom, leave enough time in the act for it to swing out and come to rest. Anything else is held as you carved it, like a tail.
- A fall is an act whose last key lies on the ground.
- A four-legged figure sits when `.Body` lowers the hips, `.Turn` tips the back up and the head back down; the feet keep their prints by themselves. For a pounce it sinks first, reaches ahead with `.Put` at the top of the leap, and gives at the knees as it lands. In the game it goes ahead only from takeoff to landing.
- Painted eyes and short fur: paint eyes smoothly rather than carving eyelids inside the head; for short fur carve tufts into `body` where the outline shows them and paint short streaks in `paint` and `dist` (no shells, no hair).

### A file with a skeleton of its own: orc move

A `.glb` that already has a skeleton (such as a person made elsewhere) gets its movements from the same `figure` function, in `impl carve.Moves` instead of `Shape`, with `joints` from the file in place of `points`. Keep the downloaded original outside `assets/` — for example `art/source/Fox.glb`, separate from the generated `assets/fox.glb`. Run `orc model art/source/Fox.glb` first to see its joint names and compare its reported height (in the file's own units) against expected metres (`kit.actor`'s `tall` only sizes playback; `orc move` needs a metre-scale source before writing gaits or raising `.Go` speed), then write `models/NAME.blood` and run `orc move fox --onto art/source/Fox.glb`. Separate example with `NAME` = `hero` (`orc move hero --onto art/source/Hero.glb`):

```blood move
namespace models
@derive(Copy)
pub struct Hero {}
impl carve.Moves for Hero {
    fn figure(f: Self) -> Option<carve.Figure> { .Some(carve.Figure {
        lines: [
            carve.Line { name: "back", does: .Back, joints: ["Hips", "Spine", "Chest"] },
            carve.Line { name: "neck", does: .Neck, joints: ["Neck", "Head"] },
            carve.Line { name: "arm.L", does: .Arm, joints: ["LeftArm", "LeftForeArm", "LeftHand"] },
            carve.Line { name: "arm.R", does: .Arm, joints: ["RightArm", "RightForeArm", "RightHand"] },
            carve.Line { name: "leg.L", does: .Leg, joints: ["LeftUpLeg", "LeftLeg", "LeftFoot", "LeftToeBase"] },
            carve.Line { name: "leg.R", does: .Leg, joints: ["RightUpLeg", "RightLeg", "RightFoot", "RightToeBase"] },
        ],
        moves: [.Rest("Idle"), .Go("Walk", .Walk, 1.3)],
    }) }
}
```

- List the left and right sides as two lines with their real joint names from the file (not `both: true`). `.Turn`, `.Hold` and `pose` use those joint names too; `.Put`, `.Hold` and `.Free` name the limb by its line's `name` (`"arm.R"`, `"leg.L"`). For a four-legged figure whose skeleton has shoulder blade joints, name one on each front `.Leg` line with `blade: "FLBlade"`: the joint that the leg's first one hangs on in the file, and that hangs on the back itself. On an `.Arm` line `blade` names the collarbone, such as `blade: "LeftShoulder"`: it goes along when the hand reaches ahead or up, and without it the shoulder stays where it is.
- `.Swim` lines work in `orc move` too, with at least two joints (2 to 23 joints; `orc move` adds the tip beyond the last joint). As in `orc make`, a `.Swim` line runs along `z` or along `x`: one that stands upright is refused (use `.Follow` for what hangs down).
- `orc move` reads `FILE.glb` once itself, checks its bounds and tree, writes only `assets/NAME.glb` (never over `FILE.glb`), keeps the file's own animations (replacing any of the same name and saying so), keeps what `asset` says of copyright, author and licence (`copyright`, `extras`, `extensions`), tells the `stride` line for the game also for figures with no feet, and runs `orc model` with the movement checks on the new file. Name the finished figure in `fn figures() -> Vec<str>`, create it with `kit.actor(..)`, step it, and draw it with `p.actor(..)` (`kit/README.md`, "Figures") — `.model(..)` leaves it standing stiff.
- The file has to be in metres and to look to +z, as it stands in the scene: an armature scaled by 0.01 is all right. Compare the height `orc model` reports (in the file's own units) against expected metres before increasing `.Go` speed: a wrong scale can make `orc move` reject a speed meant for metres. One that is stretched unevenly above its joints, 1.15, 1, 1.15 for example, is refused, for its feet would slide: apply the scale in the program that made it. Affine node matrices (such as a uniform Z-up rotation) are converted to translation, rotation and scale before animating; a matrix combined with translation/rotation/scale, slant/shear, perspective, singular/tiny or invalid values is refused.
- It runs `models/` with the same limits as `orc make`: no files, programs or network, and no names from `FILE.glb` ever enter program text. Still, don't call it in a game you don't trust.

### Movements by hand

How anything else moves stands in the same file. `clips` names the movements and says how long each takes, and `pose` says where a joint is at a moment of one, with `t` from 0 at its begin to 1 at its end. `turn` is degrees from how it was carved, about the joint's own x, y and z: x leans it ahead, y turns it to its left, z tips it to its right. `by` is metres from its place, mostly only for the hips. What `pose` says nothing of stays as it was carved.

```blood moves
    fn clips(f: Self) -> Vec<carve.Clip> { [carve.Clip { name: "Idle", seconds: 3.0 }, carve.Clip { name: "Wave", seconds: 1.2 }] }
    fn pose(f: Self, clip: str, joint: str, t: f32) -> carve.Pose {
        let wave = (t * 6.2831855).sin()
        if clip == "Idle" {
            if joint == "chest" { return carve.Pose { turn: carve.at3(1.5 * wave, 0.0, 0.0) } }
            if joint == "hips" { return carve.Pose { by: carve.at3(0.0, 0.004 * wave, 0.0) } }
        }
        if clip == "Wave" && joint == "arm.L" { return carve.Pose { turn: carve.at3(0.0, 0.0, 60.0 + 20.0 * wave) } }
        carve.Pose {}
    }
```

`orc make` tells for each clip which joints it moves. If one is missing there, its name is written differently in `pose` than in `names`.

A clip that goes round and round has to end as it began. `orc make` draws a second sheet with every clip at 12 moments: look at the feet. In the game it is an actor, see `kit/README.md`, "Figures".
