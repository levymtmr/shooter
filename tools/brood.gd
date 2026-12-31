extends SceneTree
# Offline chitin and outpost kit. UV2.x marks alternating tripod and jaw groups.
const BONE=Color("b99365")
const SHELL=Color("593c32")
const JOINT=Color("221e25")
const ACID=Color("95ff45")
const OD=Color("555441")
var k
var p
var writer
func _initialize():
 run.call_deferred()

func run():
 var studio=Node3D.new()
 root.add_child(studio)
 var env=load("res://env_controller.gd").new()
 env.setup(studio)
 k=load("res://kit.gd").new(env,false)
 p=k.pilot
 writer=load(ProjectSettings.globalize_path("res://../tools/glb_pack.gd"))
 nest()
 save("brood")
 bastion()
 save("bunker")
 gateway()
 save("airlock")
 cordon()
 save("cordon")
 nursery()
 save("nursery")
 studio.free()
 quit()

func save(key):
 writer.write(k.bake(key),"res://art/hive/"+key)

func thorn(a,b,r,col):
 var axis=b-a
 var h=axis.length()
 p.contour([[0.,r,r,0.],[h*.26,r*.89,r*.83,-r*.19],[h*.65,r*.51,r*.38,-r*.24],[h,.002,.002,0.]],col,a,Basis(Quaternion(Vector3.UP,axis.normalized())),8)

func nest():
 for j in 9:
  var v=Vector2.from_angle(TAU*j/9.)
  var q=Vector3(v.x*.593,0,v.y*.593)
  p.contour([[0.,.3,.26,0.],[.37,.215,.208,0.],[.64,.147,.142,.026],[.78,.014,.014,0.]],SHELL,q,Basis(Vector3.UP,-v.angle()),10)
  thorn(q,q*1.44+Vector3.UP*(1.16+.53*v.x),.167,BONE)
 for j in 3:
  var v=Vector2.from_angle(TAU*j/3.)
  var q=Vector3(v.x*.29,0,v.y*.29)
  p.contour([[0.,.21,.2,0.],[.69,.291,.29,0.],[1.12,.183,.177,0.],[1.21,.013,.018,0.]],ACID if j==1 else Color("b66e25"),q,Basis.IDENTITY,12)
  for i in 5:
   var a=Vector2.from_angle(TAU*i/5)
   thorn(q+Vector3(a.x*.334,.25,a.y*.334),q+Vector3(a.x*.114,1.273,a.y*.114),.113,SHELL)

func bastion():
 for j in 3:
  k.part(0,.21+j*.4,0,1.96-j*.17,.39,1.96-j*.17,OD if j!=1 else JOINT,k.BEVEL)
 for s in [-1,1]:
  for j in 5:
   k.part(-.66+.33*j,.433,s*.849,.265,.759,.233,OD,k.BEVEL,0,Basis(Vector3.RIGHT,-.21*s))
   k.part(-.66+.33*j,1.12,s*.836,.22,.049,.115,k.GOLD if j==1 else BONE)
  p.sleeve(Vector3(-.532,1.,s*.54),Vector3(-.532,2.46,s*.54),.064,.022,JOINT)
  for j in 3:k.part(.4,1.39+.12*j,.24*s,1.019,.098,.232,OD,k.BEVEL)
 k.part(0,1.34,0,.716,.41,1.039,k.STEEL,k.BEVEL)
 k.part(.425,1.428,0,.342,.147,.208,k.ICE,k.BEVEL)

func gateway():
 for s in [-1,1]:
  k.part(s*2.153,1.44,0,.697,2.88,2.171,OD,k.BEVEL)
  for j in 7:
   k.part(s*2.153,.255+j*.398,1.12,.789,.315,.186,JOINT if j%2 else BONE,k.BEVEL)
   k.part(s*1.751,.255+j*.398,.914,.068,.26,.174,k.GOLD)
  for i in 3:
   var x=(1.319+i*.143)*s
   p.sleeve(Vector3(x,.071,-.92),Vector3(x,.071,1.52),.066,.058,k.STEEL)
 k.part(0,3.04,0,5.144,.575,2.334,OD,k.BEVEL)
 k.part(0,2.751,1.086,3.498,.053,.107,k.GOLD)
 for j in 5:k.part(0,.032,-.84+j*.463,2.63,.064,.409,k.STEEL,k.BEVEL)

