# Warp-Man • Mirror Match

Open **index.html** in a recent desktop Chrome browser with WebGPU. The supplied standalone game already contains the soundtrack, film, captions and models. No account or server is needed. The action and film contain brief flashes.

## Controls

Press Enter for Story, A for Arcade or 5 to jump directly to Skyfall. Story plays the revised 2 minute 40 second film in six parts. Use the on-screen CC switch, click the picture to pause or resume, or skip with Enter, Space or Escape. On a briefing card press Enter to play. The timer pauses during film playback.

Use W/S or Up/Down to switch lanes. Hold Space to fire at the right moment or tap just before the meter fills for a timing bonus. Tap J or Shift as the boost cue appears. Holding J will also assist with shockwaves. R restarts the stage, T returns to the title and M toggles sound. Four hits cost a stage. Retry keeps points banked at earlier checkpoints.

| Stage | Objective |
| --- | --- |
| Pod Run | Pilot the invader's pod. Line up with asteroids and fire to clear a path. |
| Level Twenty | Switch to Warp-Man. Follow the orc's crown dial and fire. Boost over the orange shockwave when warned. |
| Spot Chase | Fly through cyan gates behind the cheetah and boost over energy waves. |
| Rock Storm | Get out of the red lane until the warning passes, then switch back to blue and fire. Send six boulders through the portals. |
| Skyfall | Destroy 20 pods, evade the wreckage and use charged waves against trios. |

## Skyfall combat

Each of the four groups has two single pods followed by a three-pod formation. Aim with W/S or Up/Down. Tap Space for one warp blast or hold for repeated fire. Two direct kills fill both power cells. Against a trio, hold J or Shift for 0.6 seconds to automatically release a warp wave across all three lanes. Releasing early cancels the charge without spending energy. You can also shoot each pod separately.

After each volley, avoid the red debris trails. A single kill sends wreckage along its lane. After a formation breaks up, move to the indicated safe lane. Get there before the fragments do. A breached defense costs a heart and the surviving pods attack again. Destroy the last trio and evade its debris to finish. R restarts the stage, T returns to the title.

## Adaptation and rebuilding

This adaptation adds the pod cannon, timing challenges, reaction gates and playable ascent to the original story. The epilogue preserves the film's cliffhanger.

The editable game uses TheOrcDev ORC BLOOD 0.6.0, commit 207aff0c0af27032b1ef0ff84747c11c971d2e50, and Blood 0.0.26. The engine is included. The publish command generates publish.html. The pack step adds the cinematics and captions to produce index.html. Run the commands from project/. Reuse a compatible existing ORC launcher to keep the same Chrome Headless Shell installation. For a fresh workspace with Node 22+, Git and Python 3, run the setup command once.

    sh art/setup.sh ..
    ../orc check --quick
    ../orc play win
    ../orc play lose
    ../orc check
    ../orc publish --one-file
    python3 art/pack.py

The player and all runtime files are bundled. Art regeneration is optional. The character constructors in art/rig and environment in art/world were ported into art/build.py, which writes art/parts.json and converts it with art/geometry.mjs and the vendored sculpt utility. The original +Z models turn to kit -Z. Run python3 art/build.py to reproduce the eight GLBs. The torso origins deliberately leave space below the waist for animated legs. The crown dial is a separate wrist attachment. Limbs, tails and cape are animated by game/show.blood. Geometry and facial detail are simplified for play. Game materials, hazards and glow replace the offline Metal pass.

cinema/media-report.json records the source filename, half-open frame ranges and measured chapter lengths at 24 fps. The main film is credited in CREDITS.md. For recutting, point art/media.json at the revised MP4 relative to the manifest and run python3 art/media.py art/media.json cinema with FFmpeg installed. cinema/Mirror.en.srt supplies timed captions. The six clips in the package already contain the speech and mix. Three additional mono cues are resampled from the revised production's 11.wav, 13.wav and 16.wav. art/music.py extracts score sections and synthesizes short game cues using the film's mix code in art/mix.py. It needs NumPy, SciPy and SoundFile. The strike has an extra midrange transient to improve laptop playback. Run python3 art/sky_audio.py to regenerate the Skyfall charge and release sounds.

The exported build test in verification/test.mjs expects the pinned tools and project folder in the same parent directory. Copy that test one folder above project and run it there. It uses a software GPU. The deterministic replays cover all stages, defeat and retry. These tests do not establish frame rate on your hardware.

The second cutscene ends at source frame 1140 exclusive (47.5 seconds), after the complete atom-by-atom narration. The third resumes at frame 1140. Short audio fades soften the handoff.
