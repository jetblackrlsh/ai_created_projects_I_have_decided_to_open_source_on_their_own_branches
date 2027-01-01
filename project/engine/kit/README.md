# kit: what games are made of

**What can't be guessed:**
- **Metres**, seconds, radians. `kit.degrees(30.0)` turns degrees into radians. These take degrees: the lens of `kit.camera(from, to, 50.0)`, `Follow.lens`, `FirstPerson.lens` and `ShotKey.lens`. The field `Camera.lens` itself is in radians.
- **Up is +y, ahead is -z, right is +x.** Yaw 0 looks ahead, and a positive yaw turns to the left.
- **Triangles run against the clock** seen from their front. The back isn't drawn.
- **A step is 1/60 s, always** (`kit.STEP`). A game never sees a clock. Chance comes from `kit.dice(seed, "name")`. So the same seed and the same keys give the same game.
- Sizes are whole sizes: `kit.block(middle, size)`. Only a radius is a half.
- Blood has no `+` for structs: `a.plus(b)`, `a.minus(b)`, `a.times(2.0)`.

Everything in `kit` is plain numbers: no graphics, files or network (`caps: []`). `engine/plain` turns a `kit.Picture` into the portable drawing command stream and WGSL shaders; games don't call it, and neither `kit` nor `engine/plain` is tied to the browser.

| File | What | In short |
|---|---|---|
| `vec.blood` | Places, directions, turns, soft step | `kit.vec3(0.0, 1.0, -5.0)`, `kit.way_of(yaw, tilt)`, `kit.turn_about(axis, angle)`, `kit.soft(0.0, 1.0, x)` |
| `solid.blood`, `apart.blood` | Ball, block, cylinder and capsule, turned any way, and ramps; touching, distance, rays, and balls that fly | `coin.touches(hero.body())`, `kit.ray(eye, way).first(level, 50.0)`, `ray.at_height(0.0)`, `kit.ray(shot, way).first_ball(0.1, level, 0.5)` |
| `dungeon.blood` | Connected rooms, doors, corridors and spawn points from a seed | `let d = kit.dungeon(seed, kit.Plan {})`, `d.solids()`, `d.rooms[d.start].middle` |
| `collider.blood` | Static triangles and heightfields | `kit.mesh_collider(mesh, stone)`, `cave.ray(r, most)`, `cave.first_ball(r, radius, most)` |
| `zone.blood` | Places that notice who comes and goes | `finish.look(0, hero.body()) == .Entered` |
| `sense.blood` | Sight, hearing and memory of the last known place | `eyes.sees(at, yaw, kit.prey(hero.at), level)`, `noise.reaches(at, level)`, `memory.level()` |
| `walk.blood` | Walking and jumping with forgiveness, riding on what moves | `hero.step(want, i.pressed(JUMP), i.holds(JUMP), level)` |
| `ways.blood` | One way round walls and up stairs for a whole crowd | `g.ways.lead_to(goal)`, `g.ways.from(at)`, `kit.apart_all(radius, places)` |
| `wall_jump.blood` | Jump again after landing or from another wall that faces a different way. Only solids count, not mesh colliders or heightfields. | Keep `let jump = kit.wall_jump()` and call `jump.step(mut hero, i.pressed(JUMP), level)` after `hero.step` |
| `impact.blood` | A hit that is felt: all stands still for a moment, and the camera shakes | `g.hit.lands(1.0)`, `let .Some(i) = g.hit.step(i) else { return }` |
| `camera.blood` | A camera that stands, one beside a panel, and one that follows | `kit.camera_beside(from, to, 50.0, 0.5)`, `kit.follow(hero.at, level)`, `eye.step(hero.at, i.now.look_x, i.now.look_y, level)` |
| `first_person.blood` | `kit.FirstPerson` with smooth steps, head bob and hands | `kit.first_person(hero, level)`, `eye.step(hero, i.now.look_x, i.now.look_y, level)`, `eye.ray()` for aiming |
| `mesh.blood` | Box, ball, cylinder, plane, and own shapes, as triangles | `m.quad(a, b, c, d)` |
| `leaves.blood` | Hedges, bushes, treetops, ivy and grass out of real leaves | `kit.leaves_on(body, kit.Leaf { long: 0.2, many: 60.0 }, 7)` |
| `wind.blood` | Wind in gusts, for plants and for their sound | `p.wind = kit.Wind { strong: 0.6 }`, `p.wind.at(ears, p.time)` |
| `shots.blood` | Camera shot queue with cut or glide, a smooth path through all keys and jump-free hand-back | `kit.shots()`, `director.play([kit.shot_cut(..), kit.shot_home(..)])`, `director.seen(cam, p.between, p.calm)` |
| `picture.blood` | What one picture shows | `p.solid(level[0], kit.rgb(0x6F9A57))`, `p.label(at, 3.0, gold, "Chest")` |
| `actor.blood` | A figure with a skeleton, a person or a fox: what it does in every step | `g.fox.play("Walk")`, `g.fox.step(at, way)`, `p.actor(g.fox)` |
| `daylight.blood` | Sun, moon, sky, horizon and shade by hour of the day | `p.daylight(g.hour, kit.Day {})`, `kit.daylight(hour, shape)` |
| `words.blood` | Text, boxes, bars, key tags, icons, images and pointer hit-testing fixed to corners, never to pixels; `width(size, text)` for a box that fits its words | `p.words.text(.TopLeft, 3.0, 3.0, 5.0, white, "Coins 2")`, `p.words.key(.BottomLeft, 3.0, 3.0, 3.5, "Q")`, `p.words.image(.TopLeft, 3.0, 3.0, 9.0, 9.0, "ui/badge.webp", 1.0)`, `kit.over(i.now, x, y, 11.4, 11.4)` |
| `sound.blood`, `tone.blood` | Play a sound once or hold a loop. Release it by leaving it out for a step, even while the sound device sleeps. | `s.play(.Hit, kit.How {})`, `s.hold(.Engine, kit.How { pitch: 1.2 })` |
| `color.blood`, `dice.blood` | Colours, chance with a name | `kit.rgb(0xFFC928)`, `kit.dice(seed, "stones")` |
| `breath.blood` | Sprint until out of breath, then recover | `kit.breath(10.0)`, `breath.step(wants_to_run)`, `breath.share()` |
| `effects.blood` | Sparks, smoke, dust, trails | `p.burst(g.seed, "coin", at, age, kit.Burst {})` |
| `game.blood` | What a game is: the trait `kit.Game` | see below |
| `ease.blood` | Easing curves and shortest-arc turn interpolation | `kit.Ease.Out.at(t)`, `a.mix(b, kit.Ease.Smooth.at(t))`, `t0.mix(t1, k)` |
| `cues.blood` | Step-counted sequences of timed marks | `kit.cues(120, items)`, `seq.step()`, `seq.progress("pan", p.between)` |
| `save.blood` | What is there again at the next visit | `s.count("level", 3)`, `s.count("level", 1, 9) ?? 1` |
| `check.blood` | Stops numbers that are infinite or none at all | nothing to call |

Each file begins with a short example.

## A game
A struct called `Play` that implements `kit.Game`: `about`, `meshes`, `start`, `step`, `draw`, `state`, `numbers`, `auto`. A whole one, with a lift, a turning wheel and a player of its own that wins: [`example/game/game.blood`](example/game/game.blood). `web.blood` beside it holds the host exports ([cli/CONTRACT.md](../cli/CONTRACT.md)) used by the built-in browser runner, `orc`, or any other host; copy it as it is.

