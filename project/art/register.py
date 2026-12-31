import json
from pathlib import Path
names=['marcus']+[m['name'] for m in json.load(open('art/parts.json'))]
music=['cruise','funk','heat']
effects=['smack','swipe','ding','flame','roar','clank','motor','siren']
voices='fun scenery doing back again coffee hold move push getback go'.split()
credits=['# Credits of Old Stomping Grounds','','## Who made this game','A game for nickabenson based on Nicholas Benson’s Old Stomping Grounds. Game code, procedural art and adaptation by Codex. Original film rendered in Bloodshot with AI-assisted production and synthesized performances.','','## What is by others']
s='namespace game\n\nfn registered() -> kit.About {\n    kit.about("Old Stomping Grounds")\n'
for n in names:
 s+='        .model("'+n+'.glb")\n'
 credits.append(f'- assets/{n}.glb: Original Old Stomping Grounds art, adapted and extended from the Bloodshot film for this project. Project use only.')
for i,n in enumerate(music+effects+voices):
 f=n+'.wav'
 s+='        .'+('loop_file' if n in music+['motor'] else 'sound_file')+f'("{n}","{f}")'
 if n in music:s+=f'.channel("{n}",.Music)'
 if n in voices:s+=f'.channel("{n}",.Dialogue)'
 s+='\n'
 credits.append(f'- assets/{f}: Original Old Stomping Grounds film '+('Kokoro performance' if n in voices else 'synthesized score or sound effect')+', edited for this game. Project use only.')
s+='''        .action("left",["KeyA","ArrowLeft"]).action("right",["KeyD","ArrowRight"])
        .action("begin",["Enter"]).action("retry",["KeyR"])
        .action("strike",["Space"]).action("down",["KeyS","ArrowDown"])
        .action("title",["KeyT"])
}
'''
Path('game/registered.blood').write_text(s)
Path('CREDITS.md').write_text('\n'.join(credits)+'\n\n## What it began from\nTheOrcDev ORC BLOOD 0.6.0 arena web entry point and engine under MIT or Apache-2.0. No arena game assets used. Offline edition includes excerpts of the revised original film.\n')
