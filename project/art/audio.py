import subprocess as sp,json
from pathlib import Path
rows=[dict(src='../../../'+v+'.wav',out=v+'.wav') for v in ['dry','snap','elvish','thanks','whisper','restart']]
Path('art/voices.json').write_text(json.dumps(rows))
sp.run(['python3','art/media.py','art/voices.json','assets'],check=True)
for name,ss,d in [('rush',106,16),('veil',212,15),('heart',302.5,21),('wind',64.22,.71)]:
 src='effects' if name=='wind' else 'score'
 sp.run(['ffmpeg','-y','-v','error','-ss',str(ss),'-t',str(d),'-i','../../'+src+'.wav','-af',f'afade=t=in:d=0.15,afade=t=out:st={d-.36}:d=0.35','-ac','1','-ar','44100','assets/'+name+'.wav'],check=True)
sp.run(['ffmpeg','-v','error','-y','-i','../../elvish.wav','-af','volume=0.77,afade=t=in:d=0.008,areverse,afade=t=in:d=0.018,areverse','-ar','44100','-ac','1','assets/elvish.wav'],check=True)
