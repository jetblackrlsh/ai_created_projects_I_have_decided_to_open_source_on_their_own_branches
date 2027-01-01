import base64,json,subprocess as sp,hashlib
from pathlib import Path
html=Path('index.html').read_text()
clip=json.JSONDecoder().raw_decode(html.split('const films=',1)[1])[0]
subs=json.JSONDecoder().raw_decode(html.split('const subs=',1)[1])[0]
rows=json.loads(Path('art/media.json').read_text())
assert len(clip)==len(subs)==len(rows)==6
assert sum(len(c) for c in subs)==46
last=0
for i,r in enumerate(rows):
 assert last==r['start']
 last=r['end']
 file=Path('cinema')/r['out']
 assert base64.b64decode(clip[i])==file.read_bytes()
 sp.run(['ffmpeg','-v','error','-xerror','-i',str(file),'-f','null','-'],check=True)
 n=int(sp.check_output(['ffprobe','-v','error','-select_streams','v:0','-show_entries','stream=nb_frames','-of','csv=p=0',str(file)]))
 assert n==r['end']-r['start']
 print(file,n,subs[i][0][2],subs[i][-1][2])
assert last==4464
print('All 4464 frames, 46 cues, 6 films verified')
