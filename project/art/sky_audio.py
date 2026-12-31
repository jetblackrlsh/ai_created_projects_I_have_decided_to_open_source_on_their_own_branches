import math,wave,struct
for name,d in [('windup',.6),('wavecast',.88)]:
 with wave.open('assets/'+name+'.wav','wb') as f:
  f.setparams((1,2,24000,0,'NONE',''))
  for i in range(int(24000*d)):
   t=i/24000;u=t/d
   a=math.tau*(142*t+491*t*t if d<.7 else 108*t-12*math.exp(-32*t))
   x=(math.sin(a)+.47*math.sin(2.006*a)+.31*math.sin(3.05*a+math.sin(47*t)))*min(1,t*120,(d-t)*40)
   f.writeframesraw(struct.pack('<h',int(8100*x*(.2+.61*u if d<.7 else math.exp(-3*u)))))
