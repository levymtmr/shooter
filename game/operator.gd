extends RefCounted
# Cross sections in local metres: height, longitudinal radius, lateral radius, forward offset.
const CLOTH=Color("293440")
const RUBBER=Color("161c26")
const PLATE=Color("62727d")
const RIM=Color("a3adb1")
const COPPER=Color("bf7135")
const VISOR=Color("122736")
var head=false
var ref
var k:
 get:return ref.get_ref()
func _init(kit):
 ref=weakref(kit)

func contour(rows,col,origin=Vector3.ZERO,rot=Basis.IDENTITY,segments=20,profile=1.):
 var surface=k.batch
 var tag=Vector2(k.joint,0)
 var c=col.srgb_to_linear()
 c.a=1. if col in [k.ICE,k.PINK,k.GOLD,Color.WHITE,Color("95ff45")] else 0.
 var data=[]
 for row in rows:
  var band=PackedVector3Array()
  for i in segments:
   var a=TAU*i/segments
   var x=cos(a)
   var z=sin(a)
   if profile!=1.:
    x=signf(x)*pow(absf(x),profile)
    z=signf(z)*pow(absf(z),profile)
   var v=origin+rot*Vector3(row[3]+x*row[1],row[0],z*row[2])
   if head:v=Vector3(.088,1.568,0)+(v-Vector3(.088,1.568,0))*Vector3(.741,.762,.696)
   band.append(v)
  data.append(band)
 for j in rows.size()-1:
  for i in segments:
   for v in [0,1,2,2,1,3]:
    var layer=j+(v>>1)
    var t=(i+(v&1))%segments
    var point=data[layer][t]
    var along=(data[layer][(t+1)%segments]-data[layer][t-1]).normalized()
    var up=data[mini(layer+1,data.size()-1)][t]-data[maxi(layer-1,0)][t]
    var normal=up.cross(along).normalized()
    surface.set_uv2(tag)
    surface.set_color(c)
    surface.set_normal(normal)
    surface.set_tangent(Plane(along,1.))
    surface.set_uv(Vector2(float(i+(v&1))/segments,rows[layer][0]*1.25))
    surface.add_vertex(point)

func pad(p,size,col,rot=Basis.IDENTITY,segments=12):
 var rows=[]
 # Chamfered plate with a recessed lip and a broad flat face.
 for f in [[-.5,.015],[-.495,.79],[-.43,.96],[-.33,1.],[.27,.97],[.453,.84],[.49,.69],[.5,.018]]:
  rows.append([size.y*f[0],size.x*.5*f[1],size.z*.5*f[1],0.])
 contour(rows,col,p,rot,segments,.56)

func sleeve(a,b,r1,r2,col):
 var axis=(b-a).normalized()
 var length=a.distance_to(b)
 var rot=Basis(Quaternion(Vector3.UP,axis))
 contour([[0.,.001,.001,0.],[.015,r1*.9,r1*.9,0.],[length*.24,r1,r1,0.],[length*.8,r2,r2,0.],[length,r2*.89,r2*.89,0.],[length+.002,.001,.001,0.]],col,a,rot,12)

