# What a game exports

Any host that speaks this contract — today the built-in WebGPU browser runner, `orc see`, `orc play` and `orc check` — can run any game that exports these functions. Contract version **1**. This file is the one place where it is written down. A native desktop or other host (none ships in `orc` yet) is meant to run the same games without changing game code by calling these exports and playing the same drawing command stream and WGSL shaders.

**The game never sees a clock.** The host calls `orc_step` sixty times for each second of game time, and drawing changes nothing. So the same seed and the same input give the same numbers and the same picture.

For the built-in browser runner and `orc`, a game builds to one WebAssembly module without imports:

```sh
blood build game --release --emit cdylib --target wasm32-unknown-unknown -o game.wasm    # orc does this for you
```

Blood drops the `@export`s of a fetched package, so they stand in a small entry file in the game's own package, `game/web.blood`. `orc new` brings it.

## How the calls work

- `h` is the game: a `std.hot` box, `u64` in Blood and `BigInt` in JavaScript.
- A slice is two arguments: where it begins and how many items it has.
- A function with `out` returns the full length. If that is more than `out` holds, nothing was written and nothing was used up; the host calls again with more room.
- A trap (overflow, a bad index) ends the game. The tools report the step and the input that led to it.

## Every game has these

| Export | What |
|---|---|
| `orc_abi() -> u32` | `1`, the version of this contract |
| `orc_about(out: [u8]) -> u32` | JSON, see below: the game's name, its actions and what the mouse does |
| `orc_new(seed: u64, level: u32) -> u64` | A new game. `level` is the picture quality: 0 low, 1 medium, 2 high |
| `orc_step(h, held: u32, look_x: f32, look_y: f32, point_x: f32, point_y: f32, wheel: f32)` | One step of 1/60 second |
| `orc_draw(h, width: u32, height: u32, between: f32)` | Writes the commands for one picture. `between`, 0 to 1, is how far the screen is from the last step but one to the last one; the tools always give 1 |
| `orc_commands(h, out: [u8]) -> u32` | The command stream, with the codes of `commands.blood` in the engine's package `render` |
| `orc_clear(h)` | Empties the stream. The host calls it once it has played it, after a picture and also between two files or jobs when what they bring is large |
| `orc_numbers(h, out: [u8]) -> u32` | What the game says about itself, see below |
| `orc_camera(h, out: [f32]) -> u32` | 11 numbers: eye x y z, ahead x y z (length 1), up x y z, the lens up and down in radians, the near distance. The free camera while one is set |
| `orc_problem(h, out: [u8]) -> u32` | Why the game can't go on, in a sentence. Nothing while it can |
| `orc_free(h)` | Ends the game and gives its memory back |

### Actions

```json
{"name": "Three Moons", "mouse": "none", "actions": [{"name": "thrust", "keys": ["Space", "KeyW"]}, {"name": "restart", "keys": ["KeyR"]}]}
```

