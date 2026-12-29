extends RefCounted
# Bake directional lighting into vertex colors and batch each rigid assembly.
const BLACK=Color("101624")
const STEEL=Color("465472")
const EDGE=Color("8e99ac")
const GOLD=Color("ffa437")
const ICE=Color("36efff")
const PINK=Color("ff295b")
var shapes=[]
var batch=SurfaceTool.new()
var models={}
var material=StandardMaterial3D.new()
func _init():
 material.vertex_color_use_as_albedo=true
 material.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
 var tube=CylinderMesh.new()
 tube.radial_segments=10
 tube.rings=0
 tube.height=1
 var ball=SphereMesh.new()
 ball.radial_segments=10
 ball.rings=5
 shapes=[BoxMesh.new().get_mesh_arrays(),tube.get_mesh_arrays(),ball.get_mesh_arrays()]
 batch.begin(Mesh.PRIMITIVE_TRIANGLES)
func part(x,y,z,w,h,d,col,shape=0,axis=0):
 var a=shapes[shape]
 var rot=[Basis.IDENTITY,Basis(Vector3.FORWARD,PI/2),Basis(Vector3.RIGHT,PI/2)][axis]
 var b=rot.scaled(Vector3(w,h,d))
 var light=Vector3(-.55,.76,.34)
 var neon=col in [ICE,PINK,GOLD,Color.WHITE]
 for i in a[Mesh.ARRAY_INDEX]:
  var normal=rot*a[Mesh.ARRAY_NORMAL][i]
  var c=col
  if !neon:
   c=col*(.45+.74*maxf(0.,normal.dot(light)))+Color(.04,.015,.075)*maxf(0.,normal.x)
   c.a=1.
  batch.set_color(c.srgb_to_linear() if !neon else c)
  batch.add_vertex(Vector3(x,y,z)+b*a[Mesh.ARRAY_VERTEX][i])
func finish(parent,key):
 if !models.has(key):
  batch.set_material(material)
  batch.index()
  models[key]=batch.commit()
  batch.begin(Mesh.PRIMITIVE_TRIANGLES)
 var node=MeshInstance3D.new()
 node.mesh=models[key]
 parent.add_child(node)
 return node
func actor(parent,kind):
 var c=[ICE,PINK,GOLD][kind]
 var armor=[Color("bde4ee"),Color("91394e"),Color("d88031")][kind]
 var body="body"+str(kind)
 if !models.has(body):
  part(0,.86,0,.67,.73,.77,BLACK,2)
  part(.025,1.12,0,.78,.64,.96,armor,2)
  part(-.32,1.06,0,.3,.73,.66,BLACK)
  for side in [-1,1]:
   part(-.44,1.12,.21*side,.2,.62,.18,STEEL,1)
   part(-.44,1.44,.21*side,.16,.06,.16,c,1)
   part(.05,1.15,.5*side,.54,.51,.42,BLACK,2)
   part(.01,1.29,.53*side,.55,.35,.45,armor,2)
   part(.02,1.46,.54*side,.29,.04,.11,c)
   part(.34,1.02,.48*side,.58,.26,.27,STEEL,1,1)
   part(.6,1.03,.45*side,.26,.29,.29,BLACK,2)
  part(.08,1.57,0,.66,.62,.68,BLACK,2)
  part(.01,1.72,0,.63,.39,.68,armor,2)
  part(.31,1.67,0,.24,.14,.59,c,2)
  part(.36,1.5,0,.2,.21,.34,STEEL)
  part(-.16,1.88,0,.18,.055,.38,c)
  part(.88,1.18,.35,1.28,.29,.27,BLACK)
  part(.92,1.33,.35,.86,.11,.24,EDGE)
  part(.86,1.4,.35,.48,.06,.09,c)
  part(1.62,1.19,.35,.53,.14,.14,STEEL,1,1)
  part(1.86,1.19,.35,.16,.21,.21,c,1,1)
  if kind==2:
   part(-.39,1.62,0,.45,.34,1.2,BLACK)
   for i in 5:part(-.39,1.8,(i-2)*.22,.29,.04,.1,c)
 var torso=finish(parent,body)
 if !models.has("shadow"):
  part(0,.025,0,1.54,.018,1.36,Color("060817"),1)
  part(.2,.04,0,1.05,.04,.98,BLACK,1)
 finish(parent,"shadow")
 var feet=[]
 for s in [-1,1]:
  if !models.has("boot"):
   part(0,.46,0,.32,.68,.32,STEEL,1)
   part(.1,.18,0,.55,.27,.35,BLACK)
   part(.17,.46,0,.22,.3,.32,EDGE,2)
  var foot=finish(parent,"boot")
  foot.position.z=s*.25
  feet.append(foot)
 return [torso,feet[0],feet[1]]