func helmet(shell,led,extra):
 head=true
 var f=1.065 if extra else 1.
 var center=Vector3(.087,1.762 if extra else 1.75,0)
 var rows=[]
 for r in [[-.188,.09,.105,.049],[-.167,.182,.152,.038],[-.091,.211,.194,.026],[.012,.227,.206,0.],[.094,.211,.195,-.011],[.154,.171,.154,-.017],[.194,.103,.096,-.02],[.208,.002,.002,-.018]]:
  rows.append([r[0]*f,r[1]*f,r[2]*f,r[3]])
 contour(rows,shell,center,Basis.IDENTITY,28)
 var nose=.265 if extra else .242
 pad(Vector3(nose,1.742,0),Vector3(.192,.135,.414)*f,VISOR,Basis(Vector3.BACK,-.13),24)
 pad(Vector3(nose+.046,1.77,0),Vector3(.125,.011,.32)*f,led,Basis.IDENTITY,22)
 pad(Vector3(nose+.009,1.661,0),Vector3(.181,.142,.226)*f,RUBBER)
 for s in [-1,1]:
  var z=s*(.215 if extra else .201)
  sleeve(Vector3(.04,1.718,z*.84),Vector3(.04,1.718,z*1.19),.107,.093,RUBBER)
  sleeve(Vector3(.04,1.718,z*1.18),Vector3(.04,1.718,z*1.31),.082,.069,shell)
  pad(Vector3(.049,1.72,z*1.33),Vector3(.052,.052,.022),led)
  sleeve(Vector3(nose+.024,1.645,s*.117),Vector3(nose+.082,1.625,s*.12),.043,.034,RIM)
  sleeve(Vector3(.005,1.909,s*.098),Vector3(.176,1.894,s*.11),.023,.016,COPPER)
  if extra:sleeve(Vector3(-.092,1.801,z*.69),Vector3(-.164,1.968,z*.73),.027,.012,shell)
 for s in [-1,1]:
  sleeve(Vector3(-.088,1.86,.147*s),Vector3(.183,1.837,.181*s),.027,.021,RUBBER)
  for j in 3:
   sleeve(Vector3(.116+j*.043,1.875,.095*s),Vector3(.135+j*.043,1.829,.147*s),.014,.012,RIM)
  pad(Vector3(.122,1.692,.181*s),Vector3(.147,.088,.053),PLATE)
  for j in 4:pad(Vector3(nose+.089,1.624+j*.021,.038*s),Vector3(.032,.013,.072),PLATE)
 pad(Vector3(.044,center.y+.205*f,0),Vector3(.234,.04,.081),RUBBER)
 head=false

func arm(s,shell,led):
 var shoulder=Vector3(0,1.386,.345*s)
 var elbow=Vector3(.203 if s<0 else .046,1.092,s*.438)
 var hand=hand_pos(s)
 k.joint=1 if s<0 else 2
 contour([[0.,.115,.102,0.],[.071,.137,.127,0.],[.137,.129,.117,.008],[.168,.141,.128,.006],[.183,.12,.114,0.],[.236,.124,.112,.009],[.286,.099,.095,0.],[.317,.113,.107,0.]],CLOTH,shoulder,Basis(Quaternion(Vector3.UP,(elbow-shoulder).normalized())),14)
 pad(elbow,Vector3(.25,.21,.261),RUBBER)
 sleeve(elbow,hand,.116,.079,PLATE)
 for j in 3:
  var t=.15+j*.095
  sleeve(elbow.lerp(hand,t),elbow.lerp(hand,t+.048),.123,.121,COPPER if j==1 else RUBBER)
 pad(hand,Vector3(.202,.187,.16),CLOTH)
 k.joint=0
 var tilt=Basis(Vector3.RIGHT,s*.35)
 pad(shoulder,Vector3(.34,.258,.29),RUBBER,tilt)
 pad(shoulder+Vector3(-.017,.049,.017*s),Vector3(.343,.225,.283),PLATE,tilt,18)
 pad(shoulder+Vector3(-.02,.102,.04*s),Vector3(.305,.132,.265),shell,tilt)
 for j in 3:
  k.part(-.081+j*.063,1.565,.41*s,.031,.028,.084,COPPER if j==1 else RUBBER)
 pad(Vector3(.01,1.43,.524*s),Vector3(.102,.039,.034),led)

func hand_pos(s):
 return Vector3(.797,1.227,.159) if s<0 else Vector3(.455,1.205,.277)

