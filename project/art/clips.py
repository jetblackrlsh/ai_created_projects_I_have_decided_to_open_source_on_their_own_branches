import json
cuts=[0,34,53.87,64.5,72.55,106.5,186]
open('art/media.json','w').write(json.dumps([dict(src='../Veggie-Special-Battle-Cut.mp4',out=f'chapter{i}.mp4',start=round(a*24),end=round(b*24)) for i,(a,b) in enumerate(zip(cuts,cuts[1:]))],indent=2))