- **Move the solids first, then the walker, then the camera.** Keep the order of the list from step to step: the walker remembers by number what it stands on, and goes along with it.
- **`draw` begins with an empty picture every time** and can't change the game.
- **The walker is a ball** of radius 0.4 m that stands on its feet. It goes up and down steps of up to 0.2 m (half its radius) by itself, stands still on slopes of up to 45 degrees, and doesn't feel a ceiling higher than 0.8 m.
- **Nothing is too thin or too fast (continuous collision detection / CCD)**: the walker, `kit.slide` and `kit.ray(..).first_ball` sweep the whole way as a sphere, so they pass through nothing that stands still, and no lift carries anybody through a wall. Only something that moves by itself more than a radius in a step (24 m/s) can jump over a walker that isn't standing on it.
- Rays and moving balls skip solids out of reach and take the first in the list on a tie.
- **The camera needs the solids at once**: `kit.follow(feet, level)`, and `eye.jump_to(feet, level)` after somebody was put elsewhere. So not even the first picture is behind a wall.
- **Camera shots don't know the walls**: `kit.shots()` takes no solids. The path of a shot and every glide (`glide_in`, `out`, `land`, `skip`) go straight through what stands there, and a glide between two opposite views swings round the subject in an arc. Lay them where there is room. Indoors, cut: `glide_in: 0`, `out: 0`, no `land`, `skip(0)`.
- **A glide back keeps the side on which it began to swing.** If the game's camera turns past the opposite side meanwhile, the view goes the long way round, more than half a turn. Hold the game's camera still during the glide, or cut.
- **Aiming with the arrow**: `.mouse(.Point).even()` in `about`, and in `step` `camera.ray_through(i.now.point_x, i.now.point_y, 1.0)`, with the camera that `draw` uses, goes through the arrow in a window of any shape. Without `.even()` `point_x` is -1 to 1 from edge to edge, and a step doesn't know how wide the window is. In a written play `point 1.2 0` is then a place, too. It isn't exact for a camera with an `aside`, as `kit.camera_beside` makes.
- **A finger**: `.touch()` in `about` says that everything that matters can be done with one. Then a phone doesn't read "This game needs a keyboard", the first finger is `Mouse0`, and with `.mouse(.Point)` a tap is already at its place in the first step in which it is held. After it the place stays where the finger left. If a mouse button was down first, a finger can aim as soon as it goes up. On a phone there is no second button, no wheel and no arrow that floats over something, so give a pause and a restart a place on the screen too. We tried it in a browser that plays a phone, and on no real one.
- **Modifier keys**: `ShiftLeft` and `ShiftRight` work directly alongside movement keys. By default the browser host ignores `Control*`, `Alt*` and `Meta*` (and any key pressed while one is held) so browser shortcuts keep working; prefer `ShiftLeft`, `KeyC`, `KeyQ` or `KeyE`. Add `.modifiers()` to `about` only when the game explicitly wants bound `Control*` or `Alt*` keys delivered in the browser, and avoid pairing `Control*` with `KeyW`, `KeyT` or `KeyN` (`Ctrl+W` closes the browser tab on Linux and Windows).
- **A number that is infinite or none** (0 / 0) never gets to the graphics card. What had it is left out of the picture, and `orc_problem` says what it was and in which step. A solid or a ray with such a number touches nothing.
- Jump forgiveness: a press counts up to 6 steps after an edge and 7 before landing (`hero.steer.late_steps`, `early_steps`). Letting go early makes a small hop.
- `kit.walls(13.0, 13.0, 2.4, 0.3)` is four walls round a room of that size inside; `kit.room` has the floor too, first in the list.
- **Tilted ground:** `kit.ramp(from, to, wide, thick)` is a block whose top goes from one place to the other, so lay `from` on the floor and `to` on the edge above. Any solid can be tilted: `kit.block(at, size).turned(kit.turn_about(kit.RIGHT, 0.3))` rises ahead, and `.facing(yaw)` turns that round to where it is to rise. `turned` puts its turn in place of the one before; the yaw comes after it. For a part of a ship leave the yaw at 0: `.moved_to(ship.at.plus(ship.turn.apply(there))).turned(ship.turn)`. Rays, `touches`, `bounds`, the walker, the camera and `p.solid` all go by it.
- Walkers keep their horizontal speed on ramps up to about 45 degrees. They slide down steeper faces and can follow a leaning wall along a banked floor.
- A capsule has two round ends. `kit.capsule(at, 0.3, 1.8)` stands upright, 0.3 metres in radius and 1.8 metres high including its ends. At a diameter or less it is a ball. A longer capsule draws as three things, all painted by the same `p.of` and `p.old`.
- **Boxes** up to 3 high are bars and marks and get round ends; dark ones from 5 high are panels, with an edge and depth. Everything else stays as it is.
- **Icons and images:** `p.words.icon(corner, x, y, size, color, path)` draws a one-colour SVG path on a 100 by 100 field (only `MLHVCSQTAZ`, digits, space, comma, point and minus, up to 1,500 signs). `p.words.image(corner, x, y, w, h, file, dim)` draws a `.webp`, `.jpg` or `.png` below `assets/` fitted into a `w` by `h` box (`dim` 1.0 is full brightness; e.g. 0.35 dims and desaturates an unavailable skill). Every image file needs its line in `CREDITS.md`, and `orc see` waits until images have decoded and tells when an icon or image runs out of the picture.
- **Labels over places in the world:** `p.label(at, size, color, text)` places words over a 3D point on a fitted dark ground, nearest first, moved up so they never overlap, ten at most, none behind the camera or off-screen.
- **Pointer over a box (`kit.over` / `kit.over_at`):** in `step`, `kit.over(i.now, x, y, w, h)` checks whether the arrow is on a `.Middle` box of that place and size, and `kit.over_at(i.now, corner, x, y, w, h)` checks `.Middle`, `.Top` or `.Bottom`. Needs `.mouse(.Point).even()` in `about()`, and matches `kit.placed` in landscape windows (`width >= height`, where the shorter side is the height); left/right corners depend on window width and return `false`.
- **Text has size 4 or more**, 5 for what counts: 4 is 14 pixels in a picture 360 high. Few words, numbers first.
- **Letters of your own**: `.font("NAME.ttf")` in `about`, one .ttf below `assets/`, for all of `p.words`. The kit's stand in for signs that it hasn't. `p.words.width` gives `.None` then, so give your boxes a width by hand. It needs its line in CREDITS.md, and many licences of fonts, the Open Font License too, want their whole text to go along: put it into CREDITS.md, which every published game shows. If its figures aren't equally wide, numbers that count jump. A file that is missing or broken is told by `orc see` and `orc check`, and the words are then in the kit's letters.
- `haze` is how far one sees, in metres; 0 is for ever.
- **Words don't hide what they are about** on a title or at the end: `p.camera = kit.camera_beside(from, to, 50.0, 0.5)` puts what it looks at in the middle of the right half, whatever the window's shape, and the left half is free for a panel. `own.mix(beside, k)` glides there from the game's camera.
- **Named scenes** for looking at a late fight, a boss or a full inventory without misusing seeds: override `fn scenes() -> Vec<str> { ["crowd", "boss"] }` and `fn scene(mut g: Self, name: str) { .. }` in `impl kit.Game` (at most 32 names, 1 to 64 characters, single spaces inside, no `#`). `scene` runs once right after `start` before the first step. Open or test one with `orc see --scene boss`, `orc speed --scene crowd`, `orc open --scene boss`, `orc play --auto --scene crowd`, or `scene crowd` at the top of a `.play` file. `orc check` runs every scene for a second and draws one picture (and emits a `LOOK` if a scene still matches the usual start). Published pages ignore `?scene=`, and saves skip active scenes — note that scene names and setup code stay in the published `game.wasm`, so do not put secret endings there.

