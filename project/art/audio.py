import numpy as np,json,wave
from pathlib import Path
def wav(name,x):
 with wave.open('assets/'+name+'.wav','wb') as f:
  f.setparams((1,2,44100,len(x),'NONE','NONE'));f.writeframes((np.tanh(x)*31000).astype('<i2').tobytes())
rng=np.random.default_rng(12)
for i,n in enumerate(['edge','alarm','impact','burst','dash','clear']):
 t=np.arange(44100*(1 if i!=5 else 2))/44100
 x=np.zeros_like(t)
 for a in range(3):
  h=[810,410,127,168,1000,440][i]*[1,1.5,2][a];q=t-a*[.012,.13,.022,.08,.018,.14][i]
  x+=np.where(q>=0,np.sin(6.283*h*q/(1+np.maximum(q,0)*[7,0,9,3,19,0][i]))*np.exp(-q*[13,19,10,5,17,3][i]),0)*.31
 x+=rng.normal(0,.17,len(t))*np.exp(-t*19)*(i in [0,2,3,4])
 if i==2:x+=.41*np.sin(6.283*585*t)*np.exp(-t*18)+.29*np.sin(6.283*934*t)*np.exp(-t*24)
 wav(n,x*np.minimum(t*180,1))
for m,name in enumerate(['night','storm']):
 beat=18000-m*3000;t=np.arange(beat*64)/44100;x=t*0
 for j in range(64):
  q=t[:beat*2];k=j*beat
  def add(y):
   x[k:k+len(y)]+=y[:len(x)-k]
   if k+len(y)>len(x):x[:len(y)+k-len(x)]+=y[len(x)-k:]
  f=[146.83,116.54,174.61,130.81][j//16]
  add(.18*np.sin(6.283*f*q*.5)*np.exp(-q*5)+.215*np.sin(6.283*f*q*[2,3,4,4.757,6,4,3,2.378][j%8])*np.exp(-q*7))
  if j%4!=3:add(.28*np.sin(6.283*110*q/(1+q*2))*np.exp(-q*13))
  if j%4==2:add(rng.normal(0,.125,len(q))*np.exp(-q*16))
  if m:add(.061*np.sign(np.sin(6.283*f*q*1.5))*np.exp(-q*9))
 wav(name,x*np.minimum(1,np.minimum(t,t[::-1])*90))
