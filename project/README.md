# Perfect Aim and the Number Squad
Dream Anime • Nightshift 3D • ORC BLOOD 0.6.0

Open **index.html** in Chrome with WebGPU enabled. The game and story run offline. Enter starts Story. F starts Arcade. During a movie click to pause, click CC to toggle captions, or press Enter, Space or Escape to skip. Press Enter at the briefing to play.

Move with WASD or the arrow keys. Shift or K dashes in the direction of travel and briefly avoids hits. The gold meter shows when you can dash again. Hold Space or J to focus where prompted. M toggles audio. R retries the current stage and T returns to the title. The five lights are health. Time and remaining health earn bonus points. A retry restores your stage entry score.

1. Leave the marked paint lane before it flashes. Survive 15 seconds without firing.
2. Collect a heat patch crystal, then touch Orange. Repeat with two creative wins.
3. Hold focus inside each static ring until it discharges. Leaving interrupts the charge.
4. Stay with the moving gate and hold focus. Porta routes the energy automatically.
5. Take the magma student's route through seven markers. Dash through the firing lanes.
6. As the understudy, hold focus at each barrier. Progress survives a dodge.

## Rebuild
Use Node 22+, Git, Python 3 and the included workspace. From the folder containing project, run the following commands.

```sh
sh project/art/setup.sh .
cd project
../orc check
../orc publish --one-file
python3 art/pack.py
```

The standard publish.html contains the game alone. The final packing step embeds the video segments and captions and adds best score tracking. To regenerate assets from the included scripts, run the following from project before building. Audio generation requires NumPy.

```sh
python3 art/models.py
node art/geometry.mjs ../orc-lab/starters/art/sculpt.mjs art/parts.json .
python3 art/audio.py
```

## Source record
Nightshift 3D, 1080 square, 24 fps, 8,601 frames. The seven segments include all eight original chapters in order. Somewhere Warm and Creative Wins share a segment. See art/media.json and cinema/media-report.json for half-open frame ranges and measured streams. To recut from the creator’s original master, place it at art/Nightshift.mp4 and run python3 art/media.py art/media.json cinema with ffmpeg and ffprobe installed. The master is unnecessary for building or playing.

The game ports the film's procedural character dimensions, costumes and palette from actor, common, face and props into simplified rigid models. New gameplay, arenas, repeated challenges and synthesized action music are arcade interpretations. Film dialogue, effects and music remain together in the story scenes. The game keeps the film's ending.
