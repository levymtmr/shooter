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
