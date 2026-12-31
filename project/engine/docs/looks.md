# Looks: from a game that plays to one that looks finished

Read this when the game can be won and lost, before you make its models. It comes from one garden court. Its first version, all shapes from code, was sent back as a beginner's work. The second has the same rules and nearly the same cameras, and was approved. In a blind comparison, taking the baked surfaces away cost more than any other change: 2 to 3 points of 10.

**What gives a beginner's work away,** the worst first:
1. Smooth, even surfaces: stone, metal and cloth all look like the same plastic.
2. Bare balls, boxes, cylinders and cones, or things put together from them.
3. A clean floor, and things that stand on it without a trace of dirt, grass or rubble.
4. The same piece many times, without a difference.
5. Bright lines and flat rings as signs everywhere, and a dark panel over half the picture. One ring where a heavy blow is about to land is right.
6. Haze that turns everything into one pale colour.

## 1. Few things, but well made
Write a list of what fills the picture most and longest: what the player steers, what stands against them, the ground, and the two or three largest things around. These three to five get nearly all the work. Everything else is small, far away, or left out. Twenty kinds of things with a little work each look worse than five good ones. If you were asked for plenty, build the most important part of it well, and say what you left out.

**One sample first.** Bring one single thing to the full level, look at it as section 6 says, and only then make the others in the same way. The first court had 56 shapes made in one go, and none was looked at alone.

- **Size in the picture.** What the player steers takes about a sixth to a quarter of the picture's height, and the great opponent about half. With `kit.follow` as it comes (5.5 m away, lens 50) 1.5 m is a little over a quarter, from 9 m away a little over a sixth. If it is smaller, nobody sees the work you put into it: bring the camera nearer.
- **Three sizes of shape in each thing:** one large outline that is known at once as a black shape, a few middle parts, and small marks only in some places. `orc model` draws the outline.
- **Real proportions, broken edges.** Nothing is quite straight, quite round or quite upright.

| What | Triangles | Pictures |
|---|---|---|
| What the player steers, all parts together | up to 15,000 | 1024 for large parts, 512 for small ones |
| A great opponent, all parts together | up to 50,000 | 1024 |
| The ground of the scene, one large building | 6,000 to 8,000 | 1024 |
| The same building far away, as a file of its own | 1,000 | 512 |
| A thing beside the way | 1,000 to 3,000 | 512, or 1024 if one stands close to it |
| What stands there a hundred times | 300 | 512 |

Nearly all the weight of a model is its pictures: with 1024 about 0.4 to 0.9 MB from `orc make`, and about 1.3 MB from other tools. Stay below 20 MB for the whole game, for people wait while it loads. On the graphics card every picture is unpacked with all its smaller sizes: a 1024 x 1024 picture takes about 5.6 MB and a 2048 x 2048 picture takes about 22.4 MB regardless of how small the file is on disk, and a material usually has three of them (colour, relief and roughness/metal). That court has 33 models with 106,000 triangles, no picture above 1024, and 21 MB; with larger pictures it was 60. What repeats inside a thing is a small model drawn many times: a balustrade as one mesh weighed 2.7 MB, its frame and one baluster drawn 51 times 1.8 MB. That saves loading, not triangles in the picture.

## 2. Sculpt and bake
Shapes from code (`kit.Mesh`) can't carry pictures. What one looks at most becomes a file with baked ones, and `orc doctor` decides how:

- **It finds clang 16 or newer: `orc make`, for every model of the game.** Go by [models.md](models.md), and come back here for the list of a good surface and for an opponent in parts.
- **It finds none: `engine/art/sculpt.mjs`, for every model of the game,** by the steps below. It is good enough for a finished game. Don't install clang without asking your person.

Take one of the two and stay with it, or the models look as if they came from different hands.

### With Node only: sculpt.mjs
`engine/art/sculpt.mjs` makes shapes from formulas and bakes colour, relief, roughness, metal and dirt into pictures inside one `.glb`. It needs only Node and takes seconds. The court's own models were made with a larger tool, Bloodshot: sculpted with very many triangles, reduced, and the fine shape baked into the pictures. You don't need it, not even for a golem or a robot. Here all fine shape has to come from `look`, above all from `h`, so compare, and don't take the first try. `engine/art/milestone.mjs` is a whole example: `node engine/art/milestone.mjs`, then `orc model assets/milestone.glb`. Delete that file again if your game doesn't use it.

