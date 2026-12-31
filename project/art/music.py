from pathlib import Path
src=Path('art/mix.py').read_text()
exec(src[:src.index('sub=open')]+src[src.index('def noise'):src.index('mix=v+')])
for i,a in enumerate([0,96]):
 t=m[a*R:(a+8)*R].mean(1)
 t[:900]*=np.linspace(0,1,900);t[-900:]*=np.linspace(1,0,900)
 sf.write('assets/'+['orbit','chase'][i]+'.wav',t*3,R)
for name,kind,d in [('burst','warp',.5),('warn','ai',.16),('strike','hit',.48),('ring','ai',.37)]:
 e=blank();fx(0,kind,d);sf.write('assets/'+name+'.wav',e[:round(R*d),0],R)
x,r=sf.read('assets/strike.wav')
t=np.arange(len(x))/r
x+=.34*np.sin(2*np.pi*(460*t+2.3*np.sin(66*t)))*np.minimum(1,t*900)*np.exp(-t*17)
sf.write('assets/strike.wav',x*.84,r)