func body(kind,shell,led):
 contour([[.73,.04,.1,0],[.8,.213,.242,-.04],[.92,.229,.266,-.046],[1.113,.18,.223,-.048],[1.31,.24,.325,-.032],[1.43,.211,.314,-.01],[1.51,.155,.157,.019],[1.605,.137,.136,.054]],CLOTH)
 for i in 4:
  pad(Vector3(.122,1.039+.081*i,0),Vector3(.204,.148,.466+i*.034),PLATE if i>0 else RUBBER)
 pad(Vector3(.096,1.352,0),Vector3(.358,.284,.593),PLATE)
 pad(Vector3(.015,1.497,0),Vector3(.43,.153,.472),RUBBER)
 pad(Vector3(-.254,1.242,0),Vector3(.302,.619,.51),RUBBER)
 pad(Vector3(-.302,1.269,0),Vector3(.232,.563,.454),PLATE)
 for j in 5:k.part(-.42,1.22+j*.044,0,.026,.019,.18,k.ICE if j==3 else RUBBER)
 for s in [-1,1]:
  arm(s,shell,led)
  sleeve(Vector3(-.321,1.045,.202*s),Vector3(-.321,1.514,.202*s),.079,.071,COPPER)
  for y in [1.1,1.36,1.46]:
   sleeve(Vector3(-.321,y,.202*s),Vector3(-.321,y+.034,.202*s),.085,.085,RUBBER)
  sleeve(Vector3(.192,1.148,.199*s),Vector3(.108,1.478,.233*s),.047,.061,RUBBER)
  for j in 3:
   pad(Vector3(-.201+.151*j,.943,.247*s),Vector3(.172,.197,.14),Color("594c42"))
   k.part(-.201+.151*j,.961,.318*s,.069,.033,.02,RIM)
 sleeve(Vector3(-.345,1.35,-.22),Vector3(-.414,1.864,-.255),.016,.009,RUBBER)
 harness(shell,led,kind)
 helmet(shell,led,false)

func leg():
 contour([[.112,.084,.082,-.026],[.24,.11,.102,-.03],[.36,.133,.113,-.005],[.5,.126,.119,.061],[.622,.158,.131,.025],[.734,.159,.15,-.02],[.843,.15,.136,-.03],[.915,.072,.073,-.033]],CLOTH,Vector3.ZERO,Basis.IDENTITY,16)
 # Tailored trouser folds and a side seam, tapering under the cargo pocket.
 for j in 3:
  contour([[-.029,.133,.12,0.],[-.006,.169,.144,.004],[.006,.166,.142,.008],[.017,.142,.126,0.]],CLOTH,Vector3(.006,.585+j*.061,0),Basis(Vector3.BACK,.24 if j%2 else -.18),14)
 for s in [-1,1]:
  sleeve(Vector3(-.084,.548,.106*s),Vector3(-.094,.83,.124*s),.012,.016,RUBBER)
  for j in 3:k.part(.175,.442+j*.044,.108*s,.065,.01,.018,RIM)
 for side in [-1,1]:
  k.part(-.037,.716,side*.147,.158,.173,.039,Color("445053"))
  k.part(-.037,.765,side*.17,.159,.044,.023,CLOTH)
  k.part(-.037,.755,side*.184,.031,.028,.014,COPPER)
 pad(Vector3(.15,.497,0),Vector3(.172,.255,.224),PLATE)
 for j in 4:
  var y=.23+j*.061
  pad(Vector3(-.016+j*.016,y,0),Vector3(.263,.065,.239),RUBBER)
 boot(RUBBER,PLATE,false)

func boot(shell,led,extra):
 var scale=1.09 if extra else 1.
 pad(Vector3(.061,.091,0),Vector3(.416,.09,.244)*scale,RUBBER)
 pad(Vector3(.068,.165,0),Vector3(.396,.152,.25)*scale,shell)
 pad(Vector3(-.04,.221,0),Vector3(.255,.26,.247)*scale,shell)
 contour([[-.047,.07,.106,0.],[-.035,.086,.118,0.],[.004,.083,.115,-.004],[.033,.064,.093,-.019],[.042,.002,.002,-.029]],PLATE,Vector3(.188,.161,0)*scale,Basis.IDENTITY,16,.77)
 for j in 6:
  k.part(-.11+j*.067,.042,0,.049,.024,.218,RUBBER)
 if extra:pad(Vector3(.29,.161,0),Vector3(.025,.029,.163),led)
 for j in 3:
  for s in [-1,1]:
   sleeve(Vector3(.04+j*.035,.259-j*.011,.071*s),Vector3(.086+j*.035,.24-j*.011,-.071*s),.009,.008,RIM)

