# Old Stomping Grounds • Arcade

Open **index.html** in desktop Chrome with WebGPU and hardware acceleration enabled. The game is self-contained. No network or local server is needed to play. Use a landscape window and a keyboard.

Press **Enter** to begin. Between stages the film plays automatically. Click the movie to pause or resume. Enter, Space, Escape or the Skip button jumps to the briefing. Press Enter again to start that stage. M toggles sound, R retries the current stage and T returns to the title during gameplay.

## Four stages

1. **Roundabout Rush** — Tap A/D or Left/Right for a lane change, or hold to cross two lanes. Follow 18 green gates through three speed zones. Space adds speed and 75 bonus points per gate. Marcus gets his ticket in the film.
2. **Coffee Break** — Hold S or Down until the punch lands, then tap Space on COUNTER. Land six counters across three opponents.
3. **Hold Your Ground** — Aim Ben with A/D. Tap Space when PARRY appears, release and tap again on JAB. Complete nine exchanges. Turning early gives you the entire parry window.
4. **Dragon Fire** — Run to the glowing tile and hold S for two blasts. Tap Space on OPEN to catch the third with the umbrella. Hold D and tap Space on each of three THRUST cues.

Four health points per stage. Every success pays 100 plus 25 per consecutive success up to an eight-hit bonus. Damage breaks the chain. A successful final action banks an extra 100 per remaining health point. Retry restores the previous stage's bank. Scores last for the current run.

## Rebuild

The checked-in game runs as a single HTML file. Building from source requires Git, Node 22+, Python 3 and the pinned ORC BLOOD toolchain. From the branch root run these commands in order.

```sh
sh project/setup.sh .
cd project
python3 art/unpack.py
../orc check
../orc play win
../orc play lose
../orc publish --one-file
python3 art/pack.py
```

The unpacker restores the original MP4 files from the playable page. Keep that page in place until the clips are extracted. The stock export is `publish.html`. The packer creates `rebuilt.html` with movies and skip controls. Game rules and drawing live in `game/`, replay tests in `plays/`, and the models and sound files in `assets/`. Optional art generators reference the separate film production workspace. The normal build uses the supplied assets.

See [credits](CREDITS.md) and the engine's licensing files.