func cordon():
 # Breached blast doors with bent ribs, antenna farm and interlaced resin roots.
 for s in [-1,1]:
  for j in 10:
   var x=s*(1.73+j*1.414)
   var h=2.04+.28*sin(j*4.5)
   k.part(x,h*.5,-12.46,1.36,h,.72,OD,k.BEVEL)
   k.part(x,h,-12.44,1.36,.094,.81,JOINT,k.BEVEL)
   for i in 4:
    k.part(x,h-.174-i*.161,-12.066,1.11,.076,.078,BONE if i==0 else k.BLACK,k.BEVEL,0,Basis(Vector3.RIGHT,.28))
   var a=Vector3(x,.06,-11.49)
   var b=Vector3(x+.31*s,h*.66,-11.68)
   var c=Vector3(x+.84*s,h+.356,-12.28)
   p.sleeve(a,b,.16,.112,SHELL)
   p.sleeve(b,c,.117,.056,SHELL)
   thorn(b,b+Vector3(.37*s,.419,.05),.147,BONE)
   thorn(c,c+Vector3(-.38*s,1.24+.71*sin(x),.27),.184,JOINT)
   if j%3==0:
    for i in 3:p.sleeve(Vector3(x+.23*i,h,-12.46),Vector3(x+.23*i,h+1.87-i*.23,-12.46),.065,.021,k.EDGE)
    k.part(x,h+1.87,-12.46,.096,.134,.112,k.GOLD)
  for j in 6:
   var x=(j+1)*2.31*s
   for i in 3:
    var h=3.5+1.71*cos(x+i)
    var q=Vector3(x,-1.66,-14.72-.53*i)
    thorn(q,q+Vector3(i*.421,h,1.28),1.091,SHELL if i==1 else JOINT)
 for i in 3:
  k.part(0,1.147+i*.38,-12.4,2.94,.328,.51,OD,k.BEVEL)
  k.part(0,1.117+i*.38,-12.121,2.7,.048,.042,k.GOLD)

func nursery():
 # Roots follow the four non-walkable pillars. All organic debris is ground flush.
 for x in [-4.,4.]:
  for z in [-3.,3.]:
   var center=Vector3(x,0,z)
   for i in 9:
    var angle=TAU*i/9.
    var v=Vector3(cos(angle),0,sin(angle))
    var edge=v/maxf(absf(v.x),absf(v.z))
    var foot=center+edge*1.12
    var tip=foot+Vector3.UP*(2.54+.51*sin(x+i*1.76))
    var joint=foot+Vector3.UP*1.26+Vector3(v.z,0,-v.x)*.34
    p.sleeve(foot,joint,.14,.106,SHELL)
    p.sleeve(joint,tip,.105,.061,SHELL)
    thorn(tip-Vector3.UP*.38,tip+v*.31,.116,BONE)
    var old=foot+Vector3.UP*.104
    for j in 4:
     var q=foot+v*(j+1)*.38+Vector3(v.z,0,-v.x)*.22*sin(j*2.+x)
     q.y=.061-j*.014
     p.sleeve(old,q,.093-.021*j,.077-.021*j,JOINT if i%2 else SHELL)
     old=q
   for i in 5:
    var a=TAU*i/5.
    var origin=center+Vector3(.68*cos(a),2.34,.68*sin(a))
    p.contour([[0.,.188,.174,0.],[.31,.299,.277,0.],[.736,.119,.116,0.],[.78,.016,.014,0.]],ACID if i==1 else Color("bd713c"),origin,Basis(Vector3.RIGHT,sin(a)*.33),10)
    for s in [-1,1]:
     thorn(origin+Vector3(s*.28,0,0),origin+Vector3(s*.15,.702,.08),.139,SHELL)
