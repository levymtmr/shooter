extends SceneTree
const OUT="res://art/actors/"
const STITCH=Color("ab9276")
const INK=Color("0a121b")
const WEB=Color("3e4548")
const NICKEL=Color("89969b")
class Workshop extends Node3D:
 var detail=preload("res://detail.gd").new()
 var squad=preload("res://squad.gd").new()
 var encounter=preload("res://encounter.gd").new()
 var actors=[]
var k
var w
var driver
var total=0

func _initialize():
 run.call_deferred()

func run():
 w=Workshop.new()
 root.add_child(w)
 var env=preload("res://env_controller.gd").new()
 env.setup(w)
 k=preload("res://kit.gd").new(env,false)
 for i in 16:w.actors.append({parts=[w]})
 driver=preload("res://puppet.gd").new()
 for i in 6:
  var key="body"+str(i)
  tailored(i)
  k.actor(w,i)
  bind_mesh(key,k.models[key])
  if i:
   w.detail.soldier(k,i)
   w.detail.combine(k,key)
   bind_mesh(key+"_near",w.detail.pairs[k.models[key]])
 for side in 2:bind_mesh("leg"+str(side),k.models.operator_leg,side)
 driver.free()
 driver=preload("res://puppet.gd").new(true)
 for i in 3:
  var key="walker"+str(i)
  pedestrian(i)
  k.citizen(w,i)
  bind_mesh(key,k.models[key])
  w.detail.civilian(k,i)
  w.detail.combine(k,key)
  bind_mesh(key+"_near",w.detail.pairs[k.models[key]])
 for side in 2:bind_mesh("shoe"+str(side),k.models.shoe,side)
 driver.free()
 driver=preload("res://puppet.gd").new()
 for i in 3:
  for elite in [false,true]:
   var key="troop"+str(i)+str(elite)
   faction(i,elite)
   w.squad.suit(w,k,i,[k.GOLD,k.ICE,Color("95ff45")][i],elite)
   bind_mesh(key,k.bake(key))
  var key="regalia"+str(i)
  crown(i)
  w.detail.boss(w,k,i)
  bind_mesh(key,k.models[key])
  for piece in w.encounter.rig.joints[i]:
   var name="link%d_%d"%[i,piece.side]
   bind_mesh(name,piece.node.mesh,-1,true)
 print("Actor meshes: ",total)
 driver.free()
 w.free()
 quit()

func fit(a,b,p):
 return clampf((p-a).dot(b-a)/a.distance_squared_to(b),0.,1.)

func bind_mesh(key,mesh,side=-1,fixed=false):
 var arrays=mesh.surface_get_arrays(0)
 var points=arrays[Mesh.ARRAY_VERTEX]
 var colors=arrays[Mesh.ARRAY_COLOR]
 var tags=arrays[Mesh.ARRAY_TEX_UV2]
 var bones=PackedInt32Array()
 var weights=PackedFloat32Array()
 bones.resize(points.size()*4)
 weights.resize(points.size()*4)
 var uv=PackedVector2Array()
 uv.resize(points.size())
 var joints=driver.rest
 var civilian=driver.civilian
 for i in points.size():
  var v=points[i]
  if civilian and side<0:
   # Raise the trouser waist, keep the shoulders and the hood anchored.
   v.y+=.127*(1.-smoothstep(.63,1.275,v.y))
   var neck=smoothstep(1.335,1.45,v.y)
   v.z*=1.-.19*neck
   v.x=lerpf(v.x,.04+(v.x-.04)*.84,neck)
   v.y-=maxf(0.,v.y-1.365)*.18
   points[i]=v
  var mark=roundi(tags[i].x)
  var a=0
  var b=0
  var t=0.
  if side>=0:
   var thigh=9+side*3
   a=thigh if v.y>joints[thigh+1].y-.088 else thigh+1
   b=a+1
   t=1.-smoothstep(joints[b].y-.087,joints[b].y+.087,v.y)
  elif mark in [1,2,3]:
   var arm=3 if mark==1 or (mark==3 and v.z<0.) else 6
   var u=fit(joints[arm],joints[arm+1],v)
   var l=fit(joints[arm+1],joints[arm+2],v)
   var along=u if v.distance_squared_to(joints[arm].lerp(joints[arm+1],u))<v.distance_squared_to(joints[arm+1].lerp(joints[arm+2],l)) else 1.+l
   a=arm if along<1.34 else arm+1
   b=a+1
   t=smoothstep(.74,1.24,along) if a==arm else smoothstep(1.64,1.86,along)
  elif !fixed:
   var head=joints[2].y
   if v.y>head-.035 and absf(v.z)<.31 and v.x>-.224:
    a=1
    b=2
    t=smoothstep(head-.035,head+.056,v.y)
   else:
    b=1
    t=smoothstep(.88,1.23,v.y)
  bones[4*i]=a
  bones[4*i+1]=b
  weights[4*i]=1.-t
  weights[4*i+1]=t
  # Rest-space UVs stay attached to the fabric during skinning.
  var c=colors[i]
  var textile=c.v<.07 or (civilian and v.y<1.34 and c.a<.1 and c.v<.45)
  uv[i]=Vector2(0.,12. if textile else 4.)+Vector2(v.x+.73*v.z,v.y-.44*v.z)*.93
 arrays[Mesh.ARRAY_VERTEX]=points
 arrays[Mesh.ARRAY_BONES]=bones
 arrays[Mesh.ARRAY_WEIGHTS]=weights
 arrays[Mesh.ARRAY_TEX_UV2]=uv
 var result=ArrayMesh.new()
 result.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arrays)
 result.resource_name=key
 load(ProjectSettings.globalize_path("res://../tools/glb_pack.gd")).write(result,OUT+key,preload("res://puppet.gd").new(civilian))
 total+=1

