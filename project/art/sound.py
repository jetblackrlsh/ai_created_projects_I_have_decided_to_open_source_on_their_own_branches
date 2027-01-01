import numpy as np,soundfile as sf,scipy.signal as sig
R=24000; N=178*R
v=np.zeros(N);m=v.copy();fx=v.copy();rng=np.random.default_rng(57)
starts=[.45,5.2,10.15,12.15,15.65,18,20.45,34.95,41.3,43.15,45.65,49,51.7,59,64.55,76.55,79.15,80.6,82.35,86.65,94.6,110.2,117.1,119.4,124.5,133.65,141,148,155.7,158.45,163.15,167.35,113.1]
def shift(t):return t+4*(t>=12)+4*(t>=93)
clock=list(map(shift,starts))+[12.22]+list(map(shift,[23.68,27.38,49.95,61.23,65.77,73.44,98.69,102.22,107.64,127.22,152.26]))+[97.72]
v=np.zeros(186*R)
def stamp(t):
 a=round(t*1000);return f'00:{a//60000:02}:{a//1000%60:02},{a%1000:03}'
def put(a,t,x):
 i=int(t*R);a[i:i+len(x)]+=x[:len(a)-i]
with open('mouth','w') as mouth,open('en.srt','w') as subs,open('dialogue.tsv','w') as cue:
 lines=open('lines').read().splitlines()
 for j,(i,t) in enumerate(sorted(enumerate(clock),key=lambda x:x[1])):
  l=lines[i];x,r=sf.read(f'{i}.wav');x=sig.resample(x,int(len(x)*R/r));a=np.where(abs(x)>.012)[0];x=x[max(0,a[0]-900):a[-1]+1200];x=np.tanh(x*.138/np.std(x)* (1.8 if i==32 else 1))
  put(v,t,x)
  if i in [2,16,21,29,32,31]:
   for k in range(1,6):put(v,t+k*.132,x*.32**(.62*k))
  if i==32:
   for f in [.863,.953]:put(v,t+.029,sig.resample(x,int(len(x)/f))*.52)
  end=t+len(x)/R
  print(round(t*24),round(end*24),l,sep='\t',file=cue)
  import textwrap
  print(j+1,stamp(t)+' --> '+stamp(end+.14),textwrap.fill(l[2:],48),'',sep='\n',file=subs)
  if l[0]!='N':
   for d in range(0,len(x),2000):
    y=starts[i]+d/R;print(f'if t>={y:.4f} && t<{y+1/12:.4f} {{return {min(1,np.std(x[d:d+2000])*4.7):.3f}}}',file=mouth)
sf.write('voices.wav',v,R)
def tone(t,d,f,g,end=None,n=0,dec=3,tr=0):
 u=np.arange(round(R*d))/R;ph=6.283*u*(f+.5*((end or f)-f)*u/d)
 x=np.sin(ph)+tr*(.4*np.sin(ph*2)+.22*np.sin(ph*3)+.13*np.sin(ph*5))
 if n:x=x*(1-n)+n*sig.sosfilt(sig.butter(2,f,fs=R,output='sos'),rng.normal(size=len(u)))*np.sqrt(R/f)*.74
 return x*g*np.minimum(1,u*170)*np.exp(-u*dec/d)*np.minimum(1,(d-u)*30)