- **Hits that are felt:** when a blow lands, all stands still for some hundredths of a second and the camera shakes. `hit: kit.Impact = kit.Impact.new()` in the struct, and then
  ```blood
  let .Some(i) = g.hit.step(i) else { return }   // the first line of `step`: `.None` while all stands still
  if struck { g.hit.lands(1.0) }                 // 0.3 a light blow, 3 steps; 1 a heavy one, 6 steps
  let eye = g.eye.seen(g.hit.between(p))         // in `draw`, for a camera that follows
  p.camera = g.hit.seen(eye, mut p)              // before anything that moves
  ```
  For a moving camera use `g.hit.between(p)` in place of `p.between`. It gives 1 while the game stands still. By the time `g.hit.seen` holds the rest of the picture, the camera is already in place.

  If a menu can also stop the action, save the game clock before the step and set `g.hit.stood = g.clock == before` afterwards, even when the rules return early. Call `g.hit.step(i)` each step so a menu can still read its keys. While `stood` is true, `seen` holds `p.between` at 1.

  What is pressed during the stop is pressed in the first step after it, so no roll and no second blow is lost, and the turn of the mouse isn't either. Count whatever is a rule, such as poison that hurts every half second, in the steps that go on, and not by the number of all steps. `p.time` goes on: sparks, dust and sound by it make the hit. For a player who wants less motion the shake is left out by itself and the stop stays.

## Finding a way

Give a crowd one `kit.Ways`. In `start`, make it with `kit.ways(level, 0.4)` from the fixed solids and the walkers' radius in metres. Make it anew if a door opens. In each step, take all the places before moving anybody, so the first and the last see the same crowd.

```blood
g.ways.lead_to(g.hero.at)
let places = [w.at for w in g.pack]
let room = kit.apart_all(0.4, places)
for k in 0..g.pack.len() {
    let way = g.ways.from(places[k])
    g.pack[k].step(way.plus(room[k]).at_most(1.0), false, false, g.level)
}
```

`apart_all` answers for the whole crowd at once and looks only at who stands near. `kit.apart(k, 0.4, places)` gives the same for one of them, to the last bit, but looks at everybody: with a thousand walkers, asked for each, that is a million looks in every step.

`from(at)` gives a level direction of length one, or zero at the goal and where there is no way. `far(at)` gives about how many metres on foot, or `.None` out of reach. The map counts out from the goal until `reach` (40 metres by default, at most 1000). It counts again when the goal changes cells or floors, or you change `reach`.

The map samples the ground every half metre (down to a quarter for narrow walkers). A place needs 1.6 m of headroom. It keeps up to four floors per cell, the lowest first. A gap or a ledge finer than a cell can escape it. Keep using the walker's collisions. It looks at up to 4096 cells each way round the middle of the level, in patches of 16 by 16 as they come into reach.

## Ground and cover

Give ice a tenth of the usual grip with `floor.of(kit.Surface { tag: 1, grip: 0.1 })`. The walker takes ten times as long to get up to speed and to stop. Grip defaults to 1. Negative or non-finite grip counts as 0. In the air only `hero.steer.air_grip` counts.

The game decides what `tag` and `bounce` mean. Both start at zero. For low rocks that stop feet but let arrows through, give those rocks tag 2 and build a second list once when laying out the level.

```blood
let cover: Vec<kit.Solid> = []
for s in level { if s.surface.tag != 2 { cover.push(s) } }
// Each step, walk among all the rocks and shoot only against cover.
hero.step(want, pressed, held, level)
if shot.first_ball(0.05, cover, far) is .Some(hit) {
    // hit.which counts in cover. A bounce of 1 keeps the speed.
    velocity = velocity.minus(hit.normal.times(2.0 * velocity.dot(hit.normal))).times(hit.surface.bounce)
}
```

For a spring pad with tag 3, after stepping check `if hero.on_ground() && hero.ground_surface.tag == 3`. Set `hero.steer.velocity.y = 12.0` and `hero.stands_on = .None` to launch the walker.

## Ground made of triangles

Build a collider once from numbers in the game. Keep it alongside the list of solids for walls, lifts and other things that move. The collider uses world coordinates, in metres. Drawing it is up to the game. Reading a model from a file in a step would make a replay depend on that file.

```blood
let stone = kit.Surface { tag: 4 }
let .Some(cave) = kit.mesh_collider(mesh, stone) else { .. }
let .Some(hills) = kit.heightfield(origin, 1.0, cols, rows, heights, stone) else { .. }
if hills.sample(x, z) is .Some(h) { height = h.at.y }
if cave.ray(shot, 30.0) is .Some(h) { triangle = h.which }
if cave.first_ball(shot, 0.1, 30.0) is .Some(h) { contact = h.at }
hero.step_on(want, pressed, held, solids, hills)
let moved = kit.slide_on(middle, radius, go, velocity, solids, cave)
```

- A mesh collider keeps the triangle numbers in the order of the mesh's indices. A tree of boxes skips whole groups of triangles at once. Set the surface of one triangle with `cave.set_surface(i, ice)`. It returns false for a missing triangle. The coordinates and indices must be valid. A triangle with no area is left out.
- In a heightfield, `cols` and `rows` count vertices. Both must be at least two. The heights go from left to right along +x, then to the next row along +z. They are relative to the origin's height. The spacing in both directions must be positive. Each cell has a diagonal from its corner with least x and z to the one with greatest x and z. A sample gives the point on the triangle and the normal there, or nothing outside the grid.
- A ray sees the front, as with `hits_triangle`. A swept ball sees either side. Hits at the same distance go to the triangle with the lower number. When walking or sliding, a solid wins a tie with a triangle. Keep the order of moving solids steady between steps.
- On static ground, `hero.stands_on` and `moved.ground` count triangles starting at `solids.len()`. Read `hero.ground_surface` while on the ground to get the tag and grip without indexing the list of solids.

## Saves

`orc play` tries a save in memory. Its second run writes once a second and at the end. Fresh games try the last save and up to twelve damaged copies. LOOK means the game writes something different after reading its save. A trap or a refusal of its own save fails the play. No player's save is read or changed.
What is to be there again at the next visit: how far somebody got, a best time, what was opened. Three things, and the page does the rest:
```blood
kit.about("Three Moons").saves("three-moons", 1)      // a name for the save that stays when the game is renamed, and the version of its values

// in `impl kit.Game for Play`
fn save(g: Self, mut s: kit.Save) {
    s.count("level", g.level.to_i64())
    s.number("best", g.best)
    for i in 0..g.gates.len() { s.flag("gate.$i", g.gates[i]) }
}
fn load(mut g: Self, s: kit.Saved) -> bool {          // once, after `start`, before the first step
    g.level = (s.count("level", 1, 9) ?? 1).to_u32()  // the smallest and the largest that the game can bear
    g.best = s.number("best", 0.0, 9999.0) ?? 0.0
    for i in 0..g.gates.len() { g.gates[i] = s.flag("gate.$i") ?? false }
    true                                              // false: of no use, begin as if there were none
}
```
One best score is one line in each of the three. Also `counts("times", g.times)`, whole numbers in a row, read with how many there may be and their limits, `s.counts("times", 12, 0, 99999)`, all of them or `.None`; `text("name", "Grom")`, read with the most letters it may have, and `place("hero", g.at)`, read with how far from 0 it may be. A number comes back to the bit.
- **Never trust a save.** It lies in the player's browser and may be old or written by somebody else. A value that is missing, isn't a number or lies outside your limits is `.None`, so say with `??` what then. Choose limits that the game can really bear: whoever is at a place inside a wall, or has a level that isn't there, can't play.
- **`save` is asked about once a second.** What it says then is what is kept. For checkpoints keep the values of the last checkpoint in the game, and write those.
- **What changes together is written together:** a chest that is open, and what was in it.
- **After a restart write the new beginning,** or a reload brings the old game back: a save without any value never wipes out an older one. And `g = Play.start(..)` forgets the best time too, so carry over what is to last.
- **Keep what was decided, not what it can be told from:** `won`, and not "the last enemy is dead".
- A new value needs no new version. Raise it when a value means something else, and look at `s.version()` in `load`. A save from a newer version than the game's is refused.
- Written plays and all of `orc` begin without a save. `?seed=1` behind the game's address begins without one too, and leaves it as it is. For a unit test: `let text = r.save()` of one `kit.run<Play>(1, 1)`, and `r.load(std.bytes.of_str(text))` of another.
- Each player's browser has its own, and nothing is sent anywhere. Two tabs with the same game write over each other: the last one counts.
- A save that stops the game in its first ten seconds, twice in a row, is put aside. That isn't done while a file is missing or the graphics card reports a fault, because then it may not be the save: so publish a game with all its files.
- A save that makes the game hang is found only if it does so while it is read, in the first picture or in the first step. One that hangs it later stays: so check in `load` whatever a loop in `step` counts on.