func tailored(style):
 var p=k.pilot
 var accent=[k.ICE,k.PINK,k.GOLD,k.ICE,k.PINK,k.GOLD][style]
 # Ribbed ballistic collar, offset closure, radio and woven tie-downs.
 var field=[Color("695c46"),Color("505b51"),Color("483d34"),Color("4c5049"),Color("535864"),Color("614a39")][style]
 for j in 3:
  p.contour([[1.465+j*.033,.189,.222,.014],[1.492+j*.033,.206,.235,.019],[1.507+j*.033,.188,.222,.014]],field.darkened(j*.12),Vector3.ZERO,Basis.IDENTITY,18)
 for s in [-1,1]:
  var pivot=Basis(Vector3.BACK,.14)
  for j in 3:
   var z=(.047+j*.097)*s
   p.contour([[-.121,.028,.031,.014],[-.098,.051,.047,.008],[.071,.059,.048,-.011],[.101,.04,.043,-.02],[.106,.001,.001,-.02]],field,Vector3(.301,1.143,z),pivot,10,.46)
   k.part(.356,1.188,z,.019,.066,.088,field.lightened(.09),0,0,pivot)
   k.part(.365,1.158,z,.023,.049,.024,INK)
   k.part(.379,1.166,z,.009,.012,.027,NICKEL)
  for j in 4:
   k.part(-.441,1.071+j*.093,s*.114,.029,.048,.176,field)
   k.part(-.458,1.071+j*.093,s*.16,.015,.052,.018,INK)
  # Reinforced upper arm patch and insignia.
  for j in 3:
   k.part(.024,1.396+j*.029,.563*s,.134-j*.028,.015,.017,STITCH if j==0 else WEB,0,0,Basis(Vector3.BACK,.18))
  k.part(.014,1.289,.558*s,.193,.103,.038,field)
  for j in 4:k.part(-.056+j*.043,1.29,.579*s,.018,.052,.009,INK)
 # Close-fitting respirator, overlapping ceramic cheek guards and temple rail.
 p.head=true
 for s in [-1,1]:
  p.sleeve(Vector3(.168,1.851,.151*s),Vector3(.286,1.804,.143*s),.027,.018,NICKEL)
  p.pad(Vector3(.267,1.69,.143*s),Vector3(.114,.103,.073),WEB,Basis(Vector3.BACK,-.31))
  p.sleeve(Vector3(.279,1.66,.127*s),Vector3(.346,1.653,.132*s),.043,.034,INK)
  for j in 3:p.pad(Vector3(.321,1.66+j*.026,.124*s),Vector3(.056,.011,.061),NICKEL,Basis.IDENTITY,8)
  p.pad(Vector3(.064,1.761,.238*s),Vector3(.123,.051,.034),accent)
 p.head=false
 for s in [-1,1]:
  # Webbing, double bar adjusters, side release clips and stitched edges.
  var start=Vector3(.141,1.493,.246*s)
  var end=Vector3(.288,1.118,.196*s)
  p.sleeve(start,end,.041,.033,INK)
  for j in 8:
   var q=start.lerp(end,(j+.45)/8.)
   k.part(q.x+.038,q.y,q.z,.016,.021,.011,STITCH,0,0,Basis(Vector3.BACK,.38))
  for j in 2:
   var q=start.lerp(end,.32+.28*j)
   p.pad(q+Vector3.RIGHT*.032,Vector3(.047,.068,.105),NICKEL,Basis(Vector3.BACK,.38))
   p.pad(q+Vector3.RIGHT*.05,Vector3(.026,.043,.069),INK)
  k.joint=1 if s<0 else 2
  var elbow=Vector3(.203 if s<0 else .046,1.092,.438*s)
  var wrist=p.hand_pos(s)
  for j in 4:
   var q=elbow.lerp(wrist,.38+j*.104)
   p.pad(q+Vector3(0,.059,.046*s),Vector3(.108,.091,.147),WEB if j%2 else NICKEL,Basis(Vector3.BACK,.29),10)
  p.pad(wrist+Vector3(-.027,.025,.072*s),Vector3(.165,.108,.063),INK)
  for j in 4:
   var q=wrist+Vector3(-.05+.034*j,.009,.091*s)
   p.sleeve(q+Vector3.UP*.048,q+Vector3(.013,-.027,-.009*s),.023,.018,WEB)
   p.pad(q+Vector3.UP*.034,Vector3(.036,.032,.024),NICKEL,Basis.IDENTITY,8)
  k.joint=0
  for j in 3:
   var v=Vector3(-.38,1.13+j*.095,.226*s)
   p.sleeve(v,v+Vector3(-.013,.046,0),.049,.047,STITCH)
 if style==0:
  for i in 5:p.pad(Vector3(.294,1.337,(i-2)*.044),Vector3(.019,.046,.024),accent if i<2 else INK)