- Up to 24 actions. Bit `i` of `held` is on while action `i` is held. A tap shorter than a step is held for one step. What is newly pressed the game finds out itself, from the step before.
- `keys` are the browser's `KeyboardEvent.code`, or `Mouse0`, `Mouse1`, `Mouse2` for the mouse's buttons. The page uses the keys, written plays use the names. `ShiftLeft` and `ShiftRight` work directly; by default the page ignores `ControlLeft`, `ControlRight`, `AltLeft`, `AltRight`, `MetaLeft`, `MetaRight` and any key pressed while one is held so browser shortcuts stay intact.
- `"modifiers": true`: lets the page deliver bound `Control*` or `Alt*` keys (and other bound keys pressed while one is held) to the game. Unbound shortcuts (`Ctrl+R`, `Ctrl+L`, `F5`, `F12`) and all `Meta*` combinations stay browser/OS-owned. Avoid binding `Control*` alongside `KeyW`, `KeyT` or `KeyN` because normal browser tabs still close or open tabs on `Ctrl+W`/`Ctrl+T`/`Ctrl+N`. Without the entry nothing changes.
- `mouse`: `none`; `look`, then the page takes the mouse and `look_x`, `look_y` are the radians it turned in this step, right and up; `point`, then `point_x`, `point_y` are where it is, -1 to 1, right and up.
- `"even": true` beside `point`: `point_x` has the same measure as `point_y`, halves of the picture's height, so in a window 16 to 9 it goes from -1.78 to 1.78. Without the entry nothing changes.
- `"touch": true`: one finger is enough for this game. The page then doesn't say on a phone that it needs a keyboard, the first finger is `Mouse0`, and `point_x`, `point_y` are where it is before `Mouse0` counts as held. Other fingers are passed over. Without the entry nothing changes.
- `"thumbs": [1, 2]`: a stick and keys on the screen, for several fingers, while fingers play. The stick is there when an action uses a direction of the pad, and appears where a thumb comes down on the lower left. The numbers are the actions that get a key, each once, six at most, the first the largest; a key shows its action's name. With `mouse` `look` a finger beside them turns the view; else it is what it is without the entry. The page then doesn't say on a phone that it needs a keyboard. Without the entry nothing changes.
- `"font": "NAME.ttf"`: the letters for the texts of `orc_words`, a .ttf below `assets/`, named as `orc_want` names files. The page has it before the first picture, or begins with its own letters when it doesn't come. Its own also stand in for signs that the file hasn't. Without the entry nothing changes.
- `"later": true`: some of the game's files may come while one plays. Then `orc_waits` has to be there, and without it the game is refused. Without the entry nothing changes.
- `"saves": "three-moons"`: the game keeps something between two visits, under this name: 1 to 64 small letters, digits and `-`. It then has `orc_save` and `orc_load`, see "Saves". Without the entry nothing is kept, and the page never looks for a save.
- `"scenes": ["crowd", "boss"]`: optional list of named scenes for looking, measuring and testing. At most 32 unique names, each 1 to 64 printable characters with single spaces inside, no space at either end and no `#`. Without the entry nothing changes.
- `wheel` is in notches, up is positive.
- Starting again is an action of the game, so that a written play can test it.

### Numbers

One `name value` a line, always in the same order:

```
state playing
score 3
ship.x 12.5
```

- The first line is `state`, one of `playing`, `won`, `lost`, `menu`.
- Names are letters, digits, `_` and `.`. Values are numbers with at most four decimals, never with an exponent, or `true`, `false` or one word.
- A number that is infinite or none at all goes to `orc_problem`.

### Pictures

The stream's shaders are WGSL, with the entry points `vs` and `fs`.

## A game may have these

The tools look whether they are there.

