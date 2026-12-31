"""Bloodshot vigil.blood portrait, body, arcades and feather fan. Units match film."""
import math,json
from pathlib import Path
models=[]
def new(name):
 global parts
 parts=[];models.append(dict(name=name,parts=parts))
def ball(a,r,c):parts.append(['ball',a,r,c])
def rod(a,b,r,c,e=None):parts.append(['rod',a,b,r,c,r if e==None else e])
def box(a,b,c):parts.append(['box',a,b,c])
def ring(y,r,w,c,count=32):
 def pt(i):return (r*math.sin(i*math.tau/count),y,r*math.cos(i*math.tau/count))
 for i in range(count):rod(pt(i),pt(i+1),w,c)
gold='ffb532';skin='ffcea9';ivory='fff7eb';ink='1a112b'
for k,name in enumerate(['micheal','healer','elder','crone']):
 new(name)
 h=k%2;old=k>=2
 hair=('421c94' if h else 'c7c9da' if old else 'ffae32')
 cloth='411563' if h else '183672'
 trim='e83e87' if h else ivory
 rod((0,1.36,0),(0,2.44,0),.361,cloth,.469)
 ball((0,2.44,0),(.59,.193,.394),trim)
 ball((0,2.40,0),(.594,.113,.414),gold)
 ball((0,1.51,0),(.46,.16,.405),gold)
 rod((0,2.48,.434),(0,2.13,.465),.127,'ff62d7' if h else '2286e3',0)
 rod((0,2.46,0),(0,2.9,0),.19,skin)
 if h:
  rod((0,.15,0),(0,1.52,0),.72,cloth,.37)
  ring(.27,.68,.044,trim);ring(.39,.65,.018,gold)
  ball((0,2.8,-.36),(.783,1.141,.431),hair)
  ball((0,3.734,.04),(.61,.307,.489),hair)
  ball((0,3.97,-.29),(.431,.371,.452),'6136b5')
  ring(3.92,.37,.037,gold)
 else:
  ring(4.23,.52,.036,gold)
  ring(4.23,.457,.012,'fff6ae')
  rod((0,1.46,-.35),(0,.46,-.61),.3,cloth,.46)
 ball((0,3.2,0),(.558,.588,.528),skin)
 ball((0,3.348,-.16),(.625,.609,.612),hair)
 ball((0,2.916,.46),(.104,.014,.032),'6c2737')
 rod((0,3.055,.49),(0,3.046,.584),.045,skin,0)
 for d in (-1,1):
  ball((.533*d,3.129,-.017),(.103,.143,.08),skin)
  ball((.219*d,3.182,.469),(.16,.131,.064),ink)
  ball((.219*d,3.17,.482),(.151,.117,.061),ivory)
  ball((.208*d,3.17,.531),(.092,.108,.028),'8e3ec8' if h else 'ad540e')
  ball((.208*d,3.19,.558),(.065,.087,.019),ink)
  ball((.208*d-.032,3.24,.574),(.026,.026,.016),ivory)
  rod((.076*d,3.314,.53),(.405*d,3.422,.386),.039,ink,.008)
  rod((.22*d,3.29,.521),(.452*d,3.345,.391),.036,ink,0)
  rod((.475*d,3.609,.245),(.591*d,3.2-(1.08 if h else .19),.286),.146,hair,0)
  rod((.35*d,3.754,.306),(.511*d,3.242,.339),.127,hair,0)
  if h:rod((.573*d,3.03,.17),(.573*d,2.77,.17),.07,gold,0)
  if old:
   for j in range(3):rod((.226*d,3.05-j*.047,.471),(.38*d,3.07-j*.045,.36),.011,'984932',.006)
  ball((.529*d,2.34,0),(.248,.227,.259),trim)
  if h:ball((.29*d,.14,0),(.18,.145,.31),ink)
 for i in range(6):
  x=-.42+.159*i
  rod((x,3.732,.359-x*x),(x+(-.142 if h else .111),3.444+.106*math.sin(i*7.9),.567-x*x),.128,hair,0)
  if not h:rod((x,3.657,.092),(x+.215,4.01+.113*math.sin(i*4),-.094),.189,hair,0)
 if h:ball((0,3.499,.49),(.067,.082,.066),'ff6ddf')
for d,name in [(-1,'west'),(1,'east')]:
 new(name)
 for i in range(13):
  f=i/12
  a=(d*(.26+f*1.75),.01+1.42*f,-.26*f)
  z=(d*(.98+f*2.44),-1.16+f*1.43+f*f*1.64,-.43*f)
  rod(a,z,.209,ivory if i%2==0 else 'b7d1ff',0)
  rod((a[0],a[1]+.07,a[2]+.113),[u*.58+v*.42+(.12 if j==2 else 0) for j,(u,v) in enumerate(zip(z,a))],.188,ivory,0)
 rod((0,0,0),(d*2,1.43,-.25),.113,gold)
new('sword')
rod((0,-.27,0),(0,.26,0),.065,gold)
rod((-.29,.26,0),(.29,.26,0),.062,gold)
ball((0,-.27,0),(.107,)*3,gold)
rod((0,.26,0),(0,1.89,0),.14,'fff0ac',0)
new('arcade')
sand='d78c6c'
for d in (-1,1):
 x=1.85*d
 rod((x,0,0),(x,3.87,0),.245,sand)
 for y in (.26,3.77):
  box((x,y,0),(.74,.51,.74),'ffcb95')
  box((x,y+.24,0),(.79,.08,.79),gold)
def arch(j):return (1.85*math.cos(j*math.pi/16),3.84+1.85*math.sin(j*math.pi/16),0)
for n in range(16):rod(arch(n),arch(n+1),.309,sand if n%2 else 'efac85')
new('city')
box((0,1.8,0),(1.78,3.6,2),'aa6258')
ball((0,3.6,0),(.83,.73,.81),'375686')
rod((0,4.18,0),(0,5.02,0),.07,gold,0)
for x in [-.42,0,.42]:
 box((x,2.86,1.01),(.21,.77,.045),'351e45')
 ball((x,3.07,1.01),(.107,.262,.043),'ffbd54')
Path('art/parts.json').write_text(json.dumps(models))
