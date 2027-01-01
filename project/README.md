# Super Pizza Pie Man • Veggie Special

Open index.html in desktop Chrome with WebGPU enabled. The page contains its own graphics, sound, six skippable scenes and English captions. No server or sign-in is needed.

Press Enter for Story or A for Arcade. In Story, click the picture to pause or resume, click CC to toggle captions, or use Enter, Space or Escape to skip. Press Enter on the briefing before each stage. M toggles sound. T goes to the title during play. R retries the current stage. Enter after a loss retries with the points you banked in previous stages.

Use Up and Down or W and S to reach the cyan lane before the timer fills. Tap once to move one lane or hold to keep moving. The red pips are your three chances per stage. Vego's three green points carry through the fight.

1. **Dough Lift** — Fly through nine gaps in the thorn walls.
2. **Crust Break** — Hold Space in the correct lane or tap as the bar turns gold. Cut the coils, block the punch, and finish with an overhead slam.
3. **Double Snap** — Hold J or left Shift in the correct lane. For manual timing, tap on gold as the jaws close. Finish with a stomp.
4. **Poison Bloom** — Hold Space to fire at each bloom until the green meter fills. Use J against flytraps.
5. **Veggie Special** — Hold Space to draw in the vines. Keep dodging jaws with J. Complete the vortex to launch Vego and trigger the KO.

Perfect timing and consecutive hits increase your score. Best score storage depends on browser settings. The film contains brief bright flashes.

## Rebuild and edit

This is a single-player ORC BLOOD 0.6.0 project, engine commit 207aff0c0af2, Blood 0.0.26, Node 22+. Use the matching ORC CLI. From the folder with workspace.blood, run these commands.

    orc check
    orc play win
    orc play lose
    orc play retry
    orc publish --one-file
    python3 art/pack.py
    python3 art/verify.py

The raw publish.html is the engine export. The last two commands embed and verify the cinema layer. Edit game/game.blood for the 60 Hz rules and scoring, game/show.blood for the 3D staging, and game/hud.blood for the prompts. The included assets and cinema files are sufficient to rebuild without the movie master. The wrapper buffers the initial key, stops stepping during movies, clears inputs and resumes at a briefing. It includes a continue control if playback is blocked.

## Source conversion

The 186-second Battle Cut is represented by all 4,464 frames in six adjoining ranges in art/media.json. Cinema clips were transcoded to 960 × 540 H.264/AAC. The last clip preserves the royal cruiser, coronation and interrogation. The story scenes follow the film's fixed health events. Play uses three chances per stage so a missed input need not restart the whole story.

The procedural film rig and stage fragments are in art alongside the source shot list. Game models are rigid re-creations built from local primitive dimensions and colors. Limbs are animated at runtime. The kit lighting and atmospheric effects replace Metal shading. Rebuild the GLBs with Python 3 and Node.

    python3 art/models.py
    node art/geometry.mjs engine/art/sculpt.mjs art/parts.json .

To recut the cinema files, point src in art/media.json to the 24 fps Battle Cut master, relative to art, and run python3 art/media.py art/media.json cinema. Keep the caption timing in cinema/Battle.en.srt aligned. The original audio conversion script uses the isolated film mix code and the original numbered Kokoro takes. The seven source takes are in art/takes. It requires NumPy, SciPy, SoundFile and FFmpeg. All converted WAVs are included. See CREDITS.md for project attribution.

## Browser test

The optional browser smoke test at art/test.mjs uses the ORC workspace's pinned Playwright and Chromium software WebGPU runner. With this project named project, copy the test to its parent folder next to .orc-tools and run node test.mjs there. It checks Arcade entry, scoring, Story playback, caption toggle, mute and skip. Performance on a hardware GPU and other browsers was not measured.

The file publish.html is the untouched ORC export. For integrated Story mode use index.html, included here or rebuilt with art/pack.py.
