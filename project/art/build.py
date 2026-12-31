from math import *
import json,os,random,wave,array
from pathlib import Path
models=[]
def begin(n):
 global ps
 ps=[]; models.append(dict(name=n,parts=ps))
def ball(a,b,c):ps.append(['ball',a,b,c])
def box(a,b,c):ps.append(['box',a,b,c])
def rod(a,b,r,c,e=0):ps.append(['rod',a,b,r,c,e])
ink='141329';cloth='283958';red='dc1832';gold='ffb735';steel='687da1';jade='13ad91';pale='baffc7';skin='789254';ice='63f9ff'
begin('koshi')
ball([0,1.36,0],[.46,.55,.33],cloth)
box([0,1.013,0],[.821,.181,.578],ink)
box([0,1.016,.3],[.186,.134,.048],gold)
for i in range(5):box([0,1.21+.086*i,.284],[.694+.024*i,.071,.107],['364671','435683'][i%2])
ball([0,2.12,.03],[.34,.41,.36],ink)
ball([0,2.16,.24],[.315,.139,.18],'de8b60')
ball([0,1.99,.22],[.34,.174,.246],ink)
ball([0,1.791,.013],[.44,.16,.398],red)
for d in [-1,1]:
 ball([d*.15,2.16,.393],[.104,.042,.031],'fff9ce')
 rod([d*.04,2.18,.426],[d*.33,2.275,.31],.028,ink,.047)
 for j in range(4):rod([.14*d,2.32,.14-j*.08],[d*(.37+.023*j),2.51+.085*sin(j),-.16*j],.164,ink)
 rod([.31*d,1.1,.28],[.18*d,1.72,.33],.04,ink,.056)
box([0,2.31,.351],[.32,.11,.071],steel)
begin('hookhorn')
ball([0,-.257,0],[.165,.221,.159],jade)
rod([0,-.282,0],[0,-.714,0],.121,jade,.115)
for j in range(18):
 a=j*.227;r=.094-.013*a;ball([.208*sin(a),-.719-.046*a,.173*(1-cos(a))],[r]*3,jade)
ball([0,0,0],[.29,.276,.34],jade)
ball([0,-.158,.349],[.173,.054,.237],pale)
ball([0,-.081,.331],[.184,.089,.259],jade)
for d in [-1,1]:
 ball([d*.17,.053,.255],[.124,.083,.068],ink)
 ball([d*.19,.053,.28],[.114,.055,.067],gold)
 rod([d*.17,.13,-.08],[d*.349,.434,-.461],.067,pale)
 for i in range(5):rod([d*.1,-.23,-.15],[d*(.5-.04*i),.22-.136*i,-.55-.076*i],.119,'157878')
for j in range(14):
 a=j*.094; q=lambda x:[0,.226+.56*sin(x),.12+1.13*(1-cos(x))]
 rod(q(a),q(a+.123),.145-.081*a,gold,.141-.081*a)
rod([0,.766,.949],[0,.67,1.522],.061,'fff4ac')
for boss in [0,1]:
 begin(['raider','rahgol'][boss])
 ball([0,1.62,0],[.8,.73,.58],ink)
 for j in range(5):box([0,1.224+j*.184,.391],[.99+.1*j,.176,.27],steel if j%2 else '465671')
 ball([0,2.55,.153],[.495,.558,.434],skin)
 ball([0,2.32,.36],[.44,.313,.32],skin)
 box([0,2.29,.67],[.48,.061,.052],ink)
 for d in [-1,1]:
  rod([d*.33,2.56,.153],[d*.84,2.94,-.09],.19,skin)
  ball([.19*d,2.614,.52],[.168,.081,.063],ink)
  ball([.19*d,2.614,.56],[.119,.04,.052],'ff5521')
  rod([.25*d,2.18,.652],[.31*d,2.55,.74],.079,'fff5dd')
  ball([d*.7,2,0],[.44,.31,.52],steel)
  for i in range(3):rod([d*(.6+.127*i),2.18,.16],[d*(.7+.2*i),2.62-.064*i,.24],.103,gold if boss else ink)
  rod([d*.61,2,.54],[0,1.6,.59],.046,gold if boss else ink,.079)
  if boss:
   for i in range(6):rod([.23*d,2.96,.22-i*.108],[.53*d,3.36-.22*i,-.45-i*.083],.224,'e3efff')
