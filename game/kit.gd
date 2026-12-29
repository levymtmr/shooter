extends RefCounted
# One PBR material per assembly. Vertex alpha marks emissive faces.
const BLACK=Color("101624")
const STEEL=Color("465472")
const EDGE=Color("8e99ac")
const GOLD=Color("ffa437")
const ICE=Color("36efff")
const PINK=Color("ff295b")
var shapes=[]
var batch=SurfaceTool.new()
var models={}
var material=ShaderMaterial.new()
func _init(lighting):
 material.shader=preload("res://alloy.gdshader")
 material.set_shader_parameter("surface_map",lighting.surface_map)
 material.set_shader_parameter("plates",lighting.plates)
 var tube=CylinderMesh.new()
 tube.radial_segments=10
 tube.rings=0
 tube.height=1
 var ball=SphereMesh.new()
 ball.radial_segments=10
 ball.rings=5
 shapes=[BoxMesh.new().get_mesh_arrays(),tube.get_mesh_arrays(),ball.get_mesh_arrays()]
 batch.begin(Mesh.PRIMITIVE_TRIANGLES)
func segment(start,end,width,color):
 var v=end-start
 var p=(start+end)*.5
 part(p.x,p.y,p.z,width,width,v.length()+.02,color,0,0,Basis.looking_at(v,Vector3.UP))

func part(x,y,z,w,h,d,col,shape=0,axis=0,orientation=null):
 var a=shapes[shape]
 var rot=[Basis.IDENTITY,Basis(Vector3.FORWARD,PI/2),Basis(Vector3.RIGHT,PI/2)][axis]
 var b=rot.scaled(Vector3(w,h,d)) if orientation==null else orientation*Basis.from_scale(Vector3(w,h,d))
 var c=col.srgb_to_linear()
 c.a=1. if col in [ICE,PINK,GOLD,Color.WHITE] else 0.
 var normal_basis=b.inverse().transposed()
 for i in a[Mesh.ARRAY_INDEX]:
  var normal=(normal_basis*a[Mesh.ARRAY_NORMAL][i]).normalized()
  var tangent=normal.cross(Vector3.UP if abs(normal.y)<.95 else Vector3.BACK).normalized()
  var pos=Vector3(x,y,z)+b*a[Mesh.ARRAY_VERTEX][i]
  batch.set_color(c)
  batch.set_normal(normal)
  batch.set_tangent(Plane(tangent,1.))
  batch.set_uv(Vector2(pos.dot(tangent),pos.dot(normal.cross(tangent)))*.42)
  batch.add_vertex(pos)
func finish(parent,key):
 if !models.has(key):
  batch.set_material(material)
  batch.index()
  models[key]=batch.commit()
  batch.begin(Mesh.PRIMITIVE_TRIANGLES)
 var node=MeshInstance3D.new()
 node.mesh=models[key]
 if key=="shadow":node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
 parent.add_child(node)
 return node
