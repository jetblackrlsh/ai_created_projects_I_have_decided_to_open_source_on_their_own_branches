# Blood Emerald City
Dream Anime 3D • Single player • Desktop • ORC BLOOD 0.6.0

Open `index.html` in a current WebGPU-enabled Chrome browser. Double-click the file or drag it into Chrome. Use a wide window. Everything is local, including six skippable scenes with the original audio and English captions. The game contains flashing fantasy combat.

## Quick start
Use 1 through 4 at the title or during a fight. Enter starts Story, F jumps straight to Arcade. Press Enter at a briefing to fight. During a movie, click to pause or resume, choose CC to toggle captions, or press Enter, Escape or Space to skip. M mutes the sound.

Move with WASD or the arrow keys. Hold Space or J to attack the nearest enemy automatically. Move into range to land the blow. A closing red ring marks where an enemy will strike. Move away or tap left Shift or K just before it closes. Without movement input you dash backward. Red lanes stretch across the entire arena, so dodge across them. A last-second dash through an attack adds charge and bonus points.

Land attacks to build energy. Press E or L at 100% to unleash a special. Holding the key fires when charged. Your team shares health, meter and streak. Swapping is free between specials. R restarts the current fight from its checkpoint, T returns to the title. Story and Arcade share a local high score when browser storage is available.

## Fighters
1. Jet wields a rainbow blade. Every third consecutive strike sweeps nearby enemies. Porta warps into range and sends a ring of blades through the target.
2. Muse Nova attacks from across the roof. Summon the Holy Fighter for a starlight cross and a heavy counter.
3. Savannah hits groups with the Death Sword. Death Army summons vampires, stuns the opposition and restores two health.
4. Tecton hits hard at midrange with twin axes. Phase Axes has the highest base burst damage.

## Campaign
Clear four vampire waves. Then defeat the Alpha Omega four times, including each round’s remaining guards. His attacks expand from lunges to aerial slams and shock waves. His guard reduces basic damage below half health unless stunned. Specials bypass guard. The film’s corresponding hero gets 25 extra special damage in each duel, in order Jet, Tecton, Savannah, Muse. All characters can clear any fight. The ending follows the original dream through Jet’s return to the Predicticon.

## Build from source

Use Git, Node.js 22 or newer and Python 3. From the root of this branch in a clean checkout, run the following in a POSIX shell. Setup downloads the pinned ORC BLOOD toolchain. The unpacker restores the six film clips from the supplied HTML without executing it.

```sh
sh project/art/setup.sh .
cd project
python3 art/unpack.py
../orc check
../orc play win
../orc play lose
../orc play arcade
../orc publish --one-file
python3 art/pack.py
```

Open `rebuilt.html` for the cinema edition, or `publish.html` for the engine export without films. Keep `index.html` until after unpacking.

The simulation, drawing and HUD are in `game/`. The `plays/` directory contains deterministic replays. The supplied models and sound files in `assets/` are ready to use. Characters have separate moving limbs and weapons with fixed face poses.

To regenerate models, run `python3 art/models.py` then `node art/geometry.mjs engine/art/sculpt.mjs art/parts.json .` inside project. The optional music and effects generator `art/audio.py` needs NumPy. The media extraction manifests document the original 24 fps film cuts and voice takes. Only re-extraction from the original production files needs those separate masters and FFmpeg.

See [credits](CREDITS.md) for the film and engine notices.