func attachment(slot,side,shell,led):
 match slot:
  0:helmet(shell,led,true)
  1:
   for s in [-1,1]:
    k.joint=1 if s<0 else 2
    var hand=hand_pos(s)
    pad(hand,Vector3(.226,.21,.185),shell)
    for j in 3:
     pad(hand+Vector3((j-1)*.047,.063,.071*s),Vector3(.038,.045,.041),led)
  2:boot(shell,led,true)
  3:
   pad(Vector3(-.008,.709,0),Vector3(.34,.328,.315),shell)
   pad(Vector3(.155,.5,0),Vector3(.202,.282,.252),shell)
   pad(Vector3(.248,.51,0),Vector3(.035,.04,.144),led)
   pad(Vector3(0,.719,.143*side),Vector3(.188,.163,.065),RUBBER)
  4,6:
   var hand=hand_pos(-1 if slot==4 else 1)
   pad(hand+Vector3(.057,.082,0),Vector3(.045,.063,.154),led)
  5:
   for s in [-1,1]:
    sleeve(Vector3(.144,1.525,.21*s),Vector3(.29,1.35,0),.015,.012,COPPER)
   pad(Vector3(.286,1.35,0),Vector3(.08,.144,.103),shell)
   pad(Vector3(.324,1.35,0),Vector3(.031,.087,.056),led)

func rifle(led):
 # Stock, receiver, heat shield and the recessed muzzle share a single mesh.
 pad(Vector3(.423,1.218,.35),Vector3(.58,.215,.188),RUBBER)
 k.part(.73,1.196,.35,.51,.216,.202,PLATE)
 k.part(.78,1.097,.35,.44,.089,.183,RUBBER)
 k.part(.837,.982,.35,.148,.299,.142,CLOTH,0,0,Basis(Vector3.BACK,.21))
 sleeve(Vector3(.95,1.19,.35),Vector3(1.94,1.19,.35),.077,.045,RIM)
 for i in 8:
  var x=1.+i*.062
  sleeve(Vector3(x,1.19,.35),Vector3(x+.057,1.19,.35),.119,.105,COPPER if i==0 else CLOTH)
 for x in [1.51,1.72,1.82,1.89]:
  k.part(x,1.19,.35,.15,.052,.15,RUBBER,1,1)
 k.part(1.865,1.19,.35,.139,.029,.139,led,1,1)
 k.part(1.948,1.19,.35,.115,.024,.115,PLATE,1,1)
 k.part(1.961,1.19,.35,.074,.005,.074,RUBBER,1,1)
 k.part(.983,1.305,.35,.974,.044,.134,RUBBER)
 for i in 13:k.part(.56+i*.072,1.34,.35,.046,.031,.148,PLATE)
 sleeve(Vector3(.527,1.405,.35),Vector3(.83,1.405,.35),.087,.063,RUBBER)
 k.part(.82,1.405,.35,.106,.033,.106,led,1,1)
 for s in [-1,1]:
  k.part(.731,1.213,.35+s*.105,.336,.068,.023,RUBBER)
  k.part(.65,1.214,.35+s*.118,.118,.024,.014,led)
  for i in 4:k.part(.779+i*.032,1.214,.35+s*.119,.016,.039,.016,COPPER)
  for x in [.51,.946]:k.part(x,1.24,.35+s*.102,.042,.019,.042,RIM,1,2)

