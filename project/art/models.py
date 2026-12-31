# Film-space pivot models from grounds.blood portrait, person, shade, table, chair and beast.
import json,math
from math import sin,cos,pi
models=[]
def model(n):
 global P
 P=[];models.append(dict(name=n,parts=P))
def ball(x,y,z,a,b,c,col):P.append(['ball',[x,y,z],[a,b,c],col])
def box(x,y,z,a,b,c,col):P.append(['box',[x,y,z],[a,b,c],col])
def rod(u,v,r,col,end=None):P.append(['rod',u,v,r,col,r if end==None else end])
ink='140F22';cream='FFF0CC';gold='FFBA38';steel='384256';red='CC1831';wine='660F32'
for k,(name,skin,hair,jacket) in enumerate(zip(['marcus','ben','fang','torch','ash'],['905038','AF633A','D48D64','EDAF84','915844'],[ink,'1C132C',ink,'BC451E','231528'],['FF8626','1AC7BF','313655','824994','638555'])):
 model(name+'head')
 ball(0,0,0,.485,.5,.464,skin)
 ball(0,.16,-.12,.534,.518,.49,hair)
 if k<2:
  ball(0,-.319,.069,.389,.219,.396,hair)
  if k==0:
   ball(0,.34,-.04,.576,.443,.58,jacket)
   rod([0,.351,-.01],[0,.501,-.01],.601,gold,.573)
   for d in [-1,1]:
    for j in range(4):
     x=d*(.435+j*.05);z=.332-j*.129
     rod([.83*x,.387,z],[x,-.61-j*.06,z],.072,hair)
     rod([x,-.46-j*.06,z],[x,-.535-j*.06,z],.077,gold)
  else:
   for n in range(11):
    a=n*2.4;ball(.345*cos(a),.48+.049*sin(n*3),.315*sin(a),.208,.215,.212,hair)
   box(0,.0,.509,.177,.032,.03,ink)
   box(.437,0,.452,.075,.065,.1,'40F5FF')
 else:
  for j in range(9):
   x=.098*j-.39
   rod([x,.377,.22-x*x],[x+.16,.796+.143*cos(9*j),-.1],.173,hair,0)
   rod([x,.44,.324-x*x],[x+.09,.238+.076*cos(7*j),.477-x*x],.106,hair,0)
 for d in [-1,1]:
  x=d*.195
  ball(d*.475,-.047,0,.083,.132,.069,skin)
  ball(x,0,.42,.146,.115,.05,cream)
  ball(x-.01*d,.0,.454,.076,.099,.035,ink)
  ball(x-.032,.034,.485,.022,.027,.013,'FFFFFF')
  rod([.066*d,.131 if k<2 else .084,.471],[d*.342,.189,.368],.031,hair,.014)
  if k==1:
   for j in range(16):
    a=j*pi/8;b=a+pi/8
    rod([x+.177*cos(a),.159*sin(a),.513],[x+.177*cos(b),.159*sin(b),.513],.016,ink)
   rod([.362*d,0,.507],[.486*d,0,0],.02,ink)
 ball(0,-.129,.446,.052,.053,.065,skin)
 ball(0,-.263,.459,.117,.025,.016,'E6A67E' if k<2 else ink)
 model(name+'coat')
 rod([0,0,0],[0,.8,0],.325,jacket,.46 if k<2 else .502)
 rod([0,.79,0],[0,.96,0],.46,jacket,.24)
 rod([0,.87,0],[0,1.21,0],.166,skin)
 rod([0,.84,0],[0,.942,0],.31,cream if k<2 else steel,.287)
 box(0,.46,.39,.052,.79,.076,cream if k<2 else '252238')
 rod([0,-.044,0],[0,.1,0],.36,ink)
 if k>=2:
  for j in range(12):
   ball(.117*cos(.53*j),.248+j*.042,.437,.043,.041,.035,'FF3651')
  rod([.12,.7,.44],[.225,.8,.446],.083,'FF3651',0)