## Controls on the live page

Open **Controls** in the bottom right corner with a click, Tab and Enter, or Select on a standard gamepad. Play pauses. Choose a key or button beside an action and press its replacement. A key replaces the whole list for that action. Two actions can share a key. Escape cancels a change or closes the panel. On a pad, move with the directions, choose with South and go back with East. Reset restores the game's choices. The button lies over the game's display, and `orc see` doesn't show it: keep the outermost place in `.BottomRight` free.

- The left stick and D-pad stand for the arrows or WASD. South stands for Space, Start for begin, East for restart and the right trigger for Mouse0. In a look game the right stick turns the view.
- Text size and high contrast affect the game's words. Leave room around them for larger letters. Reduce motion starts as the player's system has it. `kit.Impact` then doesn't shake. Hand `p.calm` on to `eye.seen(p.between, p.calm)` and `eye.hand` of a `kit.FirstPerson`: head and hands no longer move with the walking. And to `director.seen(cam, p.between, p.calm)` of `kit.shots()`: each shot stands still where it would end, and every glide is a cut. For your own effects ask for it in `draw`: `if !p.calm { p.camera.at = p.camera.at.plus(shake) }`. Leave out what shakes, sways or jerks, and keep what one needs to play. `step` can't know it, so plays stay the same.
- This browser keeps settings by game name when it can. A written play still says which actions to hold. The tools use none of the player's choices.

## Several fingers

`.thumbs([JUMP, FIRE])` puts a stick (when actions use the directions of the pad) and a key for each of these actions on a phone's screen, the first the largest, six at most. A key shows its action's name, so call it `jump` and not `key_3`. With `.mouse(.Look)` a finger beside them turns the view. While the stick and keys are up, Controls sits on the right edge below the top corner. Keep words out of its way (18 to 30 units down) and out of the lower corners. Give `begin` (in a `.mouse(.Look)` title that begins on a click) and a restart a key, too. `.touch()` may stand beside it: a finger beside the stick and keys aims and is `Mouse0`, also while another thumb plays. `orc see` doesn't show the stick and the keys. The stick and a key were tried on one real phone, the finger that turns the view only in a browser that plays a phone.

## Not in it
Things that fall and stack.

