# Half a Sword • Blizzard Cut

Jet tries to ice a headache in a lucid dream. Thirty Yetis go down in one swing, but their mother breaks his sword. Can Muse Nova and Green Jet help him finish the fight and bring Orange back?

![Jet and the team on the ice](title.jpg)

[Download the complete offline game (88 MB)](https://github.com/jetblackrlsh/ai_created_projects_I_have_decided_to_open_source_on_their_own_branches/raw/refs/heads/project/half-a-sword/project/index.html) · [Download the source and game ZIP](https://github.com/jetblackrlsh/ai_created_projects_I_have_decided_to_open_source_on_their_own_branches/archive/refs/heads/project/half-a-sword.zip)

Save the HTML and open it from Downloads in a current WebGPU browser. If you chose the ZIP, extract it and open project/index.html. The game runs offline. It includes fantasy combat, bright flashes and camera movement.
Enter or Story starts the full film with six interactive breaks. A or Arcade skips the movie. Press Enter to play a chapter, R to retry, T for title, P to pause and M for sound. In a film segment use Enter to skip or C for captions. On touch screens use the named buttons, or tap the movie to pause and resume.

1. Jet faces each attacker automatically. Use left/right to position yourself. Space cuts inside the ring. Hold for repeated attacks. Close cuts score more. Three hits end the attempt.
2. Charge with Space and release when full. Watch all three ranks go down.
3. Tap Space for Orange, X for Muse, then hold Space for Green Jet.
4. When the warning appears, move a few steps off red. Stop, then press Space when the fist lands. Hit it three times.
5. Run right and keep running while you jump with X over the mint strip. Press Space in flight for Lucid Light.
6. X summons Porta. Go left and use Space to pick a fresh orange. Press Space on gold to toss it. If it misses, pick another.

The touch pad maps to the same actions. Retry restores your score at chapter start. Best score stays in browser storage when available.

## Rebuild and replay

From the branch root with Git, Node 22+ and Python 3 installed, use a short working path and run

    sh setup.sh .
    cd project
    ../orc check
    ../orc play win
    ../orc play lose
    ../orc publish --one-file
    python3 art/pack.py

The last command rebuilds project/index.html from the engine export and bundled cinematics. The automatic Story replay ends with 13,550 points. See [asset provenance](project/README.md), [game logic](project/game/game.blood), [the replay](project/plays/win.play) and [credits](project/CREDITS.md). The optional media conversion scripts require FFmpeg and the original production inputs outside the repository. All converted assets are included.

Original Dream Anime by Nicholas Benson / Jet Black RLSH. AI-assisted Bloodshot animation and ORC BLOOD adaptation, Kokoro voices and Blood Sound score and effects. Engine by TheOrcDev.
