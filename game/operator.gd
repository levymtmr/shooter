extends RefCounted
# Cross sections in local metres: height, longitudinal radius, lateral radius, forward offset.
const CLOTH=Color("293440")
const RUBBER=Color("161c26")
const PLATE=Color("62727d")
const RIM=Color("a3adb1")
const COPPER=Color("bf7135")
const VISOR=Color("122736")
var ref
var k:
 get:return ref.get_ref()
func _init(kit):
 ref=weakref(kit)

func contour(rows,col,origin=Vector3.ZERO,rot=Basis.IDENTITY,segments=20):
 var c=col.srgb_to_linear()
 c.a=1. if col in [k.ICE,k.PINK,k.GOLD,Color.WHITE] else 0.
 var data=[]
 for row in rows:
  var band=PackedVector3Array()
  for i in segments:
   var a=TAU*i/segments
   band.append(origin+rot*Vector3(row[3]+cos(a)*row[1],row[0],sin(a)*row[2]))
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
    k.batch.set_color(c)
    k.batch.set_normal(normal)
    k.batch.set_tangent(Plane(along,1.))
    k.batch.set_uv(Vector2(float(i+(v&1))/segments,rows[layer][0]*1.25))
    k.batch.add_vertex(point)

func pad(p,size,col,rot=Basis.IDENTITY,segments=12):
 var rows=[]
 for f in [[-.5,.04],[-.43,.68],[-.21,.96],[.13,1.],[.34,.88],[.46,.58],[.5,.04]]:
  rows.append([size.y*f[0],size.x*.5*f[1],size.z*.5*f[1],0.])
 contour(rows,col,p,rot,segments)

func sleeve(a,b,r1,r2,col):
 var axis=(b-a).normalized()
 var length=a.distance_to(b)
 var rot=Basis(Quaternion(Vector3.UP,axis))
 contour([[0.,.001,.001,0.],[.015,r1*.9,r1*.9,0.],[length*.24,r1,r1,0.],[length*.8,r2,r2,0.],[length,r2*.89,r2*.89,0.],[length+.002,.001,.001,0.]],col,a,rot,12)

func helmet(shell,led,extra):
 var f=1.05 if extra else 1.
 var center=Vector3(.087,1.762 if extra else 1.75,0)
 var rows=[]
 for r in [[-.188,.09,.105,.049],[-.167,.182,.152,.038],[-.091,.211,.194,.026],[.012,.227,.206,0.],[.094,.211,.195,-.011],[.154,.171,.154,-.017],[.194,.103,.096,-.02],[.208,.002,.002,-.018]]:
  rows.append([r[0]*f,r[1]*f,r[2]*f,r[3]])
 contour(rows,shell,center,Basis.IDENTITY,28)
 var nose=.265 if extra else .242
 pad(Vector3(nose,1.742,0),Vector3(.192,.189,.414)*f,VISOR,Basis(Vector3.BACK,-.13),24)
 pad(Vector3(nose+.046,1.77,0),Vector3(.125,.036,.366)*f,led,Basis.IDENTITY,22)
 pad(Vector3(nose+.009,1.661,0),Vector3(.181,.142,.226)*f,RUBBER)
 for s in [-1,1]:
  var z=s*(.215 if extra else .201)
  sleeve(Vector3(.04,1.718,z*.84),Vector3(.04,1.718,z*1.19),.107,.093,RUBBER)
  sleeve(Vector3(.04,1.718,z*1.18),Vector3(.04,1.718,z*1.31),.082,.069,shell)
  pad(Vector3(.049,1.72,z*1.33),Vector3(.079,.079,.022),led)
  sleeve(Vector3(nose+.024,1.645,s*.117),Vector3(nose+.082,1.625,s*.12),.043,.034,RIM)
  sleeve(Vector3(.005,1.909,s*.098),Vector3(.176,1.894,s*.11),.023,.016,COPPER)
  if extra:sleeve(Vector3(-.092,1.801,z*.69),Vector3(-.164,1.968,z*.73),.027,.012,shell)
 for j in 3:k.part(nose+.094,1.627+.023*j,0,.018,.011,.111,PLATE)
 pad(Vector3(.044,center.y+.205*f,0),Vector3(.234,.04,.081),RUBBER)
 k.part(.067,center.y+.225*f,0,.115,.01,.022,led)

func arm(s):
 var shoulder=Vector3(0,1.386,.345*s)
 var elbow=Vector3(.203 if s<0 else .046,1.092,s*.438)
 var hand=hand_pos(s)
 sleeve(shoulder,elbow,.138,.115,CLOTH)
 pad(elbow,Vector3(.25,.21,.261),RUBBER)
 sleeve(elbow,hand,.116,.079,PLATE)
 for j in 3:
  var t=.15+j*.095
  sleeve(elbow.lerp(hand,t),elbow.lerp(hand,t+.048),.123,.121,COPPER if j==1 else RUBBER)
 pad(hand,Vector3(.202,.187,.16),CLOTH)
 var tilt=Basis(Vector3.RIGHT,s*.35)
 pad(shoulder,Vector3(.39,.295,.32),RUBBER,tilt)
 pad(shoulder+Vector3(-.017,.049,.017*s),Vector3(.391,.262,.323),PLATE,tilt,18)
 pad(shoulder+Vector3(-.02,.102,.04*s),Vector3(.319,.179,.294),Color("8a9190"),tilt)
 for j in 3:
  k.part(-.081+j*.063,1.565,.41*s,.031,.028,.084,COPPER if j==1 else RUBBER)
 pad(Vector3(.01,1.43,.524*s),Vector3(.129,.076,.036),k.GOLD)