| Export | What |
|---|---|
| `orc_auto(h, out: [f32]) -> u32` | What the game's own simple player would do next: 6 numbers, the arguments of `orc_step` in their order. `orc play --auto` hands them to `orc_step` |
| `orc_scene(h, name: [u8])` | Sets up one of the named scenes from `orc_about`. Called once right after `orc_new`, before the first step, picture or file load. A published page ignores `?scene=`, and hosts save nothing while a scene is active (`game.scene` in the browser runner) |
| `orc_free_camera(h, x, y, z, to_x, to_y, to_z, lens: f32)` | Draws from there until it is called with `lens` 0. The lens is in radians, up and down, as in `orc_camera`. Only for looking: it never changes the numbers |
| `orc_took(h, between: f32, work: f32)` | How long pictures really take, told by the page once a picture: milliseconds since the picture before, and milliseconds from handing a picture to the graphics card until it was done (the latest one known, 0 before the first). The game may make its picture cheaper or richer by it, never its numbers. Not told after a pause (a hidden page, or 1500 milliseconds and more between two pictures), and not when the address names a `?level=`. Of the tools only `orc play` calls it, in its second run, to see that the numbers stay the same. On a live page, the browser runner also sets `window.orcTook = { between, work }` on every non-paused visible frame (with `?level=` too; for looking, may change) |
| `orc_calm(h, on: u32)` | 1: the player wants less motion, by the button on the page or by their system's own setting; 0: no longer. The page tells it before a picture, when it changed. The picture may leave out what shakes; the numbers never follow it. Of the tools only `orc play` calls it, in its second run, to see that. Without this export the page has no button for it |
| `orc_words(h, out: [u8]) -> u32` | Text and boxes on top of the picture, see below |
| `orc_draw_stats(h, out: [u8]) -> u32` | JSON of what the last `orc_draw` drew, for `orc see`, `orc speed --prices`, and live `?stats` / `window.orcStats()` (for example `{"lights": {"selected": 4, "total": 5, "rejected": 1, "prioritySelected": 1, "priorityRejected": 0, "cap": 4}, "things": {"total": 5, "seen": 5}, "items": [{"name": "box", "buffers": [1000], "instances": 3, "triangles": 36}]}`). All fields are optional, and reading it never changes the game (`items` lists each placed shape/model/figure and its slot-0 vertex buffers; `orc speed --prices` ranks and covers items by nonzero draws actually submitted across all passes in the frozen command stream). On a live page, `window.orcStats()` returns a detached `{ fps, between, work, stepMs, drawMs, passes, draws, instances, triangles, lights, memory: { textureBytes, screenBytes, bufferBytes, wasmBytes, waitingBytes, peakWaitingBytes, heaviestModels } }` snapshot (`waitingBytes` is `max(command bytes, retained job-result bytes)` sampled immediately before `draw()` at panel cadence when `?stats` is active or live on demand; `peakWaitingBytes` is the largest `Host.run` hand-over); adding `?stats` to the URL shows a non-interactive top-right overlay updated at most every 250 ms |
| `orc_inspect(h, mode: u32, out: [u8]) -> u32` | Opt-in read-only scene snapshot for `orc see --inspect` and `--debug`. `mode` 1 arms capture for the next `orc_draw` (recording placed camera, flags, things including held items, animated actors, ranked lights with exact shadow slots, optional `debug_solids`, and top triangle contributors); `mode` 2 reads the captured JSON without changing the game or GPU state; `mode` 0 disarms capture and clears the cached JSON |
| `orc_want(h, i: u32, out: [u8]) -> u32` | The path of the `i`-th file it needs, below `assets/`; nothing when there are no more. A path that begins with `engine/` is one of the engine's own files: `engine/surfaces/NAME.glb` is a picture of a surface that comes with the package `plain`. It may ask at any time, also for one more after it gave nothing. The page holds the first step and the first picture back until all it asks for at once has been answered and its jobs are done. When nothing at all arrives for 20 seconds, it begins with what is there. A path may be asked for again under a new number to restore textures |
| `orc_file(h, i: u32, ok: u32, bytes: [u8])` | That file. `ok` is 0 when it didn't come. In the tools it comes before the next step |
| `orc_spare(h, out: [u8]) -> u32` | Optional JSON array of model and figure file names the picture at this step does not use (paths as for `orc_want`). For suggestions in `orc check` only. Reading it never changes the game |
| `orc_waits(h) -> u32` | How many files the last `orc_draw` lacked that may come later; that picture has no commands that draw. As long as it isn't 0, the page makes no step, keeps the picture before, draws again at every turn and says "Loading" after a moment. After 20 seconds in which nothing at all arrives it stops the game with a sentence. The tools bring every file before the next step and draw such a picture again, so nothing of it is ever seen in a play or by `orc see` |
| `orc_job(h, out: [u8]) -> u32` | Work for another thread, one job at a time; nothing when there is none |
| `orc_run_job(job: [u8], out: [u8]) -> u32` | Does it. Called in an instance that knows nothing of the game |
| `orc_job_done(h, result: [u8])` | Its result. In the tools: at once, in order, before the next step |
| `orc_sounds(out: [u8]) -> u32` | The sounds there are, see below. Needs no running game |
| `orc_sound(i: u32, out: [f32]) -> u32` | The samples of the `i`-th one, a minute at most. Needs no running game: the page calls it in a worker of its own |
| `orc_heard(h, out: [u8]) -> u32` | What the last step asked to be heard. It stays until the next step, and reading it changes nothing |
| `orc_save(h, out: [u8]) -> u32` | What is to be there again at the next visit, see below. Nothing when there is nothing to keep. Reading it changes nothing |
| `orc_load(h, bytes: [u8]) -> u32` | The same back, once, before the first step. 1: taken. 0: refused, and then the host goes on with a new game that hears nothing of it |