func actor(parent,kind):
 var c=[ICE,PINK,GOLD,Color("50ffa6"),Color("bf6eff"),GOLD][kind]
 var armor=[Color("647883"),Color("91394e"),Color("d88031"),Color("098765"),Color("9151bf"),Color("c93439")][kind]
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
  # Segmented helmet, ear cups, webbing and instrument pack.
  part(.03,1.91,0,.39,.055,.17,BLACK)
  part(.04,1.944,0,.23,.02,.048,c)
  part(-.47,1.11,0,.13,.5,.32,STEEL)
  for s in [-1,1]:
   part(.04,1.63,.34*s,.22,.25,.09,STEEL,1,2)
   part(.04,1.63,.39*s,.13,.13,.04,c,1,2)
   part(.17,1.455,.52*s,.075,.065,.24,BLACK)
   part(-.14,1.455,.52*s,.06,.06,.24,EDGE)
   part(-.04,.66,.36*s,.34,.23,.16,Color("694747"))
   part(.38,1.05,.49*s,.09,.295,.295,BLACK,1,1)
  for i in 3:
   part(-.55,.99+.11*i,0,.04,.045,.21,c if i==2 else BLACK)
  if kind==0:
   for side in [-1,1]:
    part(-.035,1.78,side*.276,.32,.135,.113,STEEL)
    part(.12,1.79,side*.28,.096,.106,.129,Color("a86e34"))
    part(.19,1.19,side*.39,.13,.42,.13,BLACK)
    part(.05,1.3,side*.718,.26,.19,.08,STEEL)
    part(.05,1.32,side*.764,.15,.052,.023,GOLD)
    for j in 3:
     part(-.09+j*.10,1.44,side*.635,.047,.067,.114,BLACK)
     part(.29,1.49+j*.052,side*.196,.14,.024,.13,BLACK)
   part(-.51,1.52,-.28,.028,.55,.028,BLACK)
   part(-.51,1.8,-.28,.047,.06,.047,GOLD)
  if kind==4:
   part(1.85,1.18,.35,1.2,.13,.13,EDGE)
   part(.9,1.55,.35,.49,.25,.25,BLACK,1,1)
  if kind==5:
   for signum in [-1,1]:
    part(-.12,1.47,signum*.69,.94,.45,.53,STEEL)
    part(-.12,1.72,signum*.69,.81,.09,.38,PINK)
  if kind in [2,5]:
   part(-.39,1.62,0,.45,.34,1.2,BLACK)
   for i in 5:part(-.39,1.8,(i-2)*.22,.29,.04,.1,c)
 var torso=finish(parent,body)
 var firearm="gun"+str(kind)
 if !models.has(firearm):
  part(.88,1.18,.35,1.28,.29,.27,BLACK)
  part(.92,1.33,.35,.86,.11,.24,EDGE)
  part(.86,1.4,.35,.48,.06,.09,c)
  part(1.62,1.19,.35,.53,.14,.14,STEEL,1,1)
  part(1.86,1.19,.35,.16,.21,.21,c,1,1)
  # Receiver vents, sight rail and muzzle collar.
  part(1.44,1.2,.35,.14,.32,.31,STEEL)
  part(1.71,1.19,.35,.13,.22,.22,BLACK,1,1)
  part(.55,1.43,.35,.18,.17,.19,BLACK)
  part(.49,1.45,.35,.04,.09,.2,c)
  for i in 4:part(1.03+i*.095,1.394,.35,.045,.04,.23,BLACK)
 var weapon=finish(torso,firearm)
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
 return [torso,feet[0],feet[1],weapon]
