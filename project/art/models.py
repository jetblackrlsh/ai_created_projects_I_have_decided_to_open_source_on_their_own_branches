import json,math
from pathlib import Path
from math import sin,cos
models=[]
def model(n,s=.65):
 global parts
 parts=[];models.append(dict(name=n,scale=s,parts=parts))
def ball(a,b,c):parts.append(['ball',a,b,c])
def box(a,b,c):parts.append(['box',a,b,c])
def rod(a,b,r,c,e=None):parts.append(['rod',a,b,r,c,r if e==None else e])
ink='151026';white='FFF8EA';gold='FFBC38';ice='66F8FF';red='FF2249'
for k,n in enumerate(['jet','muse','savannah','tecton','vamp','omega','holy']):
 model(n)
 skin=['914C37','FFBF9A','FFE1D9','64952A','9692B0','986781','8E3BEA'][k]
 col=['191628','5B31AF','BAC6E3','568B29','39203D',skin,skin][k]
 hair=['291823','391468',ink][min(k,2)]
 big=k>=3; y=[3.4,3.4,3.47,3.71,3.53,4.22,4.22][k];r=.73 if k==3 else .61
 ball([0,2.26,0],[.48 if not big else .74,.72,.36 if not big else .47],col)
 ball([0,1.78,0],[.49 if not big else .71,.32,.41],'66311E' if k==3 else ink)
 ball([0,y,0],[r,.71,.59],skin)
 if k<=2:
  ball([0,y+.16,-.22],[.73,.8,.67],col if k==0 else hair)
  if k==0:
   ball([0,y-.35,.16],[.53,.36,.44],hair)
   rod([-.48,2.76,.31],[.4,1.78,.35],.082,ink)
   box([.23,1.97,.44],[.64,.35,.21],'352C46')
   box([.24,2.04,.56],[.43,.043,.03],gold)
  else:
   ball([0,y-.57,-.51],[.75,1.38,.47],hair)
   ball([0,y+.44,.19],[.66,.37,.47],hair)
   for j in range(9):
    x=(j-4)*.124
    rod([x,y+.46,.57-x*x],[x-.046,y+.11+(.1 if k==1 else .01)*cos(j),.65-x*x],.109,hair,.023)
  if k==1:
   for j in range(31):
    x=.39*cos(j*5);ball([x,2.32+.48*sin(j*7),.32-x*x],[.027]*3,white)
   ball([0,2.59,.38],[.11,.13,.06],gold)
  if k==2:
   for j in range(5):box([0,2.01+j*.15,.33],[.41,.056,.066],'627196')
 else:
  ball([0,2.85 if k<5 else 3.21,0],[.89,.67,.5],col)
  if k==3:
   ball([0,y-.3,.31],[.54,.38,.44],'B6D853')
   ball([0,y-.13,.73],[.14,.086,.068],ink)
   rod([-.77,3.09,.42],[.68,1.95,.42],.116,'EBE0BF')
  if k==6:
   box([0,2.95,.71],[.13,1.09,.09],gold);box([0,3.14,.71],[.64,.13,.09],gold)
 for d in [-1,1]:
  if k<=2:
   for j in range(5):
    x=d*(.51+.063*j);z=.29-j*.16
    rod([x,y+.26,z],[x+d*.12,y-1.14+.18*cos(j),z+.14],.106,hair if k!=1 or j%2 else '864DD5',.052)
   if k==1:ball([d*.669,y-.3,.49],[.068,.135,.06],gold)
   if k==0:box([d*.28,2.4,.32],[.05,.67,.06],white)
  else:
   rod([d*.45,y+.06,.01],[d*.97,y+(.91 if k==3 else .38),-.14],.23,col,.013)
   ball([d*.42,2.86 if k<5 else 3.26,.26],[.49,.36,.39],col)
   if k!=6:rod([d*.18,y-.26,.73 if k==3 else .54],[d*.15,y-.52,.74 if k==3 else .56],.069,white,.01)
  x=d*.24
  ball([x,y,.526],[.19,.15,.077],white if k<4 else ink)
  ball([x,y,.593],[.104,.139,.047],['9D5224','A341EF',red,'F9CC16',red,red,ice][k])
  if k<5:ball([x,y,.634],[.061,.088,.03],ink)
  ball([x-.026,y+.052,.663],[.034]*3,white)
  rod([d*.061,y+.129,.612],[d*.445,y+.241,.49],.049,ink,.029)
 ball([0,y-.29,.756 if k==3 else .59],[.16,.034,.03],ink if k else 'DE8961')
model('blade')
for j,c in enumerate(['FF3056','FF7816','FFE641','55FF99','1EDDFF','4960FF','B43CFF']):
 rod([(j-3)*.053,.22,0],[0,2.68,0],.048,c,.011)
box([0,.21,0],[.8,.11,.2],gold);rod([0,-.36,0],[0,.23,0],.08,ink)
model('death')
rod([0,.16,0],[0,2.73,0],.223,'8333FF',.02);rod([0,.23,.17],[0,2.71,0],.077,ice,.013);box([0,.23,0],[.79,.13,.21],ice)
model('axe')
rod([0,-.62,0],[0,1.53,0],.084,'2448AC')
for d in [-1,1]:
 for s in [-1,1]:rod([0,1.18,0],[d*.692,1.18+s*.57,0],.27,ice,.026)
model('wing')
for j in range(27):
 q=j/26
 rod([2.21,1.76,0],[.35+4.01*q,-1.64+1.31*q-.48*cos(q*18.85),-.31*q],.144,ink if j%9==0 else 'A21446',.118)
rod([0,0,0],[2.56,2.27,0],.23,ink,.027)
model('spire',1)
for j in range(5):
 x=.51*cos(j*5);z=.54*sin(j*5)
 rod([x,-1,z],[x*3,3+2.46*cos(j*4),z*3],.64,['E6264A','A30B47','FF5477'][j%3],.016)
model('tower',1)
box([0,-6,0],[4,12,4],'251B39')
for j in range(13):
 for h in range(6):
  box([h*.63-1.57,-.5-j*.89,2],[.42,.52,.055],['101225','5B284E','F87655','101225','101225'][(j*37+h*17+j*h)%5])
box([0,.19,0],[3,.42,3],'392143');rod([0,.12,0],[0,2.65,0],.063,ink)
json.dump(models,open('art/parts.json','w'))
