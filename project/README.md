# Half a Sword • Blizzard Cut
ORC BLOOD 0.6.0 • Dream Anime • v1.0 • 2027-01-02

Open index.html in a current WebGPU browser. All gameplay, video, captions and sound are embedded. If a browser blocks autoplay, tap the film. Bright impacts and camera movement occur.

Enter or Story starts the full film with six interactive breaks. A or Arcade skips the movie. Press Enter to play a chapter, R to retry, T for title, P to pause and M for sound. In a film segment use Enter to skip or C for captions. On touch screens use the named buttons, or tap the movie to pause and resume.

1. Jet faces each attacker automatically. Use left/right to position yourself. Space cuts inside the ring. Hold for repeated attacks. Close cuts score more. Three hits end the attempt.
2. Charge with Space and release when full. Watch all three ranks go down.
3. Tap Space for Orange, X for Muse, then hold Space for Green Jet.
4. When the warning appears, move a few steps off red. Stop, then press Space when the fist lands. Hit it three times.
5. Run right and keep running while you jump with X over the mint strip. Press Space in flight for Lucid Light.
6. X summons Porta. Go left and use Space to pick a fresh orange. Press Space on gold to toss it. If it misses, pick another.

The touch pad maps to the same actions. Retry restores your score at chapter start. Best score stays in browser storage when available.

## Rebuild
Use the pinned ORC BLOOD 207aff0c0af27032b1ef0ff84747c11c971d2e50 launcher in the parent directory, Node 22+, Python 3. Keep build paths short. From project run ../orc check, ../orc play win, ../orc play lose, ../orc publish --one-file and python3 art/pack.py. The unmodified publish.html provides the engine game. The packaged edition adds the offline film, captions, touch panel, pause and records.

## Provenance
The approved 8068 frames at 24fps, H.264/AAC master MD5 96b82bfcdd3d75154a835300ecbbbfc9, are split contiguously by art/media.json. The embedded 960x540 clips retain all dialogue. cinema/en.srt supplies captions. art/parts.json and art/shapes.py port selected local primitives from flow/base and flow/rig, reducing detail for play. Limb pivots, effects, ice, tree and cameras are rebuilt in kit. Run python3 art/shapes.py and node art/geometry.mjs engine/art/sculpt.mjs art/parts.json . to rebuild models. Audio stems are original Blood Sound effects and score with two Kokoro cues. Music loops use faded PCM. Conversion scripts reference the separate original production workspace. No regeneration of clips or audio is needed for a game rebuild.
