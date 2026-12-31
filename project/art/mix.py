import numpy as np,soundfile as sf
from scipy import signal
np.random.seed(75)
R=24000; N=160*R
def blank():return np.zeros((N,2))
v=blank();m=blank();e=blank()
def add(b,t,x,g=1,p=0):
 i=round(t*R);x=x[:N-i]*g
 b[i:i+len(x),0]+=x*(1-p)**.5;b[i:i+len(x),1]+=x*(1+p)**.5
def stamp(t):
 n=round(1000*t);return f'00:{n//60000:02}:{n//1000%60:02},{n%1000:03}'
sub=open('en.srt','w');mouth=open('mouth','w')
l=0
for i,(line,t) in enumerate(zip(open('lines'),[10.6,16,21.55,26.1,29.65,34.1,37.7,51.75,54.1,59.65,66.5,77.35,88.15,118.25,136.9,144.25,154.45])):
 x,r=sf.read(f'{i}.wav');x=signal.resample(x,round(len(x)*R/r));x*=.107/np.mean(x*x)**.5
 if line[0]=='A':x*=.92+.32*np.sin(np.arange(len(x))*2*np.pi*83/R)
 add(v,t,x)
 for j in range(1,5):add(v,t+.074*j,x,.14**(j*.61)*(.96 if i in [6,9,15,16] else .46),.6*(-1)**j)
 a=line[2:].strip().split();b=t
 while a:
  k=min(len(a),15)
  if k<len(a):k=max([j+1 for j in range(4,k) if a[j][-1] in ',.!?'] or [k])
  d=b+len(x)/R*k/len(line[2:].split());l+=1
  print(l,stamp(b)+' --> '+stamp(d),' '.join(a[:k]),'',sep='\n',file=sub)
  b=d;a=a[k:]
 if line[0] in 'WCO':
  for j in range(0,len(x),1500):print(f'if t>={t+j/R:.5f} && t<{t+(j+1500)/R:.5f} {{return {min(1,np.mean(x[j:j+1500]**2)**.5*7):.3f}}}',file=mouth)
sub.close();mouth.close()
entries=[(line.splitlines()[1],line.splitlines()[2],speaker) for line,speaker in zip(open('en.srt').read().strip().split('\n\n'),'N N N W O W O W O AI O O W C C W W AI W'.split())]
duck=np.ones(N)
for i,line in enumerate(open('extra')):
 if i in (6,9):continue
 start,words=line.strip().split('|');t=float(start)
 x,r=sf.read(f'n{i}.wav')
 x=x[round(r*.04):]
 x=x*(.111/np.mean(x*x)**.5)
 d=len(x)/R
 add(v,t,x);add(v,t+.095,x,.086,-.15)
 entries.append((stamp(t)+' --> '+stamp(t+d),words,'N'))
 j=int(t*R);n=len(x)
 duck[j-3600:j+n+4800]=np.r_[np.linspace(1,.54,3600),np.full(n,.54),np.linspace(.54,1,4800)]
with open('en.srt','w') as sub,open('speakers','w') as who:
 for i,(time,phrase,speaker) in enumerate(sorted(entries)):
  print(i+1,time,phrase,'',sep='\n',file=sub);print(speaker,file=who)
def noise(t,f,lo=55):
 x=signal.sosfilt(signal.butter(2,[lo,f],fs=R,btype='bandpass',output='sos'),np.random.randn(len(t)));return x/x.std()
def fx(s,kind,d=1,g=1,p=0):
 t=np.arange(round(R*d))/R;u=t/d;sin=lambda x:np.sin(6.283*x)
 if kind=='hit':x=(.38*sin(40*t-2*np.exp(-t*38))+.2*noise(t,190)+.12*noise(t,6500)*np.exp(-u*21))*np.exp(-4*u)
 if kind=='air':x=(.084*noise(t,780)+.038*noise(t,5200))*np.sin(u*np.pi)**2
 if kind=='warp':x=(.16*sin(72*t-28*np.exp(-u*6)+.4*sin(42*t))+.065*noise(t,3200)+.08*sin(580*t-265*t*u))*np.exp(-3*u)
 if kind=='ai':x=.105*sin(t*(800+430*(u>.34)))*np.sin(u*np.pi)**2
 if kind=='stone':x=.083*(noise(t,420)+noise(t,4600)*np.random.rand(len(t)))*np.exp(-u*3)
 add(e,s,x*np.minimum(1,t*600)*np.minimum(1,(d-t)*120),g,p)
