from math import *
import json
models=[]
def new(name,s=1):
 global parts
 parts=[]
 models.append(dict(name=name,scale=s,parts=parts))
def ball(x,y,z,w,h,d,c):parts.append(['ball',[x,y,z],[w,h,d],c])
def rod(a,b,r,c,e=None):parts.append(['rod',a,b,r,c,r if e==None else e])
def box(x,y,z,w,h,d,c):parts.append(['box',[x,y,z],[w,h,d],c])
dark='20162d';snow='fff6e7';gold='ffbc36';fur='e2f6ff';ice='93c6ec';skin='944d32'
for k,col in enumerate(['ed2030','10bb66','6b31c7']):
 new(['jet','green','muse'][k],.68)
 hair='402080' if k==2 else '201625'
 face='bb704a' if k==2 else skin
 ball(0,0,0,.55,.57,.53,face)
 ball(0,.18,-.16,.625,.609,.612,hair)
 ball(0,-.4,-.38,.72,1.1,.39,hair) if k==2 else ball(0,-.356,.083,.44,.265,.439,hair)
 for d in [-1,1]:
  ball(.215*d,.02,.48,.16,.116,.065,snow)
  ball(.2*d,.016,.54,.081,.10,.036,dark)
  ball(.192*d,.05,.573,.023,.023,.014,snow)
  rod([.04*d,.113,.565],[.427*d,.222,.387],.044,hair,.015)
  for j in range(7):
   a=j*.45
   rod([.33*d,.53,.18],[d*(.58+.06*cos(j))*cos(a),-.34-.54*sin(a),.39-.9*sin(a)],.115,hair,.075)
  rod([.465*d,.48,.38],[.54*d,-.28,.31],.058,gold if k==2 else hair,.028)
  if k==2:
   for i in range(5):rod([.49*d,.29,.45],[.49*d+.19*sin(i*1.257),.29+.19*cos(i*1.257),.45],.067,gold,0)
 ball(0,-.135,.517,.086,.069,.066,face)
 ball(0,-.274,.494,.136,.026,.033,snow)
 ball(0,-1.15,0,.6,.737,.392,col)
 ball(0,-.72,-.22,.686,.383,.415,col)
 ball(0,-1.76,0,.54,.17,.39,dark)
 for d in [-1,1]:
  rod([.49*d,-.82,.22],[.25*d,-1.42,.34],.069,snow)
  rod([.124*d,-.79,.34],[.125*d,-1.21,.41],.022,gold)
new('orange',.71)
ball(0,0,0,.779,.75,.756,'ff750d')
ball(0,.396,0,.692,.147,.679,snow);ball(0,.408,0,.709,.074,.688,'de234f')
ball(.186,.781,0,.244,.088,.127,'4ca343')
for d in [-1,1]:
 ball(.235*d,.086,.661,.192,.239,.106,snow);ball(.235*d,.087,.741,.116,.183,.053,dark)
 ball(.205*d,.151,.792,.038,.041,.021,snow)
 rod([.63*d,0,0],[1.03*d,.11,.26],.063,dark);ball(1.04*d,.11,.29,.17,.19,.16,snow)
 rod([.27*d,-.6,0],[.35*d,-1.1,0],.063,dark);ball(.35*d,-1.1,.12,.22,.14,.29,snow);rod([.35*d,-1.27,-.14],[.35*d,-1.27,.31],.059,'504b76')
ball(0,-.196,.713,.19,.088,.044,dark)
new('beast',.55)
navy='213149'
ball(0,1.83,0,.89,.69,.61,ice);ball(0,2.58,0,1.09,1.01,.71,fur);ball(0,3.29,0,1.48,.68,.78,ice)
ball(0,4.16,.51,.88,.88,.77,fur);ball(0,4.04,.87,.68,.63,.51,navy)
ball(0,3.78,1.24,.49,.29,.18,'7e1732');ball(0,4.05,1.38,.25,.114,.104,dark)
for d in [-1,1]:
 ball(.31*d,4.24,1.314,.137,.091,.063,'ff5523')
 rod([.065*d,4.265,1.37],[.81*d,4.59,1.1],.13,ice,0)
 rod([.31*d,3.98,1.38],[.25*d,3.606,1.45],.096,snow,0)
 ball(.575*d,3.23,.39,.68,.49,.49,fur)
 for i in range(7):
  x=d*(.47+.148*i)
  rod([x,3.74-.04*i,.24],[x*1.23,2.77+.28*sin(i*7),.69],.214,fur,0)
  rod([x*.41,4.54,.7],[x*.68,5.09+.19*cos(i*2),.67],.18,ice,0)
new('paw',.55);ball(0,0,0,.56,.56,.56,navy)
for j in range(4):rod([j*.24-.36,-.13,.27],[j*.24-.36,-.69,.59],.14,'586483',0)
for n in [3.3,1.6]:
 new('edge' if n>2 else 'broken',.59)
 rod([0,-.42,0],[0,.47,0],.084,dark);box(0,.41,0,1.24,.155,.27,gold)
 box(0,.48+n*.5,0,.89,n,.21,'861fee')
 for d in [-1,1]:
  rod([.434*d,.49,0],[.434*d,.48+n,0],.042,'e5baff')
  for j in range(int(n*2)):rod([-.39,.48+j*.5,.112*d],[.38,.87+j*.5,.112*d],.035,'d993ff')
 if n>3:rod([0,3.72,0],[0,4.56,0],.46,'bf73ff',0)
new('spire')
for j in range(5):
 x=1.15*sin(9*j);rod([x,-1,cos(j)],[x*1.7,3+2*cos(j*12.1),cos(j)],.89,['4089c9','7fe8f9','4963ac'][j%3],.036)
json.dump(models,open('art/parts.json','w'))