func tower(parent,x,z,style):
 var neon=[ICE,PINK,GOLD][style]
 var key="tower"+str(style)
 if !models.has(key):
  var h=5.+style*1.2
  part(0,h*.5,0,11,h,10,BLACK)
  for side in [-1,1]:
   part(side*5.32,h*.5,0,.4,h,10.05,STEEL)
   part(side*5.51,1.6,0,.1,.15,9,neon)
   for k in 5:
    part(side*5.51,h-.7,k*1.85-3.7,.09,.35,1.45,neon if k%3 else STEEL)
   part(side*4.7,h*.5,5,.4,h,.34,EDGE)
   part(side*4.7,h*.5,5.19,.15,h-.6,.05,neon)
   part(side*3,1.6,5.03,2.5,2.7,.1,STEEL)
   for k in 7:part(side*3,.42+k*.35,5.1,2.34,.19,.13,BLACK)
   part(side*3,3.1,5.22,2.95,.16,.52,neon)
  part(0,1.5,5.03,2.5,3,.16,STEEL)
  part(0,1.4,5.14,2.2,2.8,.1,BLACK)
  # Illuminated display cases, canopies and a projecting shop sign.
  for side in [-1,1]:
   for row in 3:
    for column in 4:
     part(side*(2.06+column*.62),.8+row*.65,5.21,.43,.29,.08,neon if (column+row+style)%3 else STEEL)
   part(side*3,2.88,5.45,2.9,.12,.92,BLACK)
   part(side*3,2.92,5.91,2.94,.09,.07,neon)
  part(0,3.64,5.22,4.6,.91,.19,BLACK)
  part(0,3.18,5.34,4.54,.055,.07,neon)
  for k in 11:part(k-5,h-.85,5.03,.74,.49,.08,neon if (k+style)%4 else STEEL)
  # Facade conduits, service strips and recessed access panels.
  for side in [-1,1]:
   for k in 2:
    part(side*(4.18+k*.18),1.64,5.17,.115,3.28,.12,EDGE if k else STEEL,1)
    part(side*5.55,2.22+k*.27,0,.17,.17,9.7,STEEL,1,2)
   for i in 4:
    part(side*5.56,1.26,i*2.4-3.6,.15,1.84,.15,EDGE)
    part(side*4.26,.5+i*.8,5.25,.44,.08,.08,BLACK)
   part(side*.83,1.28,5.245,.055,2.45,.09,neon)
   part(side*.39,1.82,5.25,.54,.64,.07,STEEL)
   part(side*.39,1.82,5.3,.42,.48,.04,BLACK)
   part(side*.39,1.92,5.34,.28,.07,.04,neon)
   for k in 5:part(side*(1.94+.51*k),2.98,5.46,.16,.08,.82,STEEL)
  part(0,1.4,5.25,.05,2.68,.08,EDGE)
  part(0,h,0,11.2,.25,10.2,STEEL)
  part(0,h+.14,0,10.6,.15,9.6,BLACK)
  for k in 3:
   part(-3,h+.5,k*2-2,2,.66,1.8,STEEL)
   part(-3,h+.88,k*2-2,1.52,.15,1.52,BLACK,1)
   part(-3,h+.98,k*2-2,.46,.12,.46,neon,1)
   part(2+k,h+.5,0,.55,.55,9,STEEL,1,2)
   for s in [-1,1]:part(2+k,h+.5,s*3,.65,.65,.24,EDGE,1,2)
  for side in [-1,1]:
   part(0,h+.27,side*4.72,10.45,.2,.18,EDGE)
   part(side*5.16,h+.27,0,.18,.2,9.5,STEEL)
   for k in 4:
    part(.03,h+.25,side*(.64+k*1.1),1.66,.09,.96,STEEL)
    part(.03,h+.31,side*(.64+k*1.1),1.43,.07,.72,BLACK)
  for i in 3:
   for j in range(-2,3):part(-3+j*.24,h+1.05,i*2-2,.055,.06,1.36,EDGE)
  part(-4.71,h+1.18,3.8,.1,2.2,.1,EDGE,1)
  part(-4.71,h+2.31,3.8,.16,.17,.16,PINK)
 var node=finish(parent,key)
 node.position=Vector3(x,0,z)
 var signboard=Label3D.new()
 signboard.text=["KAI  RAMEN","RIFT  MED +","ION  TECH"][style]
 signboard.font_size=60
 signboard.pixel_size=.01
 signboard.modulate=neon
 signboard.position=Vector3(0,3.66,5.38)
 node.add_child(signboard)
 var pos=Vector2(x,z)
 var room=interior(parent,style,neon)
 room.position=node.position
 var holo_key="holo"+str(style)
 if !models.has(holo_key):
  if style==1:
   part(0,0,0,1.65,.48,.48,ICE)
   part(0,0,0,.48,1.65,.48,ICE)
  elif style==0:
   part(0,-.26,0,1.5,.74,1.5,ICE,1)
   for j in 3:part(j*.38-.38,.52,0,.11,.65,.11,ICE)
  else:
   part(0,0,0,1.3,1.3,1.3,ICE)
   for j in 4:part(j*.34-.51,0,0,.1,1.8,.2,ICE)
  var shader_mat=ShaderMaterial.new()
  shader_mat.shader=preload("res://holo.gdshader")
  shader_mat.set_shader_parameter("tint",neon)
  batch.set_material(shader_mat)
  models[holo_key]=batch.commit()
  batch.begin(Mesh.PRIMITIVE_TRIANGLES)
 var holo=finish(node,holo_key)
 holo.position=Vector3(-3,4.36,5.92)
 holo.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
 parent.blocks.append([node,pos,5.+style*1.2,signboard.text,room,holo])
 parent.obstacle(pos+Vector2(0,-3.25),Vector2(11,3.5),true)
 for side in [-1,1]:
  parent.obstacle(pos+Vector2(side*4.75,0),Vector2(1.5,7),true)
  parent.obstacle(pos+Vector2(side*3.48,4.75),Vector2(4.04,.5),true)
  parent.obstacle(pos+Vector2(side*5.32,4),Vector2(.36,1.5),true)