1. Write `art/NAME.mjs` in your game and take what you need from `'../engine/art/sculpt.mjs'`.
2. Shapes are functions of `u` and `v` from 0 to 1: `loft` along a line, `lathe`, `ball`, or your own. Metres, +y up, front to -z.
   - A `lathe` and shapes of your own need a point inside them, `shape.middle = () => [x, y, z]`, or they come out inside out.
   - The rows of a `loft` need some way between them: two in the same place fold it over.
3. `const m = new Model('NAME')`, `const s = m.skin('NAME', 1024)`, then `s.sheet(shape, [across, along], [texels, texels], look)` for each part. `look(u, v, p, n)` says what the place `p` with the normal `n` is like: `c` colour as three numbers from 0 to 1 (`hex(0xB9AE98)` makes them), `r` roughness, `m` metal, `h` relief in metres, `o` how open. All parts together have to fit into the picture; if they don't, it says so.
4. `m.save(process.cwd())`, run from the game's folder, writes `assets/NAME.glb`. Name it in `about` with `.model("NAME.glb")`, and give it a line in `CREDITS.md`.
5. What moves by itself, such as a wheel, a door or a lever, is a file of its own with its turning point in the origin. Before you make a thing of several parts, write a table: each part's origin, how far it reaches in x, y and z, and what it joins. Otherwise parts float or face the wrong way. `orc model` tells the measures.

### A good surface

A model can bring its own relief in a normal map. Once a map wider than one pixel has loaded, solid models and figures can skip working out the grain. A colour picture alone keeps it.
**It has all of these,** each as one line in `look`, or with `orc make` in `paint` and, what is relief, in `dist`:
- Large patches of a lighter and a darker tone, half a metre wide, so that no two sides are alike.
- Dark in hollows, joints and cracks; paler or bare where edges are rubbed.
- What weather does: streaks below ledges, moss and dust on what looks up (`n[1]`), dirt at the foot.
- Fine grain, a few millimetres, in relief and in roughness.
- Roughness that changes: rubbed places shine, dirt doesn't.

Write each material once, as a function of `p` and `n`, in one file beside your models, and use it in all of them. Three or four materials for the whole game hold it together. Two models from different hands beside each other look wrong, even when each is good; a `color` on the thing tints one towards the other.

`kit.Mesh` and boxes stay for small parts and for what is far away. Give them a `stuff`, never only a colour:
- `.Limestone` for pale stone, and with `old: true` on the thing it has stood outside for long: rain streaks, lichen, moss on top. Give the clean colour as a number, and bring models that came out browner or greyer together with the `color` on the thing (0xFFEFD6, 0xD6CBB6). `.Limestone` and `.Leaves` are real pictures that the engine brings; `seed: 1`, `seed: 2` and so on let equal things look different.
- Old brass: `color` 0xA57F45, `rough` 0.5, `metal` 1, `.Metal`. Bright, smooth brass everywhere looks like plastic.
- An own shape can have a colour in each corner, `m.painted(..)`: darker below and in corners, paler on top.

### An opponent of stone or metal, in parts that move
**Golems, statues that wake, robots and other machines can be made with either tool:** with `orc make` (`fn figure` in [models.md](models.md)) as one animated figure with a skeleton (armoured guards, machines, and animals without fur such as a viper), or with either tool as stiff parts that hang on each other without a skeleton. **Bare faces, exposed skin and fur can't** — people and furry animals come out as dolls. For those take a file with a skeleton that you may use ("Figures" in `engine/kit/README.md`, animated with `orc move NAME --onto FILE.glb` if needed), or keep them covered with helmet, hood and armour, and tell your person that this is the part to improve.

1. **The table first.** Our stone giant is drawn 6 m tall and shown at 0.55 of that: 15 files, 28,600 triangles and 10.6 MB in all. A judge who didn't know how it was made gave 8 of 10 for its looks; its shoulders and steps, the weak points then, are mended below. x, y, z is where each part turns, in the whole figure; that place is the origin of its file.

| Part | Turns at x, y, z | Hangs on | Picture |
|---|---|---|---|
| hips | 0, 2.10, 0 | the ground | 512 |
| chest with belly | 0, 2.62, 0.05 | hips | 1024 |
| head | 0, 4.72, -0.45 | chest | 512 |
| shoulder stone, upper arm: two parts, right and left | ±1.98, 4.40, 0 | chest | 512 |
| forearm with fist | ±2.34, 3.00, 0 | upper arm | 1024 |
| thigh | ±0.72, 2.00, 0 | hips | 512 |
| shin | ±0.86, 1.12, 0 | thigh | 512 |
| foot | ±0.92, 0.40, 0 | shin | 512 |