model('table')
rod([0,1.13,0],[0,1.22,0],.998,steel)
rod([0,1.22,0],[0,1.245,0],.96,'8197A7')
rod([0,.08,0],[0,1.18,0],.059,steel)
for i in range(4):rod([0,.33,0],[.566*cos(i*pi/2),.04,.566*sin(i*pi/2)],.041,steel)
model('chair')
box(0,.72,0,.86,.093,.82,steel);box(0,1.35,-.39,.86,.39,.067,steel)
for x in [-.38,.38]:
 for z,h in [(-.38,1.52),(.37,.72)]:rod([x,0,z],[x,h,z],.032,steel)
for r,y,n in [(.157,1.43,'staff'),(1.54,.44,'parasol')]:
 model(n)
 rod([0,-.64,0],[0,1.99,0],.045,steel)
 rod([0,1.87-y,0],[0,1.87,0],r,cream,0)
 for j in range(12):
  a=j*pi/6
  rod([r*cos(a),1.87-y,r*sin(a)],[0,1.88,0],.018,'A16E48')
model('wyrm')
ball(0,0,0,1.38,1.21,1.39,red)
box(0,-.14,1.39,1.91,.84,1.83,red)
for d in [-1,1]:
 rod([d*.78,.72,-.34],[d*1.69,2.19,-1.91],.431,cream,0)
 for j in range(3):rod([1.04*d,.34-.37*j,0],[2.04*d,.95-.72*j,-.68],.39,wine,0)
 ball(.89*d,.285,.93,.398,.336,.33,ink)
 ball(.94*d,.284,1.043,.366,.284,.299,gold)
 ball(.992*d,.273,1.214,.076,.225,.161,ink)
 rod([.54*d,.42,1.27],[1.69*d,.95,.42],.195,wine,0)
 ball(.58*d,.19,2.11,.17,.145,.174,ink)
 for j in range(5):rod([d*.79,-.49,2.14-.268*j],[d*.74,-.99+.042*j,2.14-.268*j],.132,cream,0)
model('jaw')
box(0,-.3,.76,1.75,.41,1.61,gold);box(0,-.067,.75,1.47,.12,1.43,wine)
for d in [-1,1]:
 for j in range(5):rod([d*.75,-.17,1.48-.28*j],[d*.76,.161,1.48-.28*j],.112,cream,0)
model('wing')
rod([0,0,0],[3.45,3.28,0],.25,red,.177)
rod([3.45,3.28,0],[3.91,4.35,0],.231,cream,0)
for j in range(4):
 rod([3.45,3.28,0],[7.61-j*1.46,2.77-j*1.48,-2.07-j*.32],.2,red,0)
for j in range(20):
 q=j/19
 rod([3.45,3.28,-.04],[7.53-5.9*q,2.76-5.43*q+.36*abs(sin(q*pi*4)),-2.11-q*1.22],.26,wine,.15)
model('dragonbody')
ball(0,1.81,0,1.49,1.61,2.32,red);ball(0,1.69,1.26,1.07,1.35,1.57,gold)
for j in range(12):
 ball(.073*j,1.42-.04*j,-1.64-.488*j,.89-.061*j,.82-.055*j,.93-.034*j,red)
 rod([.073*j,2-.086*j,-1.64-.488*j],[.073*j,2.72-.128*j,-2.13-.488*j],.27-.018*j,wine,0)
for d in [-1,1]:
 for z in [-1.41,1.39]:
  rod([d*.94,1.84,z],[d*1.76,.59,z-.25],.411,red)
  ball(d*1.77,.354,z+.14,.589,.361,.785,red)
  for n in range(3):
   x=d*1.76+n*.33-.33
   rod([x,.29,z+.62],[x,.047,z+1.24],.189,cream,0)
rod([0,1.9,1.3],[0,3.34,2.2],1.03,red)
model('firetip')
rod([0,0,0],[.19,1,0],.34,'FF5624',0)
rod([.07,0,.05],[.29,.63,.04],.262,'FFDA54',0)
model('barrier')
box(0,.52,0,4.12,1.04,.62,'DA3130')
for i in range(4):box(i-1.54,.61,-.32,.53,.48,.04,cream)
for x in [-1.6,1.6]:box(x,.086,0,.37,.17,1.18,ink)
model('shelter')
rod([0,0,-.07],[0,0,.07],1.16,steel);rod([0,0,-.09],[0,0,.09],1.02,'899AAC')
rod([0,0,0],[0,0,1.14],.065,steel)
open('art/parts.json','w').write(json.dumps(models))
print([m['name'] for m in models])
