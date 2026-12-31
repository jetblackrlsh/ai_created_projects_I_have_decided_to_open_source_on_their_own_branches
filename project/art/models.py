# Nightshift actor, common, face and props constructors, local Y-up, +Z front
import json,math
models=[]
def model(name):
 global a
 a=[];models.append(dict(name=name,parts=a))
def o(c,x,y,z,w,h,d):a.append(['ball',[x,y,z],[w,h,d],c])
def b(c,x,y,z,w,h,d):a.append(['box',[x,y,z],[w,h,d],c])
def r(c,p,q,w,u=None):a.append(['rod',p,q,w,c,w if u==None else u])
ink='15112a';gold='ffbc3b';white='fff7e8'
for i,(name,coat,skin,hair) in enumerate(zip(['jet','green','muse','lava','acid'],['e61b43','049475','7839ca','1b2a54','dddff4'],['a65b38','a65b38','ffceaa','a65b38','ffceaa'],[ink,ink,'402093','231426','42c69c'])):
 model(name)
 trim=white if i<3 else gold if i==3 else '117487'
 for j in [-1,1]:
  r(coat,(.197*j,1.76,0),(.25*j,.925,.085),.181,.16)
  r(coat,(.25*j,.925,.085),(.27*j,.252,0),.141)
  boot=white if i<2 else '172343'
  r(boot,(.26*j,.63,.04),(.27*j,.252,0),.158)
  o(boot,.27*j,.16,.074,.185,.13,.302);b(trim,.27*j,.064,.079,.35,.078,.547)
  r(coat,(.42*j,2.61,0),(.68*j,2.16,.06),.178,.151)
  o(coat,.68*j,2.16,.06,.155,.155,.155)
  r(coat,(.68*j,2.16,.06),(.76*j,1.91,.4),.149,.117)
  r(trim,(.736*j,1.985,.3),(.76*j,1.91,.4),.139)
  o(skin,.76*j,1.86,.44,.14,.154,.137)
  r(trim,(.396*j,2.664,.179),(.034*j,2.464,.334),.033)
 r(coat,(0,1.66,0),(0,2.64,0),.36,.455)
 o(coat,0,2.58,0,.504,.24,.383);o(skin,0,2.846,0,.192,.289,.186)
 o(ink,0,1.757,0,.402,.11,.39);b(gold,0,1.75,.39,.158,.098,.034)
 b(ink,0,2.155,.405,.04,.65,.04)
 if i==3:
  r(gold,(-.12,2.39,.46),(.14,2.39,.46),.03);r(gold,(.14,2.39,.46),(0,2.11,.46),.03)
 o(hair,0,3.55,-.16,.625,.609,.612)
 o(skin,0,3.402,.026,.562,.587,.55)
 if i<2:
  o(coat,0,3.512,-.205,.721,.755,.67);o(coat,0,3.945,.04,.615,.242,.497)
  o(hair,0,3.046,.083,.44,.265,.439);r(hair,(0,2.982,.36),(0,2.696,.264),.178,0)
  for j in (-1,1):
   for f in range(4):
    x=(.484+f*.061)*j
    top=((.272+.072*f)*j,3.94-.03*f,.421-.086*f)
    mid=(x,3.54,.393-.108*f)
    end=(x+.05*j+.053*math.sin(f*1.9),2.685-.122*f,.375-.111*f)
    r(hair,top,mid,.07);r(hair,mid,end,.064)
    def band(t):return [a+(b-a)*t for a,b in zip(mid,end)]
    if f%2==0:r(gold,band(.78),band(.9),.075)
   r(coat,(.01*j,4.12,.326),(.636*j,3.663,.372),.135,0)
 elif i==2:
  o(hair,0,3.002,-.36,.783,1.141,.431);o(hair,0,3.936,.04,.61,.307,.489);o('7034be',0,4.172,-.29,.431,.371,.452)
  o(gold,0,4.122,-.205,.43,.06,.425)
 else:
  for f in range(6):
   x=-.42+.159*f
   r(hair,(x,3.934,.359-x*x),(x+(-.142 if i==4 else .111),3.646+.106*math.sin(f*7.9),.567-x*x),.128,0)
   r(hair,(x,3.859,.092),(x+.215,4.212+.113*math.sin(f*4),-.094),.189,0)
 o(ink,0,3.148,.527,.099,.022,.03)
 for j in [-1,1]:
  o(skin,.532*j,3.331,-.017,.103,.143,.08)
  o(white,.219*j,3.384,.531,.151,.119,.055)
  o(ink,.207*j,3.384,.571,.098,.118,.025)
  o(['b65316','008e75','9044ec','ff6711','008e75'][i],.207*j,3.378,.584,.081,.095,.023)
  o(ink,.207*j,3.4,.6,.058,.079,.021);o(white,.207*j-.036,3.445,.618,.023,.026,.01)
  r(ink,(.08*j,3.55,.54),(.361*j,3.623,.447),.035,.015)
model('orange')
o('ff7516',0,1.31,0,.779,.75,.756);o('fef6e8',0,1.706,0,.692,.147,.679);o('dc2554',0,1.718,0,.709,.074,.688);o('34893a',.186,2.091,0,.244,.088,.127)
for j in [-1,1]:
 r(ink,(.267*j,.686,0),(.35*j,.169,0),.052);o(white,.35*j,.195,0,.188,.127,.261)
 r(ink,(.661*j,1.193,0),(1.049*j,1.31,.335),.055);o(white,1.049*j,1.31,.335,.17,.179,.146)
 o(white,.235*j,1.396,.661,.192,.239,.106);o(ink,.235*j,1.397,.741,.116,.183,.053);o(white,.235*j-.032,1.463,.789,.028,.034,.014)
o('351338',0,1.079,.716,.166,.048,.041)
model('porta')
for k in range(36):
 def point(n):return (math.cos(n*math.pi/18),math.sin(n*math.pi/18),0)
 r(['33eadd','ffbf45','f8ffdf'][k//3%3],point(k),point(k+1),.073)
model('prism')
for j in [-1,1]:r('58ffdb' if j==1 else '18b3be',(0,0,0),(0,j*.49,0),.33,0)
r(gold,(0,-.043,0),(0,.043,0),.36)
model('crag')
for x,h in [(0,6),(-1,3),(1,4)]:
 r('302043',(x,-2,0),(x+.45,h,0),1.8,.53)
 r('fa5437',(x+.45,h,0),(x+.46,h+.12,0),.54,.51)
# Split around film hip and shoulder pivots for the run animation.
import copy
for i in (0,3,4):
 src=models[i]
 for suffix,lo,hi,y in [('torso',22,None,0),('legl',0,5,1.76),('legr',11,16,1.76),('arml',5,11,2.61),('armr',16,22,2.61)]:
  parts=copy.deepcopy(src['parts'][lo:hi])
  for shape in parts:
   shape[1]=list(shape[1]);shape[1][1]-=y
   if shape[0]=='rod':shape[2]=list(shape[2]);shape[2][1]-=y
  models.append(dict(name=src['name']+suffix,parts=parts))
json.dump(models,open('art/parts.json','w'),indent=1)
