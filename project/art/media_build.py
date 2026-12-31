import json,subprocess as sp
from pathlib import Path
e=[0,3365,4574,5076,6004,8009,9888]
rows=[dict(src='../../../The First Orc of the Year.mp4',out=f'chapter{i}.mp4',start=a,end=b) for i,(a,b) in enumerate(zip(e,e[1:]))]
Path('art/media.json').write_text(json.dumps(rows,indent=1))
sp.run(['python3','art/media.py','art/media.json','cinema'],check=True)