A game has all three for sound or none of them. One without is silent. It has both for saves or neither.

### Sound

`orc_sounds` gives JSON, in the order of `orc_sound`: `[{"name": "pass", "loops": false, "vary": 0}]`. A name begins with a small letter and has only small letters, digits, `_` and `-`; each comes once. `vary` is how far the pitch may differ from one time to the next, 0.03 for three hundredths. One that comes from a file has `"file": "rain.wav"`, too: a .wav or .mp3 below `assets/`, named as `orc_want` names files. The host fetches it once the game stands and reads it itself, and `orc_sound` gives nothing for it. A loop from a file may have `"from": 0.12, "long": 55.38`: only that part goes round, both in seconds, `long` 0.2 at least, and the file has a tenth of a second more of the same before and behind it. A sound that must be ready from the first moment may have `"preload": true`: the page fetches and reads it behind the loading page before the game begins, instead of waiting for the first sound. A sound may name its mixer channel with `"channel"`: `"sfx"` (the default when left out), `"music"`, `"dialogue"` or `"ambient"`. Without the entry nothing changes. `orc publish` wants a line in the game's CREDITS.md for each sound, model, picture and font in `assets/`. The samples are 32-bit numbers from -1 to 1, 48,000 a second, one channel. A loop has to go on at its beginning without a seam. After the sounds there may be some `{"name": "hit", "wrong": "loop"}`: what the game's `about` asks of a sound and can't be, `loop` (one that goes on made into one that sounds once, or the other way), `own` (one of the game's own retuned), `like` (built on one of the game's own), `preload` (`about` asks to preload a sound that isn't there) or `channel` (`about` puts a sound on a channel that isn't there). The page passes them over, `orc sound` and `orc check` tell them.

`orc_heard` gives one thing a line. The host reads it after every step:

```
play NAME LOUD PITCH                once
play NAME LOUD PITCH X Y Z REACH    at a place in the world, and how far it is heard, in metres, 1 or more
hold NAME LOUD PITCH                a loop; it fades out after a step that doesn't hold it. A place may follow, too
mix CHANNEL LOUD                    loudness for sfx, music, dialogue or ambient in this step (0 to 1; 1 when left out)
wrong NAME WHY                      number: one of its numbers is infinite or none (NAME is mix.CHANNEL for a bad mix);
                                    play: a loop was played; hold: one that sounds once was held; none: there is no such
                                    sound; many: it was one more than a step may ask for
```

- `LOUD` is 0 to 1, `PITCH` 0.1 to 4, 1 as made.
- `mix` holds for the step that writes it (last line for a channel in a step counts, and a step without one means 1), so restarting a game leaves no channel turned down. A `mix` line alone does not count in `sound.NAME` and does not wake or mute sound.
- The page passes over a name that doesn't exist and a `wrong` line. The tools call both a fault, and a line that hasn't this form.
- The same name played twice in a step is heard once, the louder one. At most 24 one-shot sounds are heard at once; the faintest that isn't on `dialogue` ends first (and only among 24 `dialogue` voices the faintest `dialogue`). A new sound that finds no place isn't started and counts as dropped in `window.orcSound.stats()`. Loops don't count toward the 24.
- While any `dialogue` voice (one-shot or held) is audible (`level * dialogue_mix > 0.02`), the host smoothly ducks `music` and `ambient`, and brings them back up once no audible `dialogue` remains. Live playback and offline film mixing (`orc see --film --sound`) apply the same channels, priority and ducking.
- The host says when sound may begin: after the first key or click, never in a hidden page, and not while it is muted. Once the game has asked for a sound, M mutes and unmutes, and the page remembers it. In a game that has `KeyM` in one of its actions, M is the game's, and there is no other way to mute it. Nothing of that comes back to the game. On a live page, `window.orcSound.stats()` counts how many sounds were asked for, started, dropped as late or unavailable.
- In plays, `sound.NAME` is how often the game asked to begin a sound so far, after combining duplicates in a step and counting each new loop start: it follows `orc_heard`, never the browser's sound device, so plays stay the same on every computer. So no number of the game may begin with `sound.`.

### Saves

UTF-8, at most 200 KiB. The kit writes and reads it (`kit/save.blood`): a head, one `name value` a line, and how many there were:

```
orc-save 1 2
level 3
best 12.5
end 2
```

- `1` is this form and `2` the version in the game's `.saves("three-moons", 2)`. The kit refuses what is cut off, has another form, comes from a newer version or has a name twice.
- `wrong NAME WHY` in place of all that: the game's progress can't be kept as it is. `number`: that number is infinite or none; `name`: a name with other signs than letters, digits, `_` and `.`; `twice`; `many`: more than 4096; `sign`: a text with a line end or a sign that can't be seen; `large`; `about`: `about` has no `.saves`. The host keeps the older save, and the game goes on.
- **A save is never to be trusted.** Whatever it is, the host begins a game: `orc_load` may answer 0 or end in a trap, and then it takes a new instance and never gives it that save.
- The browser runner keeps it in the player's browser (`localStorage`, under `orc save three-moons`): it looks once a second, and when the page is hidden or left, and writes when something changed. Nothing is written for a game that gives nothing, and the older save stays. What was refused lies under `orc save three-moons refused`, the last one only. So does a save that ended the game within its first ten seconds, or held the page for ever in its first picture or step, twice in a row.
- `?seed=` begins that game from its beginning: nothing is read and nothing written. The tools never read or write one, so plays stay the same.

### Text, boxes, icons and images

UTF-8, one thing a line, drawn in this order, later ones on top:

```
box CORNER X Y W H ROUND RRGGBBAA
text CORNER X Y SIZE RRGGBBAA the words, to the end of the line
icon CORNER X Y SIZE RRGGBBAA PATH
image CORNER X Y W H FILE [DIM]
```

- `CORNER` is `tl t tr l c r bl b br`: top left, top middle, and so on to bottom right.
- All lengths are in hundredths of the picture's shorter side, never in pixels.
- `X` and `Y` go inwards from that corner or edge; from a middle they go right and down. The same point of the box, text, icon or image is put there: `tr` puts its top right corner, `c` its middle.
- `SIZE` is the height of the line or the side of an icon; `W` and `H` are the width and height of a box or image. Colours are sRGB with alpha.
- `PATH` is SVG path data on a 100 x 100 field (`fill-rule="evenodd"`): only the letters `MLHVCSQTAZ` (upper or lower), digits, space, comma, point and minus, at most 1,500 signs. Other signs are refused (`kit.Words.icon` leaves them out and reports a problem).
- `FILE` is an image below `assets/` matching `[a-z0-9_/-]+\.(webp|jpg|png)`, with an optional `DIM` from `0` to `1` (`1` full, omitted means `1`, e.g. `0.35` to darken and desaturate unavailable skills). The page draws it as a reused `<img>` (`alt=""`), leaves a missing or unreadable file blank after noting it once, and serves it from inside the page in a one-file build.
- The page sets texts as plain text, icons as an SVG `<path>` via `createElementNS`, and images as `<img>`, never as HTML. Older hosts that do not know `icon` or `image` lines refuse them in `orc_words`.

## A game's folder

```
workspace.blood    the compiler's version and the members
game/              the package `game`: package.blood, game.blood, web.blood (the exports)
engine/            copies of the engine's packages; `orc new` puts them there, nobody edits them
assets/            files the game asks for
plays/             written plays, one FILE.play each
AGENTS.md
```

A starter in this repository is the same without `engine/`.
