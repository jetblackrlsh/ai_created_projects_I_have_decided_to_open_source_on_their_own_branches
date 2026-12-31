import math,json,subprocess
from pathlib import Path
M=[]
def model(n,s=.65):
 global L
 L=[];M.append(dict(name=n,parts=L,scale=s))
def ball(x,y,z,a,b,c,k):L.append(['ball',[x,y,z],[a,b,c],k])
def rod(a,b,r,c,e=None):L.append(['rod',a,b,r,c,r if e is None else e])
def ring(x,y,z,r,w,c):
 for i in range(12):
  def at(j):return [x+r*math.cos(j*math.pi/6),y+r*math.sin(j*math.pi/6),z]
  rod(at(i),at(i+1),w,c)
K='12102b';G='ffbb37';W='fff6db';A='93ff31';B='244bbb';C='32edff';R='e62646';O='77cb66';F='ffaa23'
for k,n in enumerate(['warp','orc','rush']):
 model(n)
 skin=['f7b180',O,F][k];suit=[B,'8229a0',F][k]
 ball(0,2.28,0,.61,.78,.414,suit);ball(0,1.74,0,.486,.365,.358,K);ball(0,1.9,0,.52,.134,.39,G)
 ball(0,3.45,0,.57,.591,.548,skin);ball(0,3.15,.113,.416,.267,.367,skin)
 ball(0,3.125,.47,.172,.035,.035,K)
 for d in [-1,1]:
  ball(.615*d,2.72,0,.316,.3,.346,[W,'b76acd',K][k])
  ball(.243*d,3.5,.45,.284,.181,.101,B if not k else K)
  ball(.242*d,3.5,.50,.206,.117,.084,W)
  ball(.218*d,3.5,.571,.083,.108,.034,C if not k else G)
  ball(.218*d,3.5,.608,.045,.082,.016,K)
  rod([.05*d,3.59,.58],[.47*d,3.721,.39],.044,K)
  if k==0:
   rod([.55*d,2.79,.22],[0,2.32,.438],.051,G)
   ball(.49*d,2.839,.303,.14,.14,.09,G)
  if k==1:
   rod([.42*d,3.49,0],[1.07*d,3.79,-.21],.21,O,0)
   rod([.26*d,3.07,.398],[.33*d,3.37,.64],.107,W,0)
   for j in range(3):rod([d*(.576+.13*j),2.902,0],[d*(.61+.3*j),3.47-.095*j,0],.146,W,0)
  if k==2:
   ball(.399*d,3.903,0,.181,.229,.15,K)
   ball(.198*d,3.27,.484,.201,.153,.147,W)
   for i in range(5):
    ball(d*(.21+.105*math.cos(i*4)),2.19+.163*i,.35,.072,.053,.044,K)
   for j in range(3):ball(d*(.09+.119*j),3.843,.409-.05*j,.058,.051,.046,K)
 if k==0:
  ball(0,3.826,-.122,.612,.367,.602,K)
  for j in range(-4,5):rod([.117*j,3.856,.173],[.192*j-.28,4.41-.088*abs(j),-.45],.214,'201d56',0)
  ring(0,2.577,.439,.268,.036,C)
  for j in range(4):rod([-.21+j*.105,2.56+.11*(-1)**j,.468],[-.105+j*.105,2.56-.11*(-1)**j,.468],.039,W)
 if k==1:
  for j in range(6):rod([0,3.927-.032*j,.315-.128*j],[0,4.45-.058*j,.181-.175*j],.19,R,0)
 if k==2:ball(0,3.343,.621,.103,.078,.096,K)
model('crown',1)
ball(0,0,0,.307,.307,.155,K);ring(0,0,.112,.267,.021,G)
for d in [-1,1]:
 rod([.177*d,.101,.175],[.103*d,-.06,.175],.032,A)
 rod([.103*d,-.06,.175],[0,-.06,.175],.032,A)
rod([0,-.06,.175],[0,.18,.175],.037,A);ball(0,-.159,.17,.043,.043,.022,G)
model('pod',.71)
ball(0,0,0,1,1.39,1,K)
for i in range(8):
 x=math.sin(i*.7854);z=math.cos(i*.7854)
 ball(x*.724,-.12,z*.724,.353,1.2,.353,'983575' if i%2 else '80829d')
 ball(x*1.063,0,z*1.063,.076,.624,.076,A)
 rod([x*.77,.46,z*.77],[x*1.27,1.82,z*1.27],.232,K,0)
ball(0,0,0,1.129,.093,1.129,G)
model('stone',1)
for x,y,z,r,c in [(0,0,0,.94,'793640'),(.24,.2,0,.807,'b75b3e'),(-.47,.34,.05,.631,'ea945e')]:
 rod([x,y-.87*r,z],[x,y+.54*r,z],r,c,.792*r)
model('cactus',1)
rod([0,0,0],[0,2.44,0],.208,'177766');ball(0,2.44,0,.2,.2,.2,'339774')
for d in [-1,1]:
 y=1+.36*d
 rod([0,y,0],[d*.592,y,0],.145,'2c8b71')
 rod([d*.592,y-.112,0],[d*.592,y+.67,0],.145,'35ae79')
model('mesa',1)
for j,c in enumerate(['a24647','cf6446','953641','ec9153','ffc181']):
 rod([0,j*.84,0],[0,j*.84+.855,0],2.7-j*.281,c,2.22-j*.18)
Path('art/parts.json').write_text(json.dumps(M))
subprocess.run(['node','art/geometry.mjs','engine/art/sculpt.mjs','art/parts.json','.'],check=True)