func civilian(style,pigment):
 var coat=pigment.darkened(.37)
 if style==0:
  contour([[.42,.243,.335,-.059],[.46,.252,.343,-.056],[.69,.192,.288,-.031],[.8,.194,.248,-.03]],coat)
  pad(Vector3(-.112,1.475,0),Vector3(.326,.478,.448),coat)
 elif style==1:
  for j in 4:
   pad(Vector3(-.173-j*.033,1.643-j*.073,0),Vector3(.151,.179,.132),COPPER if j==2 else RUBBER)
 else:
  pad(Vector3(.042,1.665,0),Vector3(.431,.226,.426),coat)
  pad(Vector3(.11,1.621,0),Vector3(.503,.056,.44),RUBBER)
 for side in [-1,1]:
  pad(Vector3(.222,1.511,.083*side),Vector3(.056,.017,.111),[k.PINK,k.ICE,k.GOLD][style])
  sleeve(Vector3(-.276,1.227,side*.169),Vector3(-.276,.848,side*.169),.074,.065,PLATE)
  sleeve(Vector3(-.276,1.19,side*.169),Vector3(-.276,1.147,side*.169),.078,.078,k.GOLD)
  k.joint=3
  pad(Vector3(.071,.862,side*.386),Vector3(.153,.168,.083),PLATE)
  k.joint=0
 contour([[.56,.2,.275,-.048],[.61,.212,.295,-.024],[.83,.174,.234,-.021],[.94,.172,.219,-.036],[1.16,.204,.267,0],[1.29,.175,.258,.012],[1.38,.143,.121,.043]],coat,Vector3.ZERO,Basis.IDENTITY,12)
 for j in 3:
  contour([[-.028,.176,.225,0.],[.0,.209,.256,.0],[.037,.176,.226,0.]],coat.darkened(.26),Vector3(-.025,.88+j*.061,0),Basis(Vector3.RIGHT,(j-1)*.21),12)
 for s in [-1,1]:
  sleeve(Vector3(.176,1.276,.093*s),Vector3(.195,1.052,.067*s),.024,.016,CLOTH)
  k.part(.164,.766,s*.125,.044,.163,.156,CLOTH)
  k.part(.19,.812,s*.125,.023,.041,.154,PLATE)
  k.part(.207,.799,s*.125,.013,.017,.038,COPPER)
  for j in 3:k.part(-.039,1.116+j*.052,.395*s,.103,.017,.019,RIM if j==1 else RUBBER)
 var skin=[Color("995f47"),Color("b97959"),Color("77463a")][style]
 contour([[1.337,.062,.077,.089],[1.357,.102,.092,.097],[1.414,.148,.128,.058],[1.473,.164,.148,.054],[1.51,.146,.148,.048],[1.56,.159,.148,.053],[1.631,.147,.137,.035],[1.69,.076,.085,.037]],skin)
 for s in [-1,1]:
  pad(Vector3(.04,1.471,.151*s),Vector3(.067,.099,.034),skin)
  sleeve(Vector3(.178,1.411,.072*s),Vector3(.047,1.479,.158*s),.013,.019,RUBBER)
 contour([[1.428,.023,.045,.212],[1.451,.043,.041,.214],[1.514,.013,.021,.206]],skin)
 pad(Vector3(.197,1.389,0),Vector3(.046,.011,.094),skin.darkened(.56))
 contour([[1.532,.192,.169,0.],[1.605,.189,.174,-.01],[1.672,.161,.155,-.026],[1.719,.079,.088,-.021],[1.728,.005,.005,0.]],CLOTH if style else coat)
 pad(Vector3(.17,1.515,0),Vector3(.13,.059,.322),VISOR)
 if style==0:pad(Vector3(.166,1.417,0),Vector3(.157,.124,.247),RUBBER)
 pad(Vector3(-.033,1.33,0),Vector3(.47,.187,.465),CLOTH)
 for s in [-1,1]:
  var e=Vector3(-.055,1.01,s*.344)
  k.joint=3
  sleeve(Vector3(.01,1.285,.25*s),e,.114,.088,coat)
  sleeve(e,Vector3(.126,.77,s*.303),.098,.067,CLOTH)
  pad(Vector3(.141,.744,s*.303),Vector3(.137,.166,.122),RUBBER)
  sleeve(Vector3(.029,.904,s*.328),Vector3(.045,.879,s*.324),.099,.092,coat)
  k.joint=0
  k.part(-.02,.888,s*.237,.181,.171,.063,RUBBER)
  k.part(-.02,.91,s*.277,.143,.035,.013,RIM)
  pad(Vector3(.056,1.51,.164*s),Vector3(.093,.144,.052),PLATE)
 sleeve(Vector3(.142,1.334,-.228),Vector3(.236,.903,.188),.029,.041,RUBBER)
 pad(Vector3(-.22,1.02,0),Vector3(.249,.479,.415),CLOTH)
 for j in 3:k.part(-.34,1.063+j*.048,0,.022,.019,.193,k.ICE if j==0 else PLATE)
 for j in 6:k.part(.175,1.02+j*.05,0,.035,.015,.028,RIM)

