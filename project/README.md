# The First Orc of the Year • Arcade

Open **index.html** in a recent desktop Chrome with WebGPU enabled. The single file contains the game, music, speech and complete movie. It works offline. The first load may take a few seconds.

Press Enter for the story with six film chapters. Click the picture to pause a movie, CC to toggle captions, or press Enter, Space or Escape to skip the current chapter. Press X at the title for gameplay only. Press Enter on each briefing. Use M for mute. During play, P pauses, R retries your stage and T returns to the title.

| File | Mission | Controls |
|---|---|---|
| 01 | Follow the enchanted lanterns to the library. | Tap left or right for one lane, hold for two. Jump the full fire wall with Space as it approaches. |
| 02 | Gather nine scrolls before the flying books catch you. | Move in four directions. Space jumps. The timer resets with each scroll. |
| 03 | Convince the elves to help you. | Watch the lights, then tap Left, Space and Right in the same order. A mistake replays the current phrase. |
| 04 | Guide the spell back to its source. | Steer with the arrows. Keep your scroll inside the thin target circle until the approaching ring reaches you. Cyan means aligned. |
| 05 | Calm Baby New Year before the reset. | Tap Space as the white marker enters the gold band. Release between beats. |

WASD also moves Dennis. Four lives refill at each checkpoint. Retries restore the score from the start of the current file. Precise actions and unbroken chains earn extra points. Best score is stored in this browser when local storage is available.

The film includes gunfire, a threat involving a handgun, a crying infant and brief flashes. The game has no shooting controls.

## Build and verify

The project contains ORC BLOOD 0.6.0 (207aff0c0af27032b1ef0ff84747c11c971d2e50) engine packages, Blood 0.0.26 source, models, recordings, compressed chapters and timed subtitles. Use the matching CLI from the pinned ORC repository with Node 22 or newer. From the game folder run:

    orc doctor --install
    orc check
    orc play win
    orc play lose
    orc see win --at 2s --at 25s --at 36s --at 61s --at 82s
    orc publish --one-file
    python3 art/pack.py

The native publish.html is playable without films. The last command adds chapter playback, captions, buffered starting input and local high scores. The engine and game/web.blood are unchanged. For new model builds run python3 art/models.py and node art/geometry.mjs engine/art/sculpt.mjs art/parts.json . from here. Original film inputs for optional media regeneration live two directories above this project in the production workspace. The included assets are sufficient for the standard build.

## Provenance

The story, setting, cast and cutscenes come from Nicholas Alexander Benson and Nova's Bloodshot short. See CREDITS.md. The original procedural geometry was reauthored as local primitives in art/parts.json, rotated from +Z to -Z and exported to GLB. Dennis's arms and legs and the dragon's wing pivots animate separately. The character faces are fixed during interactive play. Spells, timing targets, obstacle patterns, melodies, materials and lighting were designed for gameplay. The film chapters preserve all original frames and dialogue at 960 x 540. The stage challenges interpret the events rather than adding new story scenes.