func district(parent):
 for s in [-1,1]:
  var c=ICE if s<0 else PINK
  for j in range(-4,5):
   var z=j*2.8
   part(s*21,.55,z,2,1.1,2.75,STEEL)
   part(s*20.22,1.13,z,.36,.08,2.5,BLACK)
   part(s*20.15,1.2,z,.13,.06,1.95,c)
   part(s*21.1,1.44,z,.86,.86,2.8,Color("814553"),1,2)
   part(s*21.1,1.44,z+1,1,1,.24,BLACK,1,2)
  for i in 5:
   var x=s*(2+i*4)
   part(x,1.45,-12.7,3.98,3,2.4,BLACK)
   part(x,1.7,-11.54,3.45,2.25,.23,STEEL)
   for k in 6:part(x,.9+k*.28,-11.38,3.22,.17,.2,BLACK)
   part(x,2.7,-11.34,3.23,.09,.14,c)
   part(x,3.1,-12,4,.42,.44,STEEL,1,1)
   part(x+s*1.83,1.65,-11.45,.48,3.6,.76,EDGE)
   part(x+s*1.83,1.65,-11,.22,2.26,.12,c)
   part(x,.02,s*10,3.86,.02,.07,EDGE)
   for k in 8:
    part(x-1.8+k*.5,.025,11.8,.4,.03,.74,STEEL)
 for s in [-1,1]:
  for t in [-1,1]:
   var x=s*12
   var z=t*6
   part(x,.24,z,2.3,.48,2.3,BLACK)
   part(x,1.43,z,1.95,2.34,1.95,STEEL)
   for u in [-1,1]:
    part(x+u*.82,1.41,z,.28,2.34,2.06,BLACK)
    part(x+u*.82,1.6,z+1.05,.11,1.48,.07,PINK)
   part(x,2.63,z,2.1,.16,2.1,EDGE)
   part(x,2.75,z,1.88,.14,1.88,BLACK,1)
   for i in 7:
    var angle=i*TAU/7
    part(x+.51*cos(angle),2.84,z+.51*sin(angle),.34,.08,.34,STEEL,1)
   part(x,2.84,z,.55,.11,.55,GOLD,1)
   x=s*6
   z=t*4
   part(x,.44,z,5,.88,1,BLACK)
   for j in range(-2,3):
    part(x+j,.61,z,.92,.68,1.04,STEEL)
    part(x+j,.98,z,.81,.08,.76,BLACK)
    part(x+j,1.04,z,.72,.045,.12,ICE)
    part(x+j,.44,z+.54,.57,.15,.04,Color("ff9234"))
 # Painted bay number and chevrons on the loading lane.
 var ink=Color("73879b")
 for s in [-1,1]:
  part(-.59+s*.39,.019,-6.5,.19,.015,1.72,ink)
  part(-.59,.019,-6.5+s*.78,.8,.015,.16,ink)
  for j in 3:
   part(s*(3+j*.32),.019,-6.5,.18,.015,.42+j*.2,ink)
 part(.61,.019,-7.28,1,.015,.16,ink)
 part(.99,.019,-6.5,.22,.015,1.72,ink)
 finish(parent,"world")