## Figures
Models with a skeleton that move: a person, a fox. What is stiff in itself, a golem or a robot, needs none: it is models that hang on each other, see "An opponent of stone or metal" in `docs/looks.md` of the engine. Any ordinary `.glb` will do, whatever its size and its joints' names. Name the file, keep an actor in the game, tell it in every step what it does, and draw it:
```blood
// in `impl kit.Game for Play`; the files lie in assets/
fn figures() -> Vec<str> { ["fox.glb"] }

// in the struct `fox: kit.Actor`, and in `start`: 0.7 m tall, whatever the file's units are, with its feet at `place`
fox: kit.actor("fox.glb", 0.7, place),

// in EVERY `step`, after the game's own rules, also when it is won or lost: who isn't stepped stands frozen
g.fox.play(if g.fast { "Run" } else { "Walk" })              // the same clip goes on, another fades in
if near { g.fox.look("neck", g.ball) } else { g.fox.look_away("neck") }
g.fox.step(g.at, g.way)                                      // last: where its feet are, and which way it goes

// in `draw`
p.actor(g.fox)
p.held(g.man, "hand.R", kit.Thing { shape: .Model(0), at: kit.vec3(0.0, -0.1, 0.0) })    // a sword: it turns with the hand
p.hangs(g.man, "hand.L", kit.Thing { shape: .Model(1), at: kit.vec3(0.0, -0.2, 0.0) })   // a lantern: it stays upright
p.lamp_on(g.man, "hand.L", kit.Lamp { at: kit.vec3(0.0, -0.2, 0.0), color: kit.rgb(0xFFB040), reach: 7.0, bright: 2.0 })   // and its light
```
- **At a barrel's end:** a muzzle flash, a tracer and a laser have to stay at the gun while the arm swings, and the rules never know where a joint is. `p.sprite_on(g.man, "hand.R", kit.Sprite { look: .Spark, at: kit.vec3(0.0, 0.05, -0.6), tail: kit.vec3(0.0, 0.05, -0.45), size: 0.15, color: kit.rgb(0xFFD080), bright: 6.0 })` is a flash 60 cm ahead of the hand, by the axes of `p.held`. `p.line_on(g.man, "hand.R", barrel, g.hit, 0.02, kit.rgb(0xFF3020), 4.0)` is a line of light from there to a place in the world; where a shot hits is worked out in `step` as always, from the game's own numbers, so the barrel and that place may be a few centimetres apart. `p.tether(from, to, width, color, bright)` joins two ends, each `kit.End { at }` in the world or `kit.at_joint(g.man, "belt", at)`. `p.lamp_held` is `p.lamp_on` for a light that turns with the hand, on a gun. All of them show once the figure's file is there.
- **`orc model assets/fox.glb` first:** it draws the figure, and on a second sheet each clip at 12 moments with the second under each (`--clip Walk` one clip larger), and tells the names of its clips and joints. Look at both sheets. A name that isn't in the file stops the game at the next picture, with those that are: so draw every actor with `p.actor`, also one that lives for a moment, and run `orc play`. `orc check` finds it before that, where the name stands as plain text in the call. For `stride`, `point` and `stop_point`, run the play. **Every figure needs its line in CREDITS.md**, as every model, picture, font and sound: `- assets/fox.glb: WHO MADE IT, WHERE FROM, LICENCE`.
- **Tell it once in `start` as well,** `play` and `step` with a way: until its first step an actor stands as the file has it at rest, often with its arms out, and looks ahead. A game that begins again with `g = Play.start(..)` shows that for a picture, too.
- `play` goes on where a clip was while that is still fading out, and else begins at its start.
- With no way at all, `kit.Vec3 {}`, it stays turned as it is. It turns round by itself, not at once.
- For steps that keep up by themselves, use `g.fox.stride("Walk", 1.54, 0.8, 0.3)` in place of `play`. From `orc model` take the heights a second, seconds in a round and the second a foot lands. Look at the sheets and pick the same foot in Walk and Run so they stay in step while one fades into the other. With height 0 give metres a second instead. `step` counts the ground covered, even when pushed or slowed. Use `jump_to` for a jump to another place.
- On a bend, `stride` keeps a low sole on its print as far as the leg can reach. It looks for two steps half a round apart, with the other foot down on the second. A long shove can pull a foot off its print.
- **Pace by hand:** `g.fox.pace = speed / (1.54 * 0.7)`. The 1.54 is how fast the clip's feet go, in heights a second: `orc model` tells it for each clip. The 0.7 is how tall the actor is; with 0, which leaves it as large as in its file, take the height there. A clip looks right near the speed it was made for, and like slow motion far below it. It is near for a walk and rougher for a run: look from the side at a play that walks at once, `orc see walk --strip 12 --for 1s --from 0,1,5 --to 0,0.5,0 --lens 25`: the foot that is down has to stay at one place. `pace` counts for `play` and `act`.
- A file without a clip for standing: `stay("Walk", 0.85)` stands as the clip has it at that second. `orc model` names the best second for each clip, one with all feet down. Many walks have none, a leg would hang in the air; then `stay_between("Walk", 0.67, 1.7)` stands halfway between two steps, and `orc model` names those two. With neither of them take a file that has a clip for standing. A clip without a name is called `clip 1`, `clip 2`.
- `play_once("Jump")` plays one time and stays at its end: call it in every step while the jump lasts. After a pause it begins anew; `again("Jump")` begins anew in the middle of it, so call that in one step only.
- **A blow by the rule's own count:** `g.man.act("Slam", g.since)` in every step of the blow, where `since` counts its steps from 0. At step 30 the clip shows what it has at half a second, so set the step in which it hurts by what `orc model` shows there. 0 begins it anew, also in the middle of itself; the same count again holds it. `pace` 0.5 makes it half as fast, for the same blow from somebody twice as large. `play_once` and `again` don't know `pace`.
- **Only an arm, over what the rest does:** `play_on("shoulder.R", "Carry")` until `stop_on("shoulder.R")`. `play_on_once("shoulder.R", "Wave")` goes by itself, and one call is enough. It is that joint and all that hangs on it: take one that the clip moves, for the left arm stands still in a wave of the right. `orc model` tells the uppermost joints that a clip moves; what hangs on them goes along, and may move by itself, too. To trigger sounds or one-time gameplay actions on a limb clip (such as refilling ammo at the end of a reload), check `g.man.passes_on("shoulder.R", "Reload", 1.2, [1.2])` after `step`: it is true in the single step the clip crosses each second, and never after `stop_on`. `g.man.done_once("Jump", 0.6)` and `g.man.done_on_once("shoulder.R", "Reload", 1.2)` tell whether a one-shot clip has reached `long` seconds and stay true until it is restarted, replaced on that joint, or stopped with `stop_on`.
- **Light behind a blade.** Call `p.sweep(g.man, "hand.R", kit.vec3(0.0, 0.0, -0.3), kit.vec3(0.0, 0.0, -1.1), kit.rgb(0xFFE0A8), 1.0)` in `draw`. The two places are the ends of the edge in metres from the joint, in the same axes as `held`. The last number is brightness. The newest body clip gives the path over the last 0.09 seconds at its current speed. Light starts at 5 m/s at the tip and reaches full strength at 9. When the blade slows down, what is already there fades within those 0.09 seconds. Turning or running alone leaves none.
- **What is held** is any thing; `.Model(0)` is the first `.model(..)` of `about`, for figures have a list of their own. It has its place in metres from the joint, by the figure's axes: ahead is -z, its right +x, up +y. With `p.held` these turn with the joint from how it is at rest, so in a figure that rests with its arms out they lean when the arms hang down. With `p.hangs` they turn only as the figure does.
- Somewhere else at once, after a fall or at the start of a round: `g.fox.jump_to(place)`. If the very next `step` has a way, it looks there at once, too; else it turns round as ever when it goes.
- **Moments in a clip (animation events):** after `g.man.step(..)`, `g.man.passes("Strike", 0.9, [0.48])` is true in the single step in which that clip crosses 0.48 s — for the moment a blow lands, a cue, a spark or a sound (not only footsteps, see Sound below). It is a moment, not a window.
- **How long a jump or a blow lasts is the game's own rule,** a number of steps, never the file's: the game doesn't know the file, and goes the same way before it has come. Nor does it know where a hand is. Let shots start from places of its own, and touch things with a `Walker` or a solid of its own, which the figure only follows.
- `g.fox.point("shoulder.R", "hand.R", ball)` turns the arm so the hand points at the ball. It keeps the bend of the elbow. Call again when the ball moves, and `g.fox.stop_point("shoulder.R")` to let go.
- For steps, call `g.fox.ground(floors.view_of())` before `g.fox.step`. It keeps the nearest 32 solids by their bounds. Ramps and other tilted solids count as they lie. For ground that is no solid, such as a hill, add up to four planes with `g.fox.slope(place, up)`. The next `ground` replaces the whole set, so `ground([])` clears it. Call again as the fox moves. Only the picture bends the legs and lowers the hips. Move the actor and check collisions as before.
- To put a hand at a place, use `g.fox.reach("upperarm.L", "hand.L", place)`. Give the joint where the limb starts and the joint at its end. It bends near the middle and stretches softly when the place is too far. With `g.fox.bend("upperarm.L", way)` choose which way the elbow points in the actor's axes (ahead is -z). Zero lets the clip decide.
- To hold a tool in two hands, attach it with `p.held` and use `g.fox.reach_on("upperarm.L", "hand.L", "hand.R", kit.vec3(0.0, 0.0, -0.3))` in the step. The offset is in metres along the same axes as the thing in the right hand. The other hand follows after clips, looks and reaches in the world. The joint it follows must be outside its own arm. The reach stays until `g.fox.stop_reach("upperarm.L")`. Use the joint names from your file.
- **Faces and blendshapes (morph targets):** `g.fox.shape("Smile", 1.0)` sets a target by its name (`orc model` lists `shapes:`; `0.0` is rest, `1.0` full, clamped to `-4..4`), and `g.fox.clear_shape("Smile")` hands it back to the clips or rest from the next step on. Set for the first time, it starts at full weight from that step on (for a soft fade-in, pass a growing number each step); later changes glide smoothly between steps, and `jump_to` leaves shapes alone. Up to 64 active shapes at once (`Actor.odd()` stops more or non-finite weights), and the graphics card draws the 8 strongest targets on each mesh.