2. **Think of the whole figure in its own metres,** and give each shape to a part. A part's file has its places less its turning point, but its surface is worked out from the place in the whole figure, so that cracks, rain and dust run on from part to part. With `sculpt.mjs` that is one `art/NAME.mjs` for all parts. With `orc make` every part is a shape in `models/`: `body`, `dist` and `paint` first add the turning point to the place, and one more file there has the stone that all of them use.
3. **Each joint has something inside** that looks right from every side: glowing slag, a ball of old metal, cables. Without it one sees a gap as soon as the joint bends.
4. **A large shoulder stone is a part of its own** and tips only a little, 20 degrees while the arm goes up by 145. On the arm it hangs upside down as soon as the arm goes up.
5. **Feet that stand, stand still.** Metres walked move the legs, never the time. While a foot stands, its leg swings evenly, as the ground goes by, and only the way back is soft; with a sine both ways it slides. The hips are as high as the leg that reaches down furthest. Turn thigh, shin and foot against the ground, and the foot stays flat:

```blood
@derive(Copy)
struct Joint { at: kit.Vec3, turn: kit.Turn, size: f32 }
/// The next part: `off` in the metres of the figure, from one turning point to the next.
fn Joint.next(j: Joint, off: kit.Vec3) -> Joint { Joint { at: j.at.plus(j.turn.apply(off.times(j.size))), ..j } }
fn Joint.draw(j: Joint, mut p: kit.Picture, model: u32) { p.add(kit.Thing { shape: .Model(model), at: j.at, turn: j.turn, size: kit.vec3(j.size, j.size, j.size) }) }

/// 1 is ahead, -1 behind: evenly while the foot stands, softly on the way back.
fn swing(phase: f32) -> f32 {
    let t = std.f32.rem_euclid(phase - std.f32.PI * 0.5, std.f32.TAU)
    if t < std.f32.PI { 1.0 - 2.0 * t / std.f32.PI } else { -(t - std.f32.PI).cos() }
}
/// `walked`: metres so far; 0.6 m is one step here, the way of the ankle from 1 to -1. Models: 0 hips, then thigh, shin and foot, right and left.
fn legs(mut p: kit.Picture, at: kit.Vec3, yaw: f32, walked: f32) -> Joint {
    let facing = kit.turn_about(kit.UP, yaw)
    let bends: Vec<(f32, f32)> = []
    let high: f32 = 0.0
    for side in [0.0f32, 1.0] {
        let phase = (walked / 0.6 + side) * std.f32.PI
        let lift = phase.cos().max(0.0)
        let (thigh, shin) = (0.30 + 0.42 * swing(phase) + 0.36 * lift, -0.26 + 0.30 * swing(phase) - 0.70 * lift)
        bends.push((thigh, shin))
        high = high.max(0.88 * thigh.cos() + 0.72 * shin.cos() + 0.40)
    }
    let hips = Joint { at, turn: facing, size: 0.55 }.next(kit.vec3(0.0, high + 0.10, 0.0))
    hips.draw(mut p, 0)
    for n in 0..2u32 {
        let (s, (thigh, shin)) = (if n == 0 { 1.0f32 } else { -1.0 }, bends[n.to_u64()])
        let up = Joint { turn: kit.turn_about(kit.RIGHT, thigh).then(facing), ..hips.next(kit.vec3(s * 0.72, -0.10, 0.0)) }
        let low = Joint { turn: kit.turn_about(kit.RIGHT, shin).then(facing), ..up.next(kit.vec3(s * 0.14, -0.88, 0.0)) }
        let foot = Joint { turn: facing, ..low.next(kit.vec3(s * 0.06, -0.72, 0.0)) }
        up.draw(mut p, 1 + n * 3)
        low.draw(mut p, 2 + n * 3)
        foot.draw(mut p, 3 + n * 3)
    }
    hips
}
```