func pedestrian(style):
 var p=k.pilot
 var coat=[Color("694f88"),Color("26706e"),Color("b2762e")][style]
 for s in [-1,1]:
  # Jacket lapel, storm flap, placket and contrasting hem.
  var edge=Vector3(.182,1.288,.151*s)
  p.sleeve(edge,Vector3(.214,1.102,.02*s),.029,.015,coat.lightened(.15))
  for j in 5:
   k.part(.196,.846+j*.056,s*.038,.018,.027,.023,NICKEL if s>0 else WEB)
  p.contour([[-.081,.042,.079,0.],[.043,.049,.088,0.],[.073,.04,.082,0.]],coat,Vector3(.168,.757,s*.137),Basis(Vector3.RIGHT,.09*s),12,.48)
  var tilt=Basis(Vector3.RIGHT,.21*s)
  for j in 3:
   p.pad(Vector3(-.048,1.272+j*.039,.19*s),Vector3(.396,.074,.121),coat if j!=1 else WEB,tilt)
  k.joint=3
  var a=Vector3(.011,1.27,.274*s)
  var b=Vector3(-.055,1.01,.344*s)
  for j in 3:
   var q=a.lerp(b,.23+.26*j)
   p.contour([[-.04,.085,.087,0.],[-.011,.119,.112,.004],[.005,.117,.11,.005],[.03,.097,.093,0.]],coat,q,Basis(Vector3.BACK,.24 if j%2 else -.18),12)
  p.sleeve(a+Vector3(.082,0,.063*s),b+Vector3(.078,0,.056*s),.012,.009,STITCH)
  p.sleeve(Vector3(.087,.84,.309*s),Vector3(.109,.791,.303*s),.093,.082,INK)
  k.joint=0
  for j in 4:k.part(.178,1.096+j*.051,.157*s,.024,.022,.019,STITCH)
  p.pad(Vector3(-.341,1.113,.144*s),Vector3(.121,.305,.117),WEB)
  k.part(-.404,1.139,.144*s,.025,.153,.052,coat)
 if style==0:
  p.contour([[1.288,.257,.253,-.056],[1.411,.26,.234,-.071],[1.62,.228,.212,-.076],[1.737,.169,.167,-.041],[1.782,.04,.059,0.]],coat)
 elif style==1:
  for s in [-1,1]:p.sleeve(Vector3(.226,1.536,s*.101),Vector3(.259,1.536,s*.101),.067,.058,NICKEL)
 else:
  p.pad(Vector3(.036,1.729,0),Vector3(.367,.136,.315),coat)
  p.pad(Vector3(.209,1.698,0),Vector3(.119,.068,.151),INK)
  p.pad(Vector3(.261,1.698,0),Vector3(.021,.046,.112),k.GOLD)

func faction(t,elite):
 var p=k.pilot
 var led=[k.GOLD,k.ICE,Color("95ff45")][t]
 for s in [-1,1]:
  for i in (5 if elite else 3):
   var q=Vector3(-.168+i*.082,1.49,.556*s)
   p.sleeve(q,q+Vector3(.027,-.134,.029*s),.025,.019,NICKEL if i else led)
  if t==0:
   p.sleeve(Vector3(-.298,1.214,.294*s),Vector3(-.354,1.68,.27*s),.093,.067,Color("974221"))
   for j in 4:k.part(-.366,1.328+j*.081,.264*s,.091,.034,.16,INK)
  elif t==1:
   for j in 3:
    p.pad(Vector3(-.13,1.64+j*.071,.308*s),Vector3(.275,.051,.081),NICKEL,Basis(Vector3.BACK,.32))
  else:
   for j in 5:
    var q=Vector3(-.106-j*.053,1.58+.067*sin(j*.7),.259*s)
    p.pad(q,Vector3(.133,.13,.116),WEB if j%2 else STITCH)

func crown(t):
 var p=k.pilot
 for s in [-1,1]:
  if t==0:
   for j in 4:
    p.pad(Vector3(.087,1.633+j*.057,(.236+j*.042)*s),Vector3(.361,.084,.141),Color("894126"),Basis(Vector3.RIGHT,s*.53))
  elif t==1:
   for j in 5:
    var q=Vector3(-.046,1.636+j*.046,.225*s)
    p.sleeve(q,q+Vector3(-.195,.212+.048*j,.116*s),.029,.011,k.ICE if j==3 else NICKEL)
  else:
   for j in 4:
    p.sleeve(Vector3(.196,1.68,.146*s),Vector3(.264-j*.048,1.544,.18*s),.026,.008,STITCH)