func district(parent):
 for x in [-43,-27,-11,11,27,43]:
  for z in [-25,-11,11,25]:
   tower(parent,x,z,posmod(int(x/4)+int(z/7),3))
 for x in [-43,-27,-11,11,27,43]:
  for z in [-25,-11,11,25]:
   part(x,.08,z,11.12,.16,10.12,STEEL)
   part(x,.17,z,10.7,.04,9.7,BLACK)
   for s in [-1,1]:
    part(x,.23,z+s*4.93,10.8,.09,.1,PINK)
 for s in [-1,1]:
  for t in [-1,1]:
   for i in 3:
    var x=s*(6+16*i)
    var z=t*4
    parent.obstacle(Vector2(x,z),Vector2(5,1),false)
    part(x,.44,z,5,.88,1,BLACK)
    for j in range(-2,3):
     part(x+j,.61,z,.92,.68,1.04,STEEL)
     part(x+j,.98,z,.81,.08,.76,BLACK)
     part(x+j,1.04,z,.72,.045,.12,ICE)
     part(x+j,.44,z+.54,.57,.15,.04,Color("ff9234"))
  for i in range(-13,14):
   part(i*4,.64,s*34,3.94,1.28,1,STEEL)
   part(i*4,1.3,s*34,3.52,.08,.19,GOLD)
  for x in [19,35]:
   for j in range(-4,5):
    part(s*x,.012,j*.7,3,.02,.33,EDGE)
 finish(parent,"world")

func vehicle(parent,style):
 var key="car"+str(style)
 if !models.has(key):
  var paint=[Color("286480"),Color("923867"),Color("bf772d")][style]
  part(0,.04,0,3.72,.04,1.49,BLACK)
  part(0,.39,0,3.65,.42,1.45,paint)
  part(-.23,.69,0,2.23,.38,1.31,BLACK)
  part(-.32,.91,0,1.45,.1,1.23,paint)
  for s in [-1,1]:
   part(1.84,.52,.45*s,.1,.15,.43,Color.WHITE)
   part(-1.84,.48,.42*s,.1,.13,.49,PINK)
   part(0,.31,.74*s,3.12,.07,.04,ICE)
   for u in [-1,1]:part(u*1.18,.28,.71*s,.56,.56,.18,BLACK,1,2)
  part(.04,.98,0,.86,.05,.93,BLACK)
  part(.04,1.01,0,.76,.03,.8,STEEL)
  for side in [-1,1]:
   part(1.41,.615,.39*side,.74,.04,.11,BLACK)
   part(.63,.71,.81*side,.24,.11,.25,paint)
   part(-.12,.68,.665*side,.09,.44,.06,paint)
   for u in [-1,1]:part(u*1.18,.28,.81*side,.32,.32,.04,EDGE,1,2)
  for i in 3:part(-1.29-i*.16,.62,0,.08,.05,1.,BLACK)
 return finish(parent,key)

