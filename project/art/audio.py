import json,subprocess as sp
rows=[dict(src='../../../fx/'+x+'.wav',out=x+'.wav') for x in 'sword_draw sword_clash shockwave_crack power_up squirt laser_pulse ice_crack warp_jump finger_snap punch_heavy'.split()]
rows+=[dict(src='../../../flow/takes/'+x+'.wav',out=x+'.wav') for x in ['fight','porta']]
json.dump(rows,open('art/cues.json','w'))
sp.run(['python3','art/media.py','art/cues.json','assets'],check=True)
for name,start in [('rush',126),('giant',202),('home',260)]:
 sp.run(['ffmpeg','-loglevel','error','-y','-ss',str(start),'-t','30','-i','../../score.wav','-af','afade=in:d=0.28,afade=out:st=29:d=1','-ar','44100','-ac','1','assets/'+name+'.wav'],check=True)
