import math,json
from math import sin,cos,sqrt
models=[]
def model(n,s=.65):
 global parts
 parts=[];models.append(dict(name=n,scale=s,parts=parts))
def b(x,y,z,a,h,d,c):parts.append(['ball',[x,y,z],[a,h,d],c])
def rod(a,z,r,c,e=0):parts.append(['rod',a,z,r,c,e])
R='e62537';W='fff6e9';K='160f2b';G='ffb72c';L='84d34f';F='125e46';A='a5ff23'
for k in range(2):
 model(['chef','vego'][k])
 skin=L if k else 'ffad78';cloth=F if k else R
 b(0,2.27,0,.63,.81,.42,cloth);b(0,1.64,0,.5,.33,.35,cloth)
 b(0,3.45,0,.56,.59,.531,skin);b(0,3.155,.112,.46,.26,.364,skin)
 b(0,3.10,.476,.18,.032,.043,K);b(0,3.31,.531,.095,.075,.085,skin)
 for d in (-1,1):
  b(.655*d,2.68,0,.33,.31,.35,'689b2b' if k else R)
  b(.235*d,3.475,.453,.317,.212,.115,K)
  b(.231*d,3.465,.522,.206,.112,.086,W)
  b(.205*d,3.465,.59,.081,.107,.032,G if k else '34dfff')
  b(.205*d,3.465,.62,.044,.079,.016,K)
  b(.18*d,3.50,.635,.024,.024,.012,W)
  rod([.054*d,3.56,.577],[.469*d,3.71,.43],.057,K,.039)
  if k:
   rod([.424*d,3.49,0],[1.03*d,3.78,-.26],.205,L)
   rod([.279*d,3.03,.429],[.318*d,3.25,.54],.085,W)
   for f in range(3):rod([d*(.64+.166*f),2.9,0],[d*(.684+.31*f),3.47-.154*f,0],.14,W)
  else:
   rod([.422*d,2.89,.29],[.37*d,2.04,.37],.05,W,.05)
 if k:
  for f in range(-4,5):rod([.097*f,3.83,.144],[.184*f,4.54-.034*f*f,-.35+.162*cos(f*7)],.181,'30ac45' if f%2 else '96cf33')
  b(0,1.84,.36,.194,.127,.055,G)
 else:
  parts.append(['box',[0,1.41,.414],[1.055,1.16,.072],W])
  b(0,1.87,.313,.562,.23,.139,W)
  rod([0,2.716,.46],[0,2.3,.46],.201,W)
  rod([-.18,2.72,.475],[.18,2.72,.475],.039,W,.039)
  b(0,3.89,-.06,.624,.38,.604,W)
  for j in range(7):b(.435*sin(j*.898),4.25+.05*cos(j*3),.414*cos(j*.898),.341,.394,.337,W)
  b(0,4.31,0,.52,.426,.536,W)
model('pizza',1)
b(0,0,0,1,1,.118,'d97017')
for d in [-1,1]:
 b(0,0,d*.046,.906,.906,.11,'ffca3a')
 for i in range(25):
  a=i*2.4;r=.152*sqrt(i);b(r*sin(a),r*cos(a),d*(.156-.066*r*r),.104,.104,.021,'c7182a')
model('jaw',1)
b(0,.2,0,.897,.286,.87,'3d9920');b(0,.04,0,.857,.205,.846,'c92245')
for j in range(12):
 a=j*.5236
 rod([.733*cos(a),.042,.733*sin(a)],[.692*cos(a),-.395,.692*sin(a)],.109,W)
model('bloom',1)
for j in range(9):b(.38*cos(j*.698),.38*sin(j*.698),0,.223,.223,.12,'ff4383' if j%2 else 'ff9c62')
b(0,0,.114,.273,.273,.18,G)
model('thorn',1)
for j in range(6):
 a=j*.167
 rod([sin(a*6)*.12,a,0],[sin((a+.167)*6)*.12,a+.167,.0],.112,F if j%2 else '44a825',.116)
 rod([sin(a*6)*.12,a,0],[.38*(-1)**j,a+.226,.065],.08,A)
open('art/parts.json','w').write(json.dumps(models,indent=1))