func citizen(parent,style):
 var key="walker"+str(style)
 if !models.has(key):
  var coat=[Color("9358d6"),Color("24ba9b"),Color("e3b741")][style]
  part(0,.04,0,.7,.05,.66,BLACK,1)
  for s in [-1,1]:
   part(0,.89,.33*s,.19,.53,.18,coat,1)
  part(0,.85,0,.49,.78,.55,coat,1)
  part(0,1.32,0,.48,.54,.49,BLACK,2)
  part(.03,1.49,0,.52,.31,.56,coat,2)
  part(-.25,.92,0,.19,.43,.39,STEEL)
  part(-.35,.97,0,.04,.06,.32,ICE)
  part(0,1.16,0,.55,.13,.59,STEEL,1)
  part(.23,.87,0,.05,.57,.06,BLACK)
  part(.21,1.4,0,.09,.085,.38,ICE)
  for s in [-1,1]:part(0,.9,s*.34,.22,.08,.22,EDGE,1)
 var walker=finish(parent,key)
 for side in [-1,1]:
  if !models.has("shoe"):
   part(0,-.28,0,.21,.55,.2,BLACK)
   part(.045,-.53,0,.31,.15,.21,STEEL)
  var leg=finish(walker,"shoe")
  leg.position=Vector3(0,.61,side*.14)
  leg.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
 return walker

func upgrades(torso,weapon):
 var pieces=[]
 part(1.08,1.47,.35,.79,.1,.26,PINK)
 part(.93,.93,.35,.37,.35,.26,BLACK)
 pieces.append(finish(weapon,"pulso"))
 part(1.68,1.19,.35,.95,.34,.34,BLACK,1,1)
 part(2.13,1.19,.35,.16,.38,.38,GOLD,1,1)
 part(.88,1.52,.35,.49,.22,.22,GOLD,1,1)
 pieces.append(finish(weapon,"orbita"))
 for s in [-1,1]:
  part(.01,1.42,s*.54,.64,.25,.44,STEEL,2)
  part(.01,1.55,s*.54,.42,.06,.15,ICE)
 pieces.append(finish(torso,"carbono"))
 for s in [-1,1]:
  part(0,1.4,s*.58,.64,.34,.46,EDGE)
  part(0,1.59,s*.58,.51,.06,.15,GOLD)
 pieces.append(finish(torso,"titanio"))
 return pieces

func interior(parent,style,neon):
 var key="store"+str(style)
 if !models.has(key):
  part(0,1.9,-4.85,11,3.8,.3,BLACK)
  part(0,3.58,-4.65,10.8,.12,.18,neon)
  part(0,.22,1,4,.04,6,STEEL)
  for s in [-1,1]:
   part(s*5.34,1.,0,.32,2.,10,BLACK)
   part(s*5.34,2.,0,.32,.06,10,neon)
   part(s*3.48,.54,4.85,4.04,1.08,.32,STEEL)
   part(s*3.48,1.1,4.85,4.04,.06,.32,neon)
   part(s*1.42,.23,1.8,.05,.04,6.5,neon)
   for j in 3:
    part(s*4.57,.8,j*2-2,1.1,1.42,1.87,STEEL)
    part(s*4.57,1.53,j*2-2,1.,.08,1.69,BLACK)
    for l in 3:
     part(s*4.57,1.61,j*2-2+l*.41-.42,.77,.08,.23,neon if l==j else EDGE)
  part(0,.65,-2,7,1.3,1,STEEL)
  part(0,1.34,-2,7.24,.12,1.18,BLACK)
  part(0,1.21,-1.48,6.9,.08,.08,neon)
  for j in 9:
   var x=j-4
   for row in 3:
    var y=.78+row*.92
    part(x,y,-4.25,.99,.08,.78,EDGE)
    if style==0:
     part(x,y+.23,-4.25,.62,.36,.62,Color("b64926"),1)
     part(x,y+.41,-4.25,.58,.05,.58,GOLD,1)
    elif style==1:
     part(x,y+.37,-4.25,.55,.69,.55,STEEL,1)
     part(x,y+.41,-4.25,.58,.25,.58,neon,1)
    else:
     part(x,y+.36,-4.25,.8,.56,.53,BLACK)
     part(x,y+.36,-3.97,.68,.4,.04,neon if j%3==row else STEEL)
  part(2,1.66,-2,1.04,.61,.13,BLACK)
  part(2,1.66,-1.92,.92,.47,.04,ICE)
 var room=finish(parent,key)
 var clerk=citizen(room,style)
 clerk.position=Vector3(0,.2,-3.14)
 clerk.rotation.y=-PI/2
 room.hide()
 return room
