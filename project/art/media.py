import json,subprocess as sp,sys,wave
from fractions import Fraction
from pathlib import Path
manifest=Path(sys.argv[1]).resolve()
dest=Path(sys.argv[2]).resolve()
dest.mkdir(parents=True,exist_ok=True)
def probe(src):
 return json.loads(sp.check_output(['ffprobe','-v','error','-show_entries','stream=codec_type,avg_frame_rate,nb_frames,duration:format=duration','-of','json',str(src)]))
report=[]
for row in json.loads(manifest.read_text()):
 src=manifest.parent/row['src']
 out=(dest/row['out']).resolve()
 if dest not in out.parents or out==src.resolve() or out.suffix not in ['.wav','.mp3','.mp4']:raise ValueError(out)
 out.parent.mkdir(parents=True,exist_ok=True)
 if src.suffix=='.npy':
  import numpy as np
  x=np.load(src,allow_pickle=False).astype(float)
  assert out.suffix=='.wav' and x.ndim==1 and len(x)>1 and np.isfinite(x).all()
  rate=int(row['rate'])
  x=np.tanh(x*.111/(x.std()+.001))
  n=min(len(x)//2,rate//100)
  x[:n]*=np.linspace(0,1,n);x[-n:]*=np.linspace(1,0,n)
  with wave.open(str(out),'wb') as w:
   w.setparams((1,2,rate,len(x),'NONE','not compressed'));w.writeframes((x*29490).astype('<i2').tobytes())
 else:
  cmd=['ffmpeg','-nostdin','-y','-v','error']
  if 'start' in row:
   fps=Fraction(next(s['avg_frame_rate'] for s in probe(src)['streams'] if s['codec_type']=='video'))
   assert 0<=row['start']<row['end']
   cmd+=['-ss',str(float(row['start']/fps))]
  cmd+=['-i',str(src)]
  if 'start' in row:cmd+=['-t',str(float((row['end']-row['start'])/fps))]
  cmd+=['-map_metadata','-1','-map_chapters','-1']
  if out.suffix=='.mp4':cmd+=['-map','0:v:0','-map','0:a:0?','-vf','scale=min(960\\,iw):-2','-pix_fmt','yuv420p','-c:v','libx264','-threads','5','-preset','veryfast','-crf','23','-c:a','aac','-b:a','112k','-movflags','+faststart']
  else:cmd+=['-vn','-ac','1','-ar','44100','-af','afade=t=in:d=0.008,areverse,afade=t=in:d=0.018,areverse']+(['-b:a','112k'] if out.suffix=='.mp3' else [])
  if 'fade_out' in row:
   d=row['fade_out']
   cmd+=['-af',f'afade=t=out:st={float((row["end"]-row["start"])/fps)-d}:d={d}']
  if 'fade_in' in row:cmd+=['-af',f'afade=t=in:d={row["fade_in"]}']
  sp.run(cmd+[str(out)],check=True)
 result=probe(out)
 if 'start' in row and out.suffix=='.mp4':assert int(result['streams'][0]['nb_frames'])==row['end']-row['start'],out
 report.append(dict(**row,measured=result));print(row['out'],result['format']['duration'],flush=True)
(dest/'media-report.json').write_text(json.dumps(report,indent=2))
