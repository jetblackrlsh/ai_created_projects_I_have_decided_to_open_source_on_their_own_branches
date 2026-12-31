# Hookhorn • The Last of the Dragon Clan
ORC BLOOD 0.6.0 • Arcade edition 1.0 • Desktop • Single player

Open `index.html` in WebGPU-enabled Chrome. The file includes the game, music, voices, English captions and six film clips. No server needed. Use a landscape window and click the game if the keyboard is inactive. The game includes flashing combat effects and fantasy violence.

Enter starts Story. A starts Arcade without movies. After each briefing press Enter. In the films, click to pause or resume, use CC for captions and press Enter, Escape or Space to skip. M toggles sound. R restarts the current stage, T returns to the title during play. A new run begins at zero. The cinema edition remembers the highest score in local browser storage when available.

### The five stages
1. Falling Star • Match the turquoise path with W/S or Up/Down. Tap once per lane or hold to travel two lanes. Hold Space for automatic attacks. For a precision bonus release it and tap as STRIKE appears.
2. The Gates • Slash the raiders. When a burning beam blocks every lane, tap J or left Shift as JUMP NOW appears. Land before the next slash.
3. Kitsune • Catch the crystal fox's echoes and clear the beams. Each missed echo costs a life and repeats. The echoes are a game metaphor for finding the single idol.
4. Rahgol • Move off the indicated red lane. After the axe lands, move back into the turquoise lane and hold Space to send Hookhorn through the armor. Seven successful lunges end the duel. A missed counter repeats the exchange.
5. The Last Vow • Koshi has the idol and no sword. Run through the turquoise gap between columns. Jump low beams. The glade awaits.

Each stage gives four health points. A successful action earns 100 plus 25 per consecutive success up to ten, with 125 extra for precise timing. Stage clear adds 250 per remaining health. A retry restores the last checkpoint score. Combining clean attacks, timed jumps and late lane changes is the route to high scores.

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