func harness(shell,led,kind):
 # Segmented cuirass with a raised edge and a webbing harness.
 for s in [-1,1]:
  var tilt=Basis(Vector3.RIGHT,s*.19)
  for j in 3:
   var y=1.138+j*.107
   var x=.231+j*.022
   contour([[-.076,.002,.002,0],[-.066,.034,.097,0],[-.012,.047,.134,0],[.055,.033,.123,-.015],[.068,.002,.003,-.019]],shell,Vector3(x,y,.124*s),tilt,10)
   k.part(x+.043,y,.113*s,.014,.018,.121,RUBBER)
  sleeve(Vector3(.275,1.29,.22*s),Vector3(.094,1.517,.236*s),.036,.046,CLOTH)
  k.part(.226,1.375,.233*s,.057,.082,.084,RIM)
  k.part(.255,1.375,.233*s,.019,.041,.057,RUBBER)
  for j in 4:
   k.part(-.204+.067*j,1.15,.259*s,.05,.154,.065,CLOTH)
   k.part(-.204+.067*j,1.192,.294*s,.04,.018,.018,COPPER)
   k.joint=1 if s<0 else 2
   pad(hand_pos(s)+Vector3(-.065+.043*j,.039,.069*s),Vector3(.041,.103,.051),RUBBER)
   k.joint=0
  for j in 3:
   var a=Vector3(-.169+j*.105,1.516,.398*s)
   sleeve(a,a+Vector3(.048,-.095,.12*s),.014,.013,RUBBER)
  for j in 3:
   var width=.18-.019*j
   var color=shell if j!=1 else shell.darkened(.28)
   var mount=Vector3(-.022,1.437-j*.062,(.404+j*.012)*s)
   contour([[-.061,width*.89,.113,0],[-.05,width,.139,0],[.014,width,.142,0],[.062,width*.76,.11,-.021]],color,mount,tilt,10)
   k.part(-.034,mount.y-.038,(.544+j*.012)*s,.177,.015,.019,CLOTH)
   for x in [-.118,.063]:k.part(x,mount.y-.016,(.537+j*.012)*s,.021,.019,.022,RIM)
  if kind in [2,5]:
   contour([[-.12,.23,.191,0],[-.083,.244,.198,0],[.054,.201,.183,0],[.125,.142,.142,0],[.142,.002,.002,0]],shell,Vector3(-.03,1.46,.431*s),tilt,10)
   for x in [-.151,-.069,.013,.095]:k.part(x,1.589,.431*s,.039,.047,.155,RUBBER)
   for j in 3:k.part(.008,1.42+j*.05,.602*s,.178,.023,.02,led if j==1 else RUBBER)
  if kind==4:sleeve(Vector3(-.235,1.45,.224*s),Vector3(-.33,2.02,.25*s),.018,.007,PLATE)
 for j in 4:
  k.part(-.413,1.086+j*.091,0,.046,.047,.35,CLOTH)
  for s in [-1,1]:k.part(-.436,1.086+j*.091,s*.136,.024,.026,.032,RIM)