## Sound
`step` has a third argument, `mut s: kit.Sound`. One line where it happens:
```blood
s.play(.Pass, kit.How {})                                           // once, in the step in which it begins
s.play(.Hit, kit.How { loud: 0.8, at: .Some(rock), reach: 200.0 })  // at a place in the world, heard 200 m far
s.hold(.Engine, kit.How { loud: 0.5, pitch: 0.7 + speed / 60.0 })   // a loop: in EVERY step in which it is to be heard
```
- Once: `Boost`, `Pass`, `Near` (something just missed), `Hit`, `Break`, `Win`, `Lose`, `Step`, `Jump`, `Land`, `Click`. Loops: `Engine`, `Wind`, `Sea`.
- **`play` belongs behind a condition that is true for one step**: `if hero.steer.jumped { .. }`, a count that has just grown, or for a landing `if !stood && hero.on_ground() { .. }` with `let stood = hero.on_ground()` before `hero.step`. Without one it sounds sixty times a second.
- Footsteps: `orc model` says for each clip when a foot comes down, in seconds of the clip. After `g.man.step(..)`: `if g.man.passes("Walk", 0.8, [0.3, 0.7]) { s.play(.Step, kit.How { at: .Some(g.at) }) }`; the 0.8 is how long the clip is. Whoever stops sets a foot down, too, and no clip passes there: one quieter `.Step` in the step in which the walk ends. A play only counts sounds, so look at one of these moments: `orc see win --at 7.6s`, or a strip from there, `--strip 12 --at 7.6s --for 1s`.
- Several loops of one name: hold them in the same order each step, the lasting ones first. The page tells them apart by it.
- The same sound twice in a step is heard once, the louder one. More than 64 in a step is a fault.
- Hand it on as `mut s` where a part of the game asks by itself. It never changes a play.
- `about` changes one, `.retune(.Hit, kit.Tone { like: .Hit, pitch: 0.8, body: 0.9 })`, or adds one, `.sound("gate", kit.Tone { like: .Pass, bright: 0.8 })`, which is then `.Own(0)`. `like` has to be said each time, and a loop stays a loop. A `Tone` has `pitch`, `long`, `bright`, `body`, `rough`, `room` and `seed`.
- **Files of your own**, .wav or .mp3 below `assets/`: `.sound_file("gate", "gate.wav")`, and for a loop `.loop_file("rain", "rain.wav")`. They are `.Own(k)` too, counted together with `.sound(..)` in the order in which they stand. Take a .wav for loops: many an .mp3 begins with a short silence. A long loop such as music is too big for that, so give an .mp3 a tenth of a second more before (its end) and behind (its beginning), and say which part goes round: `.loop_part("music", "music.mp3", 0.12, 55.38)`, from 0.12 s on, 55.38 s long. ffmpeg makes such a file from a loop of 55.38 s: `ffmpeg -stream_loop 2 -i loop.wav -ss 55.26 -t 55.62 -c:a libmp3lame -q:a 2 music.mp3`. Hold music in every step, on the title and after the end too, with a small `loud`. One piece is enough: a minute in stereo takes 23 MB of memory, and two parts of one file take it twice. A file sounds the same each time, so give steps from one a `pitch` of their own. **Each needs its line in CREDITS.md** before `orc publish` takes the game: `- assets/rain.wav: WHO MADE IT, WHERE FROM, LICENCE`. If you don't know, don't guess: ask whoever brought the file, or take it out.
- **Mixer channels, speech priority and ducking:** assign any sound in `about` with `.channel("music", .Music)`, `.channel("radio", .Dialogue)` or `.channel("rain", .Ambient)` (default `.Sfx`; works for kit sounds too, in any order). Set a channel's loudness in `step` with `s.mix(.Music, g.music)` (`0.0` to `1.0`): like `hold`, it applies to the step that calls it, and a step without one means `1.0`, so restarting a game leaves no channel turned down. Voices on `.Dialogue` are never cut off by other channels at the 24-voice cap, and while any `.Dialogue` voice is audible (`level * dialogue_mix > 0.02`), `music` and `ambient` smoothly step back and recover once speech ends, identically in live playback and `orc see --film --sound`.
- The host sees to the rest: in the built-in browser runner, sound begins with the first key or click, a hidden page is silent, and M mutes once the game has asked for a sound, unless it uses M itself. For a critical cue that must not be dropped if it decodes late (such as spoken dialogue from a file), add `.preload("radio")` in `about`: the host loads and reads it behind the loading page. Keep preloaded sounds few so first load stays fast. On a live page, `window.orcSound.stats()` counts requested, started, late-dropped and unavailable cues.
- **You can't hear it, so measure it:** `orc sound` lists every sound with its length, loudness and tones and finds faults, `orc sound hit` also draws it, and `orc check` makes them all once. In a play: `expect sound.hit >= 1`.


## Looks
A game fills `kit.Picture` and never paints. What it gets without asking: sunlight with soft shadows (`engine/sun`), automatic half-resolution screen-space ambient occlusion / SSAO (`engine/lens`: darkens corners, folds and the ground under things in ambient and diffuse lamp light, and to a lesser extent direct sunlight; off on low and on the two lowest steps of medium), the sky mirrored in what is smooth, light that may be brighter than white with a tone curve that brings it to the screen, glow around whatever is bright, clouds, worn edges on boxes and cylinders, a little unevenness in every plain colour, smooth edges. So leave out painted shadows and stand-in lights, and don't fill large surfaces with full-strength or pure white colours: `0xE9E4D8` looks better than `0xFFFFFF`.

**Models.** Name them in `about`: `kit.about("Moon Race").model("ship.glb").model("ring.glb")`, files below `assets/`, and draw them with `p.add(kit.Thing { shape: .Model(0), at, turn })`. `color` tints a model, `size` stretches it. A file that is missing or broken stops the game with its name. `orc publish` takes the game only with a line in CREDITS.md for each file, and `orc check` prints the line to write: `- assets/ship.glb: WHO MADE IT, WHERE FROM, LICENCE`.
- With many models or sounds (some hundreds), split the fluent chain every ~200 calls (`let a = kit.about("Game").model(..)` then `a = a.model(..)`) or use `.add_models(["a.glb", "b.glb"])`, so Blood does not hit its expression nesting ceiling. Positional `.Model(n)` and `.Own(n)` indices stay the same.
- **Large games begin sooner** when what isn't needed at once comes while one plays: `.later(["cave.glb", "troll.glb"])` in `about`, models and figures by their files, the soonest needed first. All others are waited for before the first picture, as without it. Is one needed before it is here, the game stands still until it is, says "Loading", and goes on where it was: there is never a hole in the picture, and a play comes out the same. It only helps when `draw` leaves out what is far away or in another room, for a picture waits for every model it holds, also for one behind the camera. Numbers stay as they are. With `orc_spare` from the starter in `game/web.blood`, `orc check` suggests a list when the first picture leaves at least 10 MB unused. Check the order against your own route. `orc publish` reports the packed startup size beside the full folder size.
- Metres, +y up, **front to -z**, the origin where the game puts it: the foot of a tree, the middle of a ship. glTF 2.0 in one `.glb`, triangles with indices and normals.
- One file is one stiff thing, except a figure. What moves by itself, such as a wheel, is a file of its own with its pivot in the origin.
- Materials with colour, metal, roughness and emission; colours in the corners multiply the material's. Emission 1 in the file is 4 here, so it glows.
- Pictures inside the file, PNG or JPEG: colour, normal, roughness and metal (closed-in places in red), emission. Up to 512, 1024 and 2048 a side are shown on low, medium and high. Closed-in places are read from that same picture, not from one of their own. They are decoded on another thread; until then the material's plain colour stands there.
- Refused with a reason: node matrices, compressed meshes, cameras, lights, every extension but `KHR_materials_specular`. A file with bones stands stiff as a model; what is to move with them is a figure.
- **Glass:** a material with `alphaMode` `BLEND`; its alpha says how much it covers, 0.15 for clear glass and 0.6 for dark. One sees what is behind it, and it mirrors the sky, most at a flat angle. Use one thin layer facing outwards, roughness near 0.05. Panes are drawn farthest first by the middle of each mesh. Give overlapping panes separate things. The triangles within one mesh keep their order. A material with `MASK` cuts holes wherever texture, vertex and material alpha multiplied together fall below `alphaCutoff` (0.5 by default), including in shadows. A sheet with `doubleSided: true` shows both sides, each lit from its own side.
- As a rule up to 15,000 triangles for the hero, 3,000 for a thing, 500 for what stands there a hundred times, 150,000 in a picture, each counted once. The number that `orc check` tells is up to four times as large, because shadows draw everything again. All copies of one model are one draw for each material with pictures, and one for all the others together.

**Figures** (how to move one stands above) have the same light, shadows and materials as models, with these differences:
- Files of others do as they are: any units, for `tall` in metres sets the size, and the feet stand on the actor's place. The front in the file is +z, as glTF has it, and not -z as for a model; `front` on the actor is for files made another way: `orc model` reads it from the feet and gives the line to write, for example `fox.front = kit.vec3(0.0, 0.0, -1.0)`. Without it such a figure walks backwards.
- Glass (`BLEND`) is painted with other panes, ordered by the middle of the pose. Use it for visors and lenses. Figures also show holes with `MASK`. Both sides of every triangle are drawn, and `doubleSided` turns the normal towards the side you see.
- `color` tints the whole figure, `glow` is for its glowing parts as in a model, and what glows lights what is near it.
- What a hand holds is a thing like any other, with its own size in metres.
- However many figures there are of one file, each of its parts, a mesh with one material, is one draw. Each figure is posed anew in every picture, so a crowd costs the processor and not only the graphics card. Small ones, lower than about 7 % of the picture, share a pose if they only play the same clip at the same moment: a far crowd costs less than half.

