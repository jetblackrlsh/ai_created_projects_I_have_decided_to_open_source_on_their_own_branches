import json
rows=[dict(src='../../Blood Emerald City.mp4',out=f'chapter{i}.mp4',start=a,end=b) for i,(a,b) in enumerate([(0,642),(1224,1668),(1980,2268),(2508,2940),(3228,3738),(4218,7578)])]
json.dump(rows,open('art/media.json','w'))
json.dump([dict(src=f'../../v{i}.wav',out=f'voice{i}.wav') for i in [18,49,32,23,40]],open('art/voices.json','w'))