for start,stop,beat in [(0,24,.54),(24,47,.395),(47,76,.348),(76,94,.73),(94,113,.36),(116,122,.56),(123,132,.39),(133,161,.77),(164,177,.54)]:
 hard=beat<.5
 for i,t in enumerate(np.arange(start,stop,beat)):
  root=[73.42,58.27,65.41,55,73.42,87.31,58.27,69.30][i//8%8]
  if i%8==0:
   for k in [1,1.5,2,2.4 if root==73.42 else 2.52,3.003]:
    d=min(stop-t+1,beat*9);put(m,t,tone(t,d,root*k,.042,root*k*1.009,dec=1.2,tr=1)*np.minimum(1,np.arange(int(round(R*d)))/5400))
  if hard or i%2==0:
   put(m,t,tone(t,.43,131,.2,31,dec=5));put(m,t,tone(t,.28,2080,.034,n=1))
  if hard:
   put(m,t+.5*beat,tone(t,.22,root*2,.085,tr=1))
   if i%4==2:put(m,t,tone(t,.34,2800,.116,n=1))
  if i%8 in [0,3,4,6,7] and (hard or i%8!=7):
   note=root*[4,3,4,6,8,6,6,4.5][i%8]
   put(m,t,tone(t,1.42,note,.062,tr=1));put(m,t+.24,tone(t,1.45,note*2.003,.018))
def hit(t,g=1):
 for f in [92,164,2560,6100]:put(fx,t,tone(t,1.3 if f<100 else .55,f,g*(.44 if f<100 else .21),28,int(f>200),6,1))
def sweep(t,d,g=.25):
 u=np.arange(round(R*d))/R
 put(fx,t,tone(t,d,1200,g,n=1,dec=0)*np.sin(np.pi*u/d)**2)
 put(fx,t,tone(t,d,90,g*.53,540,dec=0)*np.sin(np.pi*u/d)**3)
for t in [3.9,10,24.8,29.5,33,40.3,49,54.75,56.35,59,61,63.95,64.55,70.1,76.5,99.5,106.9,112.5,113.2,131.5,132.25,138.8,147,152,166.6,171]:hit(t)
for t in [23,27,29,32,39.65,47.9,54,55.78,58.32,60.3,63.33,64,69.4,75,98.8,106.2,111.85,112.6,130.9,146.4]:sweep(t,.67)
for t in np.arange(69.1,72.45,.16):
 put(fx,t,tone(t,.14,1050,.16,110));hit(t+.34,.25)
for t in np.arange(27,34.5,.17).tolist()+np.arange(99,112.5,.145).tolist():sweep(t,.16,.107)
for t,d in [(24,3),(29,5),(48,2),(53,2),(60,4),(70,2),(103,5),(131.5,2)]:
 for y in rng.uniform(t,t+d,int(20*d)):put(fx,y,tone(y,.24,rng.uniform(300,4100),.106,n=1,dec=8))
for t in [66.3,66.87,76.8,77.4,93.5,94]:
 for f in [128,249,1100]:put(fx,t,tone(t,.28,f,.15,f*.54,.61,4,1))
for t,d in [(73,6),(98,14),(126,5)]:sweep(t,d,.165)
for t in [26.8,40.5,108,113,138.6,146.4]:
 for j in range(7):put(fx,t+.055*j,tone(t,1.36,440*2**(j/5),.064))
# Punchy brass motif, driven eighth notes and syncopated low strings
for lo,hi,beat in [(25,34,.395),(47,76,.348),(98,113,.36),(128,132,.39)]:
 for i,t in enumerate(np.arange(lo,hi,beat/2)):
  key=[146.83,174.61,220,196,146.83,130.81,116.54,110][(i//8)%8]
  n=key*[1,2,1.5,2,1,1.5,2.4,1.5][i%8]
  put(m,t,tone(t,.186,n,.044,tr=1,dec=1.9))
  if i%16 in [0,3,6,10]:
   for f in [n,n*1.501,n*2.006]:put(m,t,tone(t,.39,f,.035,1.015*f,tr=1,dec=2.7))
  if i%4==0:put(m,t,tone(t,.21,5400,.025,n=1))
for t in [29.5,40.32,49,54.75,56.35,59,63.95,64.55,70.1,106.9,112.5,131.5]:
 i=int(t*R);m[i-5200:i]*=np.linspace(1,.09,5200);m[i:i+7500]*=np.linspace(.09,1,7500)
 put(fx,t,tone(t,.68,76,.57,26,tr=.45,dec=3.8))
 put(fx,t+.036,tone(t,.29,3400,.19,n=1,dec=7))
 for j in range(6):put(fx,t+.063+j*.039,tone(t,.128,810+j*339,.063,354,n=.44))
for t in [54.7,56.35,59,64.55]:
 for j in range(3):put(fx,t+.015*j,tone(t,1.2,1174*1.498**j,.054,810,tr=1,dec=6))
def extend(a):
 out=np.zeros(186*R)
 for l,h in [(0,12),(12,93),(93,178)]:
  clip=a[l*R:h*R].copy()
  clip[:1440]*=np.linspace(0,1,1440);clip[-1440:]*=np.linspace(1,0,1440)
  put(out,shift(l),clip)
 return out
m=extend(m);fx=extend(fx)
for start in [12,97]:
 for f in [73.42,110,146.83,174.61]:
  put(m,start,tone(start,4.7,f,.064,1.015*f,tr=1,dec=1.6))
 for j in range(4):
  at=start+.88*j
  put(fx,at,tone(at,.43,95,.27,35,dec=5))
  put(fx,at+.17,tone(at,.3,75,.16,38,dec=5))
sweep(14.57,1.34,.136);sweep(99.74,1.26,.146)
for peak in [33.5,53,60.35,63,68.55,114.86,120.5,139.5]:
 u=np.arange(int(.44*R))/R
 put(fx,peak-.44,tone(peak,.44,146,.134,920,dec=.01,tr=.4)*np.sin(u*7.14)**3)
duck=1-.69*sig.convolve(abs(v),np.ones(14200)/430,mode='same').clip(0,1)
a=v*1.26+(m*.76+fx*.68)*duck
sf.write('mix.wav',np.tanh(np.array([a,a+.12*np.roll(m,310)*duck]).T*1.24)*.965,R)