**Surfaces** of a thing without a file: `rough` (0 a mirror, 1 chalk), `metal`, and `glow` (1 is as bright as white in the sun, from 3 on it spills over). In a model `glow` is for its glowing parts: 0 as made, 1 twice as bright, -1 off. `casts: false` for what throws no shadow, such as a flame. `shaded: false` for what no shadow of others falls on: clouds made as a shape, for with sharp shadows on it a sea of clouds looks like snow. A coloured glow keeps its colour up to about 2; then it gets paler, as a real light does, and with 6 red is pink. 0.5 to 1 for a sign or a stone that shines, 1.4 to 2 for embers and lamps, 3 and more for what is to dazzle.

**Many small round things:** a `p.ball` has 224, 960 or 2,208 triangles on low, medium and high. For a hundred apples put `kit.ball_mesh(10)` into `meshes` and draw it as `.Own(0)`: 80 triangles each.

**What it is made of:** `stuff` on a thing, or `p.of(.Stone)` right after `p.box(..)` and the like: `Stone`, `Brick`, `Tile`, `Wood`, `Metal`, `Rust`, `Sand`, `Earth`, `Grass`, `Snow`, `Cloth`, `Limestone` (pale and even, for paving and columns; also by the name sandstone), `Leaves` (treetops, bushes, hedges: green all round, while `Grass` is ground, green on top and earth on its sides). Cracks, joints, boards and scratches are worked out in metres; `color` stays the colour. In a model the material's name does it: anything with `stone`, `brick`, `wood`, `rust`, `steel` and so on in it, as long as the material has no pictures. On the low level the finest layers and the relief are left out. A `match` over `kit.Stuff` should have a line `_ => ..`: later versions bring more names.

`Limestone` and `Leaves` are more than that: the engine brings real pictures of them, made with Bloodshot, and lays them on every box, ball, column, own shape and material of that name, two metres and one metre large, without a seam. There is nothing to load or to name. Equal things side by side show the same spots; `seed: 1`, `seed: 2` and so on give each another part of the picture, so keep the number with the thing. `p.pictured = false` brings the worked-out patterns back.

**Plants:** a hedge that is only a box with a pattern has the outline of a box. Make a rough body and grow leaves on it, both in `meshes`: `let body = ..` and `kit.leaves_on(body, kit.Leaf { long: 0.25, many: 60.0 }, 7)`. Draw the body with `stuff: .Leaves` in a dark green, the leaves at the same place with `stuff: .Leaves`, `thin: true`, `color: kit.rgb(0xFFFFFF)` and `casts: false`: the body throws the shadow, and the sun shines through the leaves. `kit.ivy_along(mut m, path, out, leaf, seed)` grows ivy along a wall, `kit.tuft(..)` grass in a joint or on a meadow. A leaf is two triangles (`fine: true` makes it four, rounder, for what stands right in front of the camera), and one call grows at most 200,000 of them. So make a second mesh for what is far away, with leaves twice as long and a fifth as many, and make a long hedge out of several pieces, so that those out of sight cost less.

**Wind:** `p.wind = kit.Wind { way: kit.vec3(0.9, 0.0, -0.4), strong: 0.6 }` lets gusts run through everything that has a `sway`: so many metres its loosest twig goes when `strong` is 1. 0.1 to 0.15 for grass and ferns, 0.25 for an oak, 0.6 for a birch. Shadows of the sun and of lamps sway along. What sways little sways fast, as on real plants: grass 1.4 times a second, a tree with 0.25 half as often, one with 0.5 every three and a half seconds. Each plant and each branch has a time of its own, and the graphics card works it out, not the game. Which part moves how much stands in the shape:
- `kit.tuft(..)` says it by itself. `kit.leaves_on(..)` and `kit.ivy_along(..)` don't: they stand still.
- An own shape: `m.blown(corner, bend, loose, cluster, flutter)`. `bend` is how far the corner goes along when the whole plant leans, 0 at the ground and 1 at the farthest tip. `loose` is how much it swings with its own branch, 0 where that leaves the trunk; `cluster` is the branch's number, below 64. `flutter` is for the tips of leaves. All but the number go from 0 to 1.
- A model **without pictures**: `TEXCOORD_0.x` is `bend`, `TEXCOORD_0.y` the cluster's number plus `loose` (up to 0.98), and the fourth of `COLOR_0` is 1 minus `flutter`. What hangs on something shares at least one corner with it exactly: the same place, and the same bend, looseness, cluster and flutter. A leaf that begins in the middle of a twig's triangle moves otherwise than the twig does there, and slips off it. A model with pictures stands still, for its channels say something else.
- Leaves in a model: a material called `thin_leaves` lets the sun through and gets no pattern.
- The game asks how strong it blows somewhere: `wind.at(place, p.time)`, for the sound of it or for leaves that fly. It never changes the rules by itself.

**Leaving out what isn't seen:** the kit draws everything that `draw` adds, behind the camera too. A game with thousands of things leaves out what is beside the picture: `p.aspect` says how many times as wide as high it is. Keep what throws its shadow into the picture from outside. `draw` goes by its own camera: a picture from somewhere else, `orc see --from`, has holes where the game left something out.

**Shadows while one walks:** how far the sharpest shadows reach is chosen by what stands near, in big steps, and in a wood one would see them change. `p.shadow_reach = 14.0` holds it, metres, 4 to 64.

**Old stone:** `stuff: .Limestone` with `old: true` (or `p.old()` after `p.of(.Limestone)`) is pale stone that has stood outside for long, with rain streaks, lichen, dirt in its corners and moss on what looks up. Without `old` it is the same stone, kept clean. Old limestone is worked out by the shader and asks for no picture.

**A corner's own colour:** `m.painted(at, normal, kit.rgb(0x4F7233).light())` instead of `m.corner(at, normal)`; it is multiplied with the thing's `color`.

**A helper for an own shape** is a `fn` beside the one that builds it, not a closure in a `let`, which cannot use the local values of the function around it: `priv fn at(first: u32, wide: u64, row: u64, col: u64) -> u32 { first + (row * wide + col).to_u32() }`, called as `m.join(at(first, wide, r, c), ..)`. More in `../docs/blood.md`, point 14.

**Which mesh is which:** `.Own(3)` is the fourth in `meshes`: its number is its place. New ones go to the end, because one put in the middle moves all others. There may be hundreds, and one with nothing in it does no harm: it isn't drawn. What costs time is how many different ones are in one picture, for each is a draw of its own, and how many triangles they have.

**Water:** `p.sea = .Some(kit.Sea { level: -1.0 })` is a sea up to the horizon, with waves, foam where something stands in it, the sky and the sun on it. `clear` says how far down one sees the ground, and `foam` (0 to 2, default 1.0) controls shore foam (`0.0` for a calm brook or pond). It is only a picture: whoever falls in is the game's business.

**Speed (dynamic resolution):** played in a live host (such as the built-in browser runner) on `medium` without `?level=`, the kit scales internal 3D rendering height live across eight steps capped at up to 432p to 1760p (beginning on the third step, up to 680p, alongside shadow/lamp detail and SSAO from that step upward), richer while the graphics card has room to spare and cheaper when pictures come too late (`pace.blood`). HUD words (`p.words`) stay sharp at screen resolution, and it changes only the picture, never the game. Whoever puts `?level=low`, `medium` or `high` into the address gets that fixed level and nothing else, and so do `orc see`, `orc check` and `orc speed`. On a live page, `window.orcTook` exposes `{ between, work }` (milliseconds since the previous picture, and milliseconds until the card reported it done; set with `?level=` too; for looking, may change).