func hand_pos(s):
 return Vector3(.797,1.227,.159) if s<0 else Vector3(.455,1.205,.277)

func body():
 contour([[.73,.04,.1,0],[.8,.213,.242,-.04],[.92,.229,.266,-.046],[1.113,.18,.223,-.048],[1.31,.24,.325,-.032],[1.43,.211,.314,-.01],[1.51,.155,.157,.019],[1.605,.137,.136,.054]],CLOTH)
 for i in 4:
  pad(Vector3(.122,1.039+.081*i,0),Vector3(.204,.148,.466+i*.034),PLATE if i>0 else RUBBER)
 pad(Vector3(.096,1.352,0),Vector3(.358,.284,.593),PLATE)
 pad(Vector3(.015,1.497,0),Vector3(.43,.153,.472),RUBBER)
 pad(Vector3(-.254,1.242,0),Vector3(.302,.619,.51),RUBBER)
 pad(Vector3(-.302,1.269,0),Vector3(.232,.563,.454),PLATE)
 for j in 5:k.part(-.42,1.22+j*.044,0,.026,.019,.18,k.ICE if j==3 else RUBBER)
 for s in [-1,1]:
  arm(s)
  sleeve(Vector3(-.321,1.045,.202*s),Vector3(-.321,1.514,.202*s),.079,.071,COPPER)
  for y in [1.1,1.36,1.46]:
   sleeve(Vector3(-.321,y,.202*s),Vector3(-.321,y+.034,.202*s),.085,.085,RUBBER)
  sleeve(Vector3(.192,1.148,.199*s),Vector3(.108,1.478,.233*s),.047,.061,RUBBER)
  for j in 3:
   pad(Vector3(-.201+.151*j,.943,.247*s),Vector3(.172,.197,.14),Color("594c42"))
   k.part(-.201+.151*j,.961,.318*s,.069,.033,.02,RIM)
 sleeve(Vector3(-.345,1.35,-.22),Vector3(-.414,1.864,-.255),.016,.009,RUBBER)
 helmet(PLATE,k.ICE,false)

func leg():
 contour([[.112,.084,.082,-.026],[.24,.11,.102,-.03],[.36,.133,.113,-.005],[.5,.126,.119,.061],[.622,.158,.131,.025],[.734,.159,.15,-.02],[.843,.15,.136,-.03],[.915,.072,.073,-.033]],CLOTH,Vector3.ZERO,Basis.IDENTITY,16)
 pad(Vector3(.15,.497,0),Vector3(.172,.255,.224),PLATE)
 for j in 4:
  var y=.23+j*.061
  pad(Vector3(-.016+j*.016,y,0),Vector3(.263,.065,.239),RUBBER)
 boot(RUBBER,PLATE,false)

func boot(shell,led,extra):
 var scale=1.09 if extra else 1.
 pad(Vector3(.061,.091,0),Vector3(.485,.117,.26)*scale,RUBBER)
 pad(Vector3(.068,.165,0),Vector3(.443,.167,.256)*scale,shell)
 pad(Vector3(-.04,.221,0),Vector3(.255,.26,.247)*scale,shell)
 pad(Vector3(.212,.18,0),Vector3(.202,.127,.253)*scale,PLATE)
 if extra:pad(Vector3(.331,.18,0),Vector3(.025,.029,.163),led)
 for j in 3:k.part(.075+j*.038,.256-j*.008,0,.016,.023,.152,PLATE)

func attachment(slot,side,shell,led):
 match slot:
  0:helmet(shell,led,true)
  1:
   for s in [-1,1]:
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

func rifle():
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
 k.part(1.865,1.19,.35,.139,.029,.139,k.ICE,1,1)
 k.part(1.948,1.19,.35,.115,.024,.115,PLATE,1,1)
 k.part(1.961,1.19,.35,.074,.005,.074,RUBBER,1,1)
 k.part(.983,1.305,.35,.974,.044,.134,RUBBER)
 for i in 13:k.part(.56+i*.072,1.34,.35,.046,.031,.148,PLATE)
 sleeve(Vector3(.527,1.405,.35),Vector3(.83,1.405,.35),.087,.063,RUBBER)
 k.part(.82,1.405,.35,.106,.033,.106,k.ICE,1,1)
 for s in [-1,1]:
  k.part(.731,1.213,.35+s*.105,.336,.068,.023,RUBBER)
  k.part(.65,1.214,.35+s*.118,.118,.024,.014,k.ICE)
  for i in 4:k.part(.779+i*.032,1.214,.35+s*.119,.016,.039,.016,COPPER)
  for x in [.51,.946]:k.part(x,1.24,.35+s*.102,.042,.019,.042,RIM,1,2)
