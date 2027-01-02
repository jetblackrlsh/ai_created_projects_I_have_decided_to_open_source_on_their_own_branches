# Magnificent Man • Another World

Open index.html in a WebGPU browser. The standalone edition embeds all six captioned scenes. The raw ORC export publish.html runs the five chapters without the movie layer.

Enter selects Story, confirms briefings, skips movies and retries after a loss. A starts Arcade. The left and right arrows or J and L steer, punch and rally. Space charges your power. P pauses, M toggles sound, R retries and T returns to the title. In movies use C for captions. Touch players use the equivalent controls and tap the movie to pause. Use landscape if a narrow view hides detail. Contains brief flashing effects.

Fly toward blue beacons. Alternate left and right punches to see why angry blows cannot harm the Hater. Hold Power while calling each side of the temple, then fully charge and release a knee. Land eight alternating punches before the Hater recovers. In the final descent hold Power, align under him and release on blue.

## Rebuild

Use ORC BLOOD 0.6.0 (207aff0c0af2), Blood 0.0.26, Node 22+ and Python 3. Put project next to the configured orc launcher. Run these commands in project.

    ../orc check
    ../orc play win
    ../orc play lose
    ../orc publish --one-file
    python3 art/pack.py

The finished media and models are included. Rebuilding the HTML requires no external film paths. To edit the procedural models, run python3 art/models.py then node art/geometry.mjs /path/to/orc-lab/starters/art/sculpt.mjs art/parts.json . before publishing. art/rig is the Bloodshot reference. art/convert.py and art/media.json document optional reconversion from the original master and separate production stems, which are outside this package. cinema/media-report.json records the frame boundaries. The playable adaptation uses simplified rigid characters, a new temple and a flight obstacle course. The full film is encoded at 960 × 540 in six sections. Scores are local to the browser.