for s in [0,9,25,45,51,65,81,98,110,122,135,146,153]:
 d=min(10,160-s);fx(s,'air',d,.22)
for s in [1.1,2.55,3.5,5,7,45.65,49,50,81.75,83,84.85,86.15,98.5,100.2,102,103.6,105.4,107,108,122,124,126,127,128.1,129.6,130.4,131.1,147,148,149.5,151,155.2]:fx(s,'air',1.32,1,(-1)**int(s*3)*.68)
for s in [8,49,84.5,132,149,156]:fx(s,'hit',2.6,1.25);fx(s,'stone',3,.9)
for s in [46,47,48.1,49,84.55,85.2,110,111.5,113,114.6,115.35,116.1,124.3,155.7]:fx(s,'warp',1.14)
for s in [59.22,60,64.8,83.95,107.25,107.58,143.83]:fx(s,'ai',.26)
for s in np.arange(93,98,.41667):fx(s-.13,'air',.32,1.25,.5*np.sin(s*7));fx(s,'hit',.21,.32)
for s in np.arange(99,109,.18):fx(s,'stone',.18,.53)
for s in [8,10,49.8,50.3,110.6,112.1,113.6,127,128,129,130,130.6,131.3,132,132.4,133]:fx(s,'stone',1.65);fx(s,'hit',.89,.78,.44*np.cos(3*s))
fx(152,'air',1.9,.43)
for j in range(640):
 s=j/4
 if 48.9<s<52 or 131.9<s<135 or 143<s<146 or 151.8<s<155.6:continue
 hot=s<9 or 44<s<49 or 81<s<88 or 93<s<118 or 122<s<132 or s>=146
 g=1 if hot else .49
 f=36.71*2**([0,0,-2,3,-5,-5,-2,-1][j//8%8]/12)
 if j%8==0:
  t=np.arange(R*3)/R
  for k in [1,2,3,4,6,8,12]:
   z=sum(np.sin(6.283*t*f*k*b+.24*np.sin(28*t)) for b in [.997,1.003])
   add(m,s,z*np.minimum(1,t*4)*np.minimum(1,3-t),.024*g/k**.51,np.sin(k)*.62)
 if j%(1 if hot else 4)==0:
  t=np.arange(R//2)/R;a=f*[4,6,8,4,12,8,6,8][j%8]
  add(m,s,signal.sawtooth(6.283*t*a,.7)*np.minimum(1,t*55)*np.exp(-t*10),.092*g,.42*(-1)**j)
 if j%8 in ([0,3,5,6] if hot else [0]):fx(s,'hit',.57,.39*g)
 if hot and j%4==2:fx(s,'stone',.22,.42)
 if j%2==0 and (hot or 20<s<30 or 134<s<143):
  t=np.arange(R)/R;a=146.83*2**([0,7,12,14,15,14,7,3,0,7,10,12,7,5,3,-1][j//2%16]/12)
  add(m,s,sum(np.sin(6.28*a*k*t+.14*np.sin(31*t))/k for k in range(1,6))*np.minimum(1,t*14)*np.exp(-t*4),.061*g)
for s in [50.86,51.08,81.97,86.54,98.63,107.51,126.86,129.43,155.91]:
 fx(s,'hit',.47,.58)
 fx(s-.26,'air',.46,.83,.64*np.sin(s))
for s in [48.5,84.3,109.47,114.17,124.37,131.3,146.52,155.05]:
 t=np.arange(int(.53*R))/R
 add(e,s,np.sin(6.283*(58*t+515*t*t))*t*t*.31)
for s in [103,104.5,106,107.5,109]:
 fx(s,'ai',.14,.41)
for s in [147,147.74,148.48,149.22,149.96,150.7]:
 fx(s,'warp',1.43,.38,np.sin(s*4)*.77)
mix=v+(m+e)*duck[:,None];mix[-R:]*=np.linspace(1,0,R)[:,None]
sf.write('mix.wav',np.tanh(mix*2.1)*.96,R)