begin('idol')
for i in range(9):
 a=(i-4)*.41;rod([0,0,0],[sin(a),cos(a)+.31,-.4],.136,ice)
ball([0,.18,.214],[.37,.35,.3],'d5ffff')
for d in [-1,1]:
 rod([.19*d,.38,.25],[.38*d,.8,.16],.149,ice)
 ball([d*.16,.208,.463],[.076,.032,.04],ink)
begin('axe')
rod([0,-.55,0],[0,1.55,0],.074,'422936',.076)
for d in [-1,1]:
 rod([0,1.31,0],[0,1.32,d*.58],.13,steel,.35)
 rod([0,1.32,.58*d],[0,1.32,.66*d],.36,'eadbff',.37)
begin('pagoda')
for i in range(3):
 y=2.3*i;w=5.4-i
 box([0,y,0],[w,2.4,3.3],'362441')
 for j in range(6):
  box([(j-2.5)*w/6,y,.0+1.67],[w/8,1.4,.09],['ffad51','e45933','6b3036'][j%3])
 for j in range(5):box([0,y+.93+.18*j,0],[w+2-.51*j,.21,4.5-.3*j],'1b1d37' if j else 'ad3235')
 for d in [-1,1]:
  rod([d*w/2,y+.8,2],[d*(w/2+1.7),y+1.7,2],.24,'212441')
rod([0,6.32,0],[0,8.62,0],.36,gold)
begin('lantern')
ball([0,0,0],[.36,.57,.36],'ff5028')
for j in range(7):rod([0,j*.16-.5,0],[0,j*.16-.47,0],.381-.016*(j-3)**2,'852136',.381-.016*(j-3)**2)
rod([0,-.5,0],[0,-1,0],.048,gold,.097)
Path('art/parts.json').write_text(json.dumps(models))
random.seed(42)
def make(n,d,fn):
 r=22050; data=array.array('h')
 for i in range(round(d*r)):
  t=i/r;data.append(int(28000*tanh(fn(t))*min(1,t*100,(d-t)*38)))
 with wave.open('assets/'+n+'.wav','w') as f:f.setparams((1,2,r,0,'NONE',''));f.writeframes(data)
def music(t,k):
 beat=[.333333333,.25][k];u=t/beat;v=u%1*beat;h=[146.83,116.54,130.81,98,146.83,174.61,130.81,110][int(u//8)%8];q=t%(8*beat);a=[293.66,349.23,440,523.25,587.33,440,349.23,293.66][int(u//2)%8]
 return sum(.097*sin(tau*h*i*q)*sin(pi*q/(8*beat)) for i in [.5,1,1.5,2.003])+.22*sin(tau*a*(t%(2*beat)))*exp(-8*(t%(2*beat)))+.68*sin(340*v+4*sin(34*v))*exp(-16*v)*[1,.13,.53,.26][int(u)%4]+random.uniform(-.067,.067)*exp(-60*v)
for k in range(2):make(['siege','inferno'][k],64*[1/3,.25][k],lambda t:music(t,k))
make('cut',.32,lambda t:sin(t*2600-3600*t*t)*.23*sin(t*9)+random.uniform(-.25,.25)*sin(9.8*t)**2)
make('warn',.32,lambda t:.38*sin(3300*t+1900*t*t)*exp(-6*t))
make('clash',.65,lambda t:exp(-7*t)*(.48*sin(350*t+5*sin(32*t))+.44*sin(2180*t)+.26*sin(5100*t)+random.uniform(-.38,.38)))
make('chime',.62,lambda t:exp(-5*t)*.3*sum(sin(tau*h*t) for h in [587,880,1174]))
