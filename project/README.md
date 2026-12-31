# What Powers the Blade

A single-player ORC BLOOD arcade adaptation of Nicholas Benson’s film. Play as Micheal. Four trials interrupt the film at its turning points. Complete them to reach the original ending.

## Play

Open index.html in desktop Chrome with WebGPU and hardware acceleration available. The game is a single local file. Click the page if necessary to focus it. Give the first frame time to appear.

* Press Enter for Story or Q for Arcade. Enter starts each act after the briefing. Arcade omits the interludes.
* Tap A and D or the left and right arrows to move one lane. Hold to cross two. The turquoise circle marks your destination.
* In Story, click the picture to pause or resume the film. CC toggles captions. Enter, Escape or Space skips a scene.
* M mutes sound. R retries an act. T returns to the title during gameplay. After a loss, Enter retries from the start of the current act. Controls can be remapped in the corner menu.

## The four trials

1. **The Call** — Follow 10 golden lights over the city. Be in the marked lane when each arrives.
2. **Flaming Sword** — Deflect pink attacks in the marked lane by holding Space. Tap just before impact for a perfect parry. Jump a red wall with J or Shift when prompted. Clear 13 attacks.
3. **Soul Drain** — Avoid the marked red lane, jump the walls and catch the golden lights. Complete 15 patterns as the healer draws back her youth.
4. **Last Prayer** — Micheal can no longer stand. Steer the blade with the direction keys. For each of nine sparks, line up the sword and tap Space once as the meter turns gold. Release between presses.

Every miss costs one of four lives and breaks your chain. The same challenge repeats until cleared. Each success awards 100 points, 25 per chain step up to ten, and 125 for perfect execution. An act banks 250 points per life remaining. Each new act restores all four lives. A local best score is retained when the browser permits storage.

## Rebuild the game

Use Node 22 or newer, Git, Python 3 and a shell. Run these commands inside the project directory. Initial tool installation uses the network. The engine is ORC BLOOD 0.6.0, commit 207aff0c0af27032b1ef0ff84747c11c971d2e50, using Blood 0.0.26.

    sh art/setup.sh ..
    ../orc check
    ../orc play win
    ../orc play lose
    ../orc play arcade
    ../orc publish --one-file
    python3 art/pack.py

The last step adds the movie player, English captions, startup key buffering, and local best score to the plain ORC export. The resulting HTML is the full game. The intermediate publish.html is the raw engine build without the cinema layer. For the development server run ../orc open from project.

Game logic lives in game/game.blood, scene drawing in game/show.blood and instructions in game/hud.blood. The test replays are in plays.

## Film conversion

The original film is a 98-second 1280 × 720 master at 24 fps. Its SHA-256 is 95dab802bc6b9315545df6b9a1098736befd14d1f818aa6a3bb2255e323b6d51. The five 960 × 540 H.264 interludes preserve the entire sequence. Half-open source ranges are [0,158), [158,826), [826,1265), [1265,1975) and [1975,2352). The frame ledger and timings are in cinema/media-report.json.

The character proportions, hair, colors, gold trim, wings, sword, domes and arches were ported from the procedural scene to nine rigid GLBs. The port simplifies facial details and materials. Limbs, fire, particles, stage layout, flight, targeting and gameplay are animated in ORC. To regenerate the meshes run python3 art/port.py followed by node art/geometry.mjs engine/art/sculpt.mjs art/parts.json .

All runtime assets are included. The two music loops, four action sounds and four dialogue cues are sourced from the original stems. The optional media.py tool uses FFmpeg and ffprobe to split a separately supplied film master. For that step only, place the original 98-second movie in original/What Powers the Blade.mp4 and run python3 art/media.py art/media.json cinema. The game audio is already prepared. See CREDITS.md for attribution.
