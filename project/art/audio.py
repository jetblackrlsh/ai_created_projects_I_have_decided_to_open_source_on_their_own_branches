from pathlib import Path
import sys,json,subprocess
src=Path('art/sound.py').read_text()
exec(src[:src.index('with open')]+src[src.index('def tone'):src.index('duck=')])
for name,bus,start,length in [('rush',m,29,16*.395),('duel',m,52,32*.348),('wind',fx,33,0.45),('smack',fx,63,.55),('burst',fx,116.5,.61)]:
 x=bus[int(start*R):int((start+length)*R)].copy()
 x[:540]*=np.linspace(0,1,540);x[-540:]*=np.linspace(1,0,540)
 if name=='smack':
  u=np.arange(len(x))/R
  x=x*.58+(.43*np.sin(6.283*u*(715-360*u))+.24*np.sin(6.283*1135*u))*np.exp(-u*14)*np.minimum(1,u*900)
 sf.write('assets/'+name+'.wav',np.tanh(x*1.75),R)
sf.write('assets/warn.wav',tone(0,.18,796,.47,1370,tr=1),R)
rows=[dict(src=f'takes/{i}.wav',out=f'voice{i}.wav') for i in [35,12,37,39,40,21,32]]
Path('art/voices.json').write_text(json.dumps(rows))
subprocess.run([sys.executable,'art/media.py','art/voices.json','assets'],check=True)
Path('assets/media-report.json').replace('art/voices-report.json')
