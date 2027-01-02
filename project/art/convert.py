import json,subprocess as sp
from pathlib import Path
clips=[(0,378),(378,825),(825,2232),(2232,3072),(3072,3696),(3696,5280)]
Path('art/media.json').write_text(json.dumps([dict(src='../../../../outputs/Another-World-Freefall-Cut-v2.mp4',out=f'chapter{i}.mp4',start=a,end=b) for i,(a,b) in enumerate(clips)],indent=2))
for name,start,dur in [('music',29,26),('music',115,24),('cape_whip',0,.55),('punch_heavy',0,.84),('laser_pulse',0,.74),('cinematic_boom',0,1.5),('electric_spark',0,.62),('shockwave_crack',0,.74)]:
 out='score'+str(start) if name=='music' else name
 sp.run(['ffmpeg','-y','-loglevel','error','-ss',str(start),'-t',str(dur),'-i','../../'+name+'.wav','-ac','1','-ar','32000','-af',f'afade=t=in:d=0.008,afade=t=out:st={dur-.14}:d=.13'.replace('=.13','=0.13'),'assets/'+out+'.wav'],check=True)
sp.run(['python3','art/media.py','art/media.json','cinema'],check=True)