6. **Heavy is slow, and then sudden:** 0.8 seconds for the arms to go up, a seventh of a second for the blow, 0.6 seconds on the ground, half a second to straighten up. The whole back bends into the blow, hips and chest; arms alone don't reach the ground. Dust under every foot that comes down, smoke and light where the fists land, and `g.hit.lands(1.0)` in that step: all stands still for a moment and the camera shakes (`kit.Impact`, "Hits that are felt" in `engine/kit/README.md`). For the light behind a blade, give `p.sweep` the same joint as `p.held` and both ends of the edge. Look at a quick swing from the side.
7. **Say where it lands.** While the arms go up, a sharp red ring on the floor, `p.ring(..)`, is as wide as the blow reaches, and a second one runs out to it. A soft glow alone was overlooked on a sunny floor. That ring is a sign for what is coming; once it has landed, it is gone, and dust and light take over (section 5). From the middle of the raise on it no longer turns after the player.
8. The rules know only where it is, where it looks, and what it does since how many steps. Angles are only for the picture.

Look at it as a strip from the side, walking and striking: `orc see PLAY --strip 12 --at 3s --for 2s --from 6,1.9,1.2 --to 0,1.4,0.9`.

## 3. The ground, and where things meet it
- **A floor is one model with its real layout,** not loose slabs: those don't fit, and each file brings its own picture. Joints 2 to 5 cm wide and uneven, the earth in them 3 cm lower. Moss grows from the joints outwards, never as blots in the middle of a slab. Tufts of grass 4 to 24 cm high stand in the joints, more towards the edge and none in the middle. Some slabs are cracked.
- Where a wall, a rock or a post meets the ground, put something small: grass, leaves, chips, a dark rim of earth. No seam stays bare.
- What is there more than once gets another turn, another size (0.85 to 1.15) and a slightly different `color`. A few are broken. Choose the variant by the place, never by the time, or it changes before one's eyes.
- **Plants are leaves, not green boxes.** Make a rough body, nearly black green (0x22361B), and let leaves grow on it, `kit.leaves_on(..)`, ivy along walls and arches, `kit.ivy_along(..)`, and grass in the joints, `kit.tuft(..)`: "Plants" in `engine/kit/README.md` says how. Make them larger, brighter and further out than you think: 5 cm out they still looked like a pattern, 0.17 to 0.25 m long and 0.17 m out they break the outline. Their green is 0x6F9440, and 0x35542A deep inside. For what is far away make a second mesh with few, large leaves. What is out of sight the engine leaves out by itself, but only whole things: grow a long hedge in pieces.
- Behind the scene stands something tall and uneven that ends the view: trees, rocks, a wall with growth on it.

### Keep the player in sight

In `draw`, aim at the middle of the player as seen in this picture. Mark only things the camera can look through.

```blood
p.see = .Some(kit.See { at: feet.plus(kit.UP) })
p.add(kit.Thing { shape: .Model(3), at: tree, opens: true })
```

The opening is round and 2.8 metres across at that distance. Set `wide` on `kit.See` for a taller figure. Only the part between the eye and that plane opens. Glass, actors, shadows and reflections stay whole. This changes neither collisions nor where the camera can go. Leave `see` at `.None` to close it.

## 4. Light and air

A smooth surface reflects the actual sky or the chosen reflection map once. The cooler shade from the sky applies to the diffuse light.

Take the column that is nearest, look, and change one number at a time.

| | Garden, low sun | Coast, noon | Night on the ground | Space | Closed hall, lamps |
|---|---|---|---|---|---|
| `sun` | 0.74, 0.50, 0.46 | -0.62, 0.70, 0.44 | 0.46, 0.66, 0.40 | 0.96, 0.53, -0.16 | |
| `sun_color` | 0xFFDCA8 | 0xFFE9C6 | 0x6C8AD2 | 0xFFE7CB | 0x000000 |
| `sky` | 0x3E669C | 0x306CBC | 0x070E26 | 0x03051B | 0x16110D |
| `horizon` | 0xD9C4AC | 0xB8D2E2 | 0x1C2F58 | 0x111436 | 0x1E1610 |
| `shade` | 0.45 | 0.37 | 0.34 | 0.23 | 0.10 |
| `vivid` | 1.0 | 0 | 0 | 0 | 0 |
| `haze` | 210 | 250 | 250 | 0 | |
| `mist` | 0.55 | 0 | 0 | 0 | 0 |
| `clouds` | 0.38 | 0.36 | 0.36 | | |
| `exposure` | 1.26 | 1.32 | 1.12 | 1.0 | 1.35 |
| `stars` | | | 0.8 | 1.0 | |

