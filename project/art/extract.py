import json,subprocess as sp
edges=[0,1936,3230,3622,4378,5150,5962,8068]
rows=[dict(src='../../../flow/Half-a-Sword-Blizzard-Cut-2027-01-02.mp4',out=f'chapter{i}.mp4',start=a,end=b) for i,(a,b) in enumerate(zip(edges,edges[1:]))]
json.dump(rows,open('art/media.json','w'))
sp.run(['python3','art/media.py','art/media.json','cinema'],check=True)