**Mirrors:** smooth metal and glass mirror the sky with its clouds or nebula and the ground's colour. Inside a closed hall, ship or cave, name a 2:1 picture of all round in `about`: `.reflection("hall.jpg")` (PNG or JPEG below `assets/`, ahead in its middle and straight up along its top, with a line in CREDITS.md), and choose it in `draw`: `p.reflect = .Some(kit.Reflect { map: 0 })` (with `mix`, `bright` and `yaw`). Without `p.reflect`, or with `mix: 0.0`, mirrors show the sky again. Only a wet floor mirrors moving things live, see below.

**Lamps:** what glows lights what is near it, by itself, so a gate, a flame or a lamp in a model needs nothing more. The light grows with the size of what glows: a small lantern that is to light the ground needs a lamp beside it. `p.lamp(at, color, reach, bright)` is for light without a body; reach in metres. With `bright` 1 its light has half its greatest strength 2.5 m away, with 2 at 3.6 m and with 4 at 5 m; it ends at `reach`, so make that at least twice as far. In a figure's hand it is `p.lamp_on(g.man, "hand.L", kit.Lamp { .. })`, because only the picture knows where the hand is; its `at` is by the same axes as in `p.hangs`. Put it 0.2 m further out from the body than the lantern, or the outer side of the arm stays dark. The sixteen lights that count most for what the camera sees are used, twelve on the medium level and four on low. They throw no shadow unless they are told to.

**What the camera can't see** isn't painted: neither in the picture nor in a wet floor's mirror, and you do nothing for it. Figures are tested in their pose, except those with changes of shape (morph targets), which are always drawn. It goes by whole things: a level that is one large mesh is always painted whole, so make it out of pieces of a room's or a street corner's size. Whatever you put into the picture still throws its shadow and its light from behind the camera, so leave that in: what is too far away for its shadow to fall near the camera is left out of the shadows by itself. `orc see` says how many things were in sight, `5/220 things in sight`.

**A light that must not go out:** many things that glow near the camera can push a lamp out of those four on the low level, a red warning light too. `priority: true` on a `kit.Lamp` keeps it: lamps with priority come before everything else, and of more of them than there is room for, those that count most for what the camera sees. A lamp with `casts: true` has priority by itself. A lamp whose reach lies wholly behind the camera keeps no priority place, so torches in another room don't push out what is seen. For the other side, `lights: false` on a `kit.Thing` or a `kit.Actor` keeps its glow and its bloom, and lets it light nothing: panels, signs and screens that are only to be seen. A glowing model is up to six lights; with `lights: false` it is none. `orc see` shows how many lights were kept, how many were left out, and whether any with priority were left out.

**Lamps that throw shadows:** `p.lamps.push(kit.Lamp { at, color: kit.rgb(0xFFA048), reach: 5.0, bright: 1.5, casts: true })`. A flame in a room looks real only with them: the pillar beside it darkens the wall. At most two such lamps on the low level, eight on the medium one and twelve on high; any more light without shadows. **A lamp's light goes through whatever has `casts: false`, walls too,** so a lamp near a wall also lights the next room: put a dark box with `casts` behind the wall. Give `casts` to those that stand nearest to something. What is nearer to the lamp than `clear`, 0.15 m and never more than half of `reach`, throws none, so that a lantern's own glass and handle don't darken the room: make it larger if they are. A thing with `casts: false` throws none here either; use that for floors, outer walls and flames. Let a lamp stand still if it can. Its `bright` and `color` may flicker for nothing, but when it moves, all of its shadows are drawn again, and when something moves in its light, that side is. Seen by `orc see --level medium`, for low shows only two.

**Wet floor:** `p.wet = .Some(kit.Wet { level: 0.0, much: 0.45 })` lays water on the flat floor at that height: damp stone that mirrors softly, and puddles that mirror sharply. `much` goes from 0, dry, over 0.3, damp with a few puddles, to 1, all under water. Nothing has to be done to the floor itself, but only what lies within 3 cm of `level` and looks up is wet, so steps and slopes stay dry, and there is one such height in a picture. Things, figures and the sky are mirrored; sprites and glass are not, so a flame should be a shape with `glow` and not only a sprite. On the low level, and while the kit keeps the picture cheap because pictures come too late, the floor is as wet but mirrors only the sky. It is only a picture: whether one slips is the game's business.

**Light beams:** `p.beams = .Some(kit.Beams { much: 0.15, reach: 18.0 })` makes the air dusty where the sun or the moon shines into it, so that beams stand below a hole in a roof, a window or treetops. `much` 0.1 is a clean hall, 0.15 one with a fire in it, 0.4 thick smoke. From 0.2 on a whole room looks as if milk were in it. `reach` is how far from the eye they are looked for: as short as the room is long, for the same few looks are spread over it. They follow `sun` and `sun_color`, and stand only where that light has something that throws a shadow round it: a roof of boxes with holes, never one large picture of a sky. Without sunlight there are none, and they cost nothing. The air outside the room is lit as well, so any gap shows as a bright blue line, mostly along the foot of a wall: lay a dark box under the floor that ends behind the walls. The light of lamps doesn't show in them, and they aren't mirrored in a wet floor.

**What these two cost:** a wet floor paints all that stands on it a second time at half the size, and beams look for the sun many times for every fourth pixel. Together they can take a large part of a picture's time, most on a slow graphics card. So use them where they are seen, and not in every scene.

**Sparks, smoke, dust, trails:** `p.burst`, `p.stream`, `p.trail`, `p.ring`, `p.motes`, and `p.debris` for thousands of tumbling pieces of one shape, all in `effects.blood`. They are worked out from an age or from `p.time` and a named seed, so there is nothing to keep, and the rules can't depend on them.

**In-world text:** `p.sign(kit.Sign { at, turn, wide: 0.6, high: 0.2, color: kit.rgb(0xE6F5FF), back: .Some(kit.rgb(0x0B1520)), glow: 1.2, text: "101.3 kPa" })` puts a depth-tested text surface in 3D space, for cockpit gauges, airlock readouts and panel labels. At rest (`Turn {}`) it stands upright facing `+z` with right along `+x` and up along `+y`; set `at` a few millimetres in front of its panel. Opaque geometry in front of it occludes it cleanly, and every character uses the same tabular advance width so live numeric readouts never jitter. `size: 0.0` fits the text inside `wide` and `high`. Printable ASCII (32..126), newlines and `°` are drawn; any other character shows as `?`. More than 16,000 letters and panels in one picture stops the game. `back` isn't lit by the room's light, so a pale one shines in a dark hall; a sign below the sea's surface is drawn over the water without its colour, and signs aren't mirrored in a wet floor.

**Light and air:** `sun` (where it stands), `sun_color`, `sky` (straight up), `horizon`, `shade` (how much light comes from everywhere: 0.15 in space, 0.45 on a clear day, 0.8 under clouds), `haze`, `clouds`, `exposure`, `bloom`, `vivid` (1: darker darks and fuller colours), and mist that lies low: `mist`, `mist_level`, `mist_high`. Below `mist_level` it gets thicker still, up to 20 times: put the level on the lowest ground one sees. In space: `stars: 1.0`, `nebula: 0.7` with `nebula_color`, dark `sky` and `horizon`. A night on the ground: `shade: 0.3`, `sun_color` 0x4A5F8C as the moon, `sky` 0x060A18, `horizon` 0x141D33, `stars: 0.7`, and lamps for what matters. In a closed room `sun_color` 0x000000: then the sun's shadows aren't worked out at all, and `sky` and `horizon` are the colour of the room's own dim light, not of the sky outside.

When model and figure textures exceed the graphics budget, the least recently seen files keep only a copy up to 64 pixels across. Returning to a room brings the full textures back automatically. If a file can't be loaded then, its small copy stays, the game goes on, and it is tried again later.
If the current picture alone goes over budget, the largest textures lose detail first, down to 512 pixels on the long side. A page at default quality may retry once at low before play if the card runs out of memory. It never restarts in play or with an explicit level.
