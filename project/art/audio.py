# Run from the film workspace using its NumPy/SciPy environment.
import json,os,subprocess as sp,sys
from pathlib import Path
out=Path('grounds-arcade')
art=out/'art'
# Keep original timing/noise seed but route speech away from the effects bus.
src=Path('mix.py').read_text().replace("open('English.srt','w')","open(os.devnull,'w')").replace("open('cues.json','w')","open(os.devnull,'w')").replace('add(out,(f+4)/24,x,','add(out,(f+4)/24,x*0,')
src=src.split('out[:f*1000]+=')[0]
exec(src)
from scipy.io.wavfile import write
rows=json.load(open('cues.json'))
def cut(data,a,b,name,amp):
 x=data[rows[a]['start']*1000:rows[b]['end']*1000].copy()*amp
 length=min(1680,len(x)//5)
 x[:length]*=np.linspace(0,1,length);x[-length:]*=np.linspace(1,0,length)
 write(art/(name+'.wav'),R,(np.tanh(x)*32000).astype('int16'))
for a,b,name in [(0,7,'cruise'),(62,79,'funk'),(80,93,'heat')]:cut(music,a,b,name,2.8)
for i,name in [(65,'smack'),(64,'swipe'),(32,'ding'),(91,'flame'),(87,'roar'),(48,'clank'),(0,'motor'),(6,'siren')]:
 cut(out,i,i,name,1.35)
manifest=[]
for name in ['cruise','funk','heat','smack','swipe','ding','flame','roar','clank','motor','siren']:
 manifest.append(dict(src=name+'.wav',out='assets/'+name+'.wav'))
for i,k,nm in [(1,'M','fun'),(2,'B','scenery'),(66,'B','doing'),(72,'B','back'),(74,'B','again'),(77,'M','coffee'),(81,'B','hold'),(90,'M','move'),(122,'B','push'),(124,'B','getback'),(127,'B','go')]:
 manifest.append(dict(src=f'../../audio/{i}{k}.npy',out=f'assets/{nm}.wav',rate=24000))
groups=[[(0,4)],[(5,7),(15,15),(19,21),(29,30),(38,42),(56,58),(60,63)],[(64,66),(69,70)],[(75,81),(83,85),(87,91),(96,97),(100,100),(108,110),(112,114)],[(127,131),(137,141)]]
for i,segments in enumerate(groups):
 for j,(a,b) in enumerate(segments):
  manifest.append(dict(src='../../Old Stomping Grounds.mp4',start=rows[a]['start'],end=rows[b]['end'],out=f'cinema/s{i}-{j}.mp4'))
(art/'media.json').write_text(json.dumps(manifest,indent=2))
sp.run([sys.executable,str(art/'media.py'),str(art/'media.json'),'grounds-arcade'],check=True)
for i,segments in enumerate(groups):
 d=Path('grounds-arcade/cinema')
 (d/'list.txt').write_text(''.join(f"file 's{i}-{j}.mp4'\n" for j in range(len(segments))))
 sp.run(['ffmpeg','-v','error','-y','-f','concat','-safe','0','-i',str(d/'list.txt'),'-c','copy',str(d/f'chapter{i}.mp4')],check=True)