- **A low sun behind the player's shoulder,** to one side: then the front of the opponent and the back of what the player steers are both in the light, and each thing still has a dark side and a shadow that one sees.
- **A closed room by night** lives from its lamps. Give them `casts: true`, or pillars and people seem to float, and keep `shade` near 0.10: with 0.34, as outside, the shadows can hardly be seen. A wet floor, `p.wet`, doubles every flame, and that does more for a dark hall than more lamps. Both stand in `engine/kit/README.md` under "Lamps that throw shadows" and "Wet floor".
- **Moonlight or sun into a dark room:** one or two holes in the roof, `sun_color` 0x9FC4FF for a moon, and `p.beams`. It gives a hall that has only warm lamps its second colour, and shows where the open sky is.
- **Little haze.** The court had 120 m with a pink horizon at first, and everything behind the middle was one colour. With 210 m and a greyer horizon stone, green and sky came apart. What is to look misty gets **low mist** instead: `mist` 0.55, `mist_high` 1.5, and `mist_level` below the floor one plays on, at the court 2.2 m. So it hides the feet of what stands behind, and the floor stays clear. Smoke sprites as mist look like blobs, unless they are very thin (`fade` about 0.1).
- **Clouds, mist and smoke as shapes of your own take no hard shadows:** `shaded: false` on the thing, and `casts: false` as well. With sharp shadows on it a sea of clouds looks like snow, and low mist over it doesn't hide them.
- **`vivid`** gives darker darks and fuller colours. Shade gets darker and bluer with it, and dark brown nearly black, so raise `shade` by about 0.1 and take a less blue `sky`, as the garden has it. The garden's `shade` and `exposure` were found together with `vivid`, so take all of them or none. The other columns were made without it.
- **What is in the shade still shows its colour.** If it is black, raise `shade`. If it is blue, make `sky` less blue, for the sky lights the shade.
- **One strong colour,** and only on what matters in play: the way, the danger, the goal. The place itself stays quiet.
- Nothing large is pure white or full strength.

## 5. Signs and words belong to the scene
- Danger shows in the ground: a crack that glows, dust, a shadow that grows. The way shows as lights on the floor or an open gate. No drawn lines, and no flat rings but one: where a heavy blow is about to land (section 2). When it lands it throws up dust that rolls outwards, a little grit, and light for a moment.
- What shines has little `glow` (0.45) and one or two soft `.Dust` sprites of its colour round it. A strong `glow` alone turns it into a white lamp, and on bright ground a glow hardly shows at all.
- Words are few and large. Turn the camera so that one half of the picture is quiet, and put them there. They stand free only where that half is dark or a deep even colour. Over anything bright or busy, such as clouds, pale stone, snow or leaves, put a dark, half see-through box behind them (`kit.rgb(0x101418).faded(0.7)`, for example), only a little larger than the words: one at least 5 high is drawn as soft glass. No box covers the middle of the picture in play, or the place one runs or jumps to.
- The title shows the best the game has, from near: the opponent or the place, in the game's own light.

## 6. Look, and mend

Check fine edges at play size. Fixed medium lights up to 864 lines, high up to 1440 or the screen's own height if greater. The automatic pace can choose other sizes. Only an enlarged picture gets sharper edges.

1. **Each model alone, before it goes into the scene:** `orc model assets/NAME.glb`. Beside it look at the best one of the starter (`arena` has `head.glb`, `space` has `kestrel.glb`; also in the engine's repo, if you have deleted them). Can one name the material? Does it read as balls and pipes? Then **make it anew**; touching it up doesn't help. Mend what `orc model` calls a hole where a player can see it.
2. **The scene in five pictures:** title, play, the worst moment of the fight or the ride, win, lose. In one run, large: `orc see win --at 2s --at 9s --at 16s --size 1440x810`. Add one from close by with `--from` and `--to`, for that is where weak surfaces show. Small pictures and strips hide them: smooth stone looks like a style when it is small. Look at what the player steers first of all from the game's own camera, so mostly from behind. **Keep the same cameras** each time, or you see progress that isn't there.
3. **For each picture write down the three things that look most like a beginner's work,** by the list at the top. Mend the worst first. A new look at light, camera and haze is quick and tempting; if the list says surfaces or shapes, that is the work.
4. **Look again, and go on until you find nothing there that a player would notice.** A number of rounds is no goal.
5. **If you can start a second agent, let it judge.** Give it only the pictures and the list at the top, not what you meant, and ask for a number from 0 to 10 beside a finished game that people pay for, and for the three worst things. Mend those and ask again: at the court that was worth most. Whoever built it sees what was meant and not what is there.
6. Tell the person what still isn't good. `orc check` says nothing about looks. `orc see` draws in software, so it says nothing about speed either.
