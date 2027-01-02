extends SceneTree
# Offline fabrication. Only imported meshes and their cached materials ship to the device.
class Studio extends "res://kit.gd":
 const COPPER=Color("b86739")
 const GLASS=Color("143b4a")
 const IVORY=Color("bcc6bf")
 const GASKET=Color("0a101b")

 func hose(path,r,col):
  for j in range(1,path.size()):
   var v=path[j]-path[j-1]
   var p=(path[j]+path[j-1])*.5
   part(p.x,p.y,p.z,r,v.length()+r*.26,r,col,1,0,Basis(Quaternion(Vector3.UP,v.normalized())))

 func turbine(x,y,z,r,led):
  for j in 3:part(x,y+.045*j,z,r*(2.-.21*j),.105,r*(2.-.21*j),[BLACK,EDGE,GASKET][j],1)
  for j in 12:
   var a=TAU*j/12.
   var dx=r*cos(a)
   var dz=r*sin(a)
   part(x+.49*dx,y+.158,z+.49*dz,r*.64,.047,r*.14,STEEL,0,0,Basis(Vector3.UP,-a+.37))
   part(x+.94*dx,y+.078,z+.94*dz,.052,.071,.052,COPPER,1)
  part(x,y+.16,z,.47*r,.14,.47*r,EDGE,1)
  part(x,y+.23,z,.27*r,.05,.27*r,led,1)

 func high_street(style):
  var led=[ICE,PINK,GOLD][style]
  var h=5.+style*1.2
  var paint=[Color("285e65"),IVORY,Color("a65c28")][style]
  for side in [-1,1]:
   # Articulated awnings. The shop sign and centre door remain unobstructed.
   for i in 9:
    var x=side*(1.66+i*.343)
    var length=.62+(.38*sin(i*PI/8.) if style!=2 else .11*(i%3))
    part(x,2.99,5.49+length*.47,.309,.083,length,paint if i%3 else BLACK,BEVEL,0,Basis(Vector3.RIGHT,.17))
    part(x,2.91,5.47+length,.288,.047,.076,led if i%3==0 else EDGE)
   for i in 4:
    var z=-3.52+2.27*i
    var cy=2.95+style*.31
    part(side*5.57,cy,z,.153,1.19,1.93,GLASS,BEVEL)
    for j in 6:
     part(side*5.69,cy,z-.83+j*.326,.27,1.26,.058,paint if j%3==0 else BLACK,0,0,Basis(Vector3.UP,side*.32))
    part(side*5.74,cy-.56,z,.115,.043,1.92,led)
   for j in 3:
    var x=side*(4.08-j*.14)
    hose([Vector3(x,h+.27,-4.61),Vector3(x,h+.55,-4.14),Vector3(x,h+.55,-3.68),Vector3(x-side*.71,h+.31,-3.24)],.098,COPPER if j==0 else STEEL)
  turbine(-.94,h+.37,3.34,.84,led)
  for j in 2:
   var path=[]
   for i in 11:
    var f=i/10.
    path.append(Vector3(-4.54+f*9.08,h-1.27-.63*sin(f*PI)-j*.096,5.39+.24*sin(f*PI)))
   hose(path,.048,GASKET if j else COPPER)

 func counter(style):
  var led=[ICE,PINK,GOLD][style]
  for s in [-1,1]:
   for j in 3:
    var x=s*(1.13+j*1.12)
    if style==0:
     # Ribbed paper lanterns with brass suspension brackets.
     part(x,3.07,-3.56,.062,.96,.062,BLACK,1)
     pilot.pad(Vector3(x,2.82,-3.56),Vector3(.487,.655,.487),Color("c95222"))
     for ring in 6:
      var d=.435+.079*sin(ring*PI/5.)
      part(x,2.61+ring*.085,-3.56,d,.028,d,GOLD if ring==2 else COPPER,1)
    elif style==1:
     part(x,1.34,-1.63,.37,.05,.135,IVORY,BEVEL)
     for u in [-1,1]:
      part(x+u*.107,1.61,-1.62,.095,.398,.095,GLASS,1)
      part(x+u*.107,1.75,-1.62,.111,.058,.111,ICE,1)
    else:
     part(x,1.82,-3.51,.11,3.26,.16,COPPER,BEVEL)
     for i in 6:part(x,1.1+i*.26,-3.41,.081,.095,.055,GOLD if i==j else BLACK)
   for i in 8:
    var z=-1.08+i*.67
    part(s*3.81,.261,z,.18,.018,.56,BLACK)
    part(s*3.81,.274,z,.052,.013,.41,led if i%3==0 else EDGE)
   for i in 3:
    part(s*(1.73+i*1.38),.69,4.669,1.21,.59,.09,BLACK,BEVEL)
    for j in 4:part(s*(1.73+i*1.38),.49+.129*j,4.61,1.04,.056,.055,EDGE)

 func machinery(style):
  var led=[GOLD,ICE,Color("95ff45")][style]
  for s in [-1,1]:
   if style==0:
    hose([Vector3(s*.63,1.93,.51),Vector3(s*.87,1.81,.72),Vector3(s*.87,.62,.72),Vector3(s*.65,.44,.59)],.133,COPPER)
    for j in 5:part(s*.87,.74+j*.19,.72,.17,.066,.17,EDGE,1)
   elif style==1:
    for j in 3:
     var a=(.35+j*.24)*s
     part(.798*sin(a),1.22,.798*cos(a),.036,1.28,.066,IVORY,0,0,Basis(Vector3.UP,a))
    part(.69*s,2.21,.53,.29,.21,.31,BLACK,BEVEL)
    part(.69*s,2.32,.53,.21,.037,.21,led,1)
   else:
    hose([Vector3(.47*s,1.18,.37),Vector3(.47*s,1.04,.77),Vector3(.78*s,.74,.77),Vector3(.78*s,.49,.6)],.18,COPPER)
  for j in 8:
   var a=TAU*j/8.
   part(.73*cos(a),.098,.73*sin(a),.116,.126,.116,EDGE,1)

 func chamber(id):
  var led=[GOLD,ICE,GOLD,ICE,Color("95ff45")][id]
  for sx in [-1,1]:
   for sz in [-1,1]:
    var x=sx*10.5
    var z=sz*4.85
    for i in 3:
     var px=x+sx*(i*.24-1.32)
     hose([Vector3(px,2.81,z-2.55),Vector3(px,3.19,z-2.19),Vector3(px,3.19,z+2.19),Vector3(px,2.81,z+2.55)],.153,STEEL if i else COPPER)
    turbine(x+sx*1.04,3.69 if id>=2 else 3.16,z+sz*1.64,.634,led)
    for i in 5:
     var pz=z-.99+i*.49
     part(x-sx*2.11,.36,pz,.081,.52,.45,BLACK,BEVEL)
     part(x-sx*2.164,.441,pz,.036,.065,.26,led if i==1 else EDGE)
   for j in 6:
    var x=sx*(1.33+j*2.37)
    part(x,.52,-11.32,2.21,.89,.24,STEEL,BEVEL)
    for i in 5:part(x,.25+.123*i,-11.17,2.03,.059,.13,BLACK)
    for u in [-1,1]:part(x+u*.87,1.01,-11.28,.132,.092,.18,led)
  if id>=2:
   for j in 7:
    for i in 3:
     var a=(i-1)*.19
     part((j-3)*1.51+a,.253,-10.86,.108,.38,.26,COPPER if i==1 else EDGE,BEVEL)

 func bake(key):
  if !models.has(key):
   if key.begins_with("tower") and key.length()==6:high_street(int(key[-1]))
   if key.begins_with("store"):counter(int(key[-1]))
   if key.begins_with("room"):chamber(int(key[-1]))
   if key.begins_with("works") and key.length()==6:machinery(int(key[-1]))
   if key=="skywalk":
    for s in [-1,1]:
     for j in 10:
      segment(Vector3(1.31*s,3.05,j-5.),Vector3(1.31*s,3.81,j-4.12),.063,COPPER)
      part(1.31*s,3.87,j-4.5,.18,.15,.19,BLACK,BEVEL)
   if key=="terminal":
    for s in [-1,1]:
     part(.36*s,.926,.346,.07,.98,.116,EDGE,BEVEL)
     for j in 4:part(s*.165,.633+j*.045,.367,.236,.021,.068,GOLD if j==1 else BLACK)
   if key=="wing_slab":
    for s in [-1,1]:
     part(1.84*s,.005,0,.11,.016,3.94,BLACK)
     for j in 4:part(1.84*s,.017,j-1.5,.072,.016,.36,EDGE)
   if key.begins_with("bulkhead"):
    for s in [-1,1]:
     for j in 4:
      part(j-1.5,1.594,s*.136,.882,.057,.172,BLACK,BEVEL)
      part(j-1.5,1.63,s*.136,.53,.033,.055,EDGE)
   if key.begins_with("cargo"):
    for s in [-1,1]:
     for u in [-1,1]:
      part(s*.89,.49,u*.89,.215,.9,.215,STEEL,BEVEL)
      part(s*.89,.948,u*.89,.122,.034,.122,COPPER,1)
  return super.bake(key)

func _initialize():
 run.call_deferred()

func run():
 var w=load("res://main.tscn").instantiate()
 w.lighting.setup(w)
 var k=Studio.new(w.lighting,false)
 k.foundation()
 k.district(w)
 if "--streets" in OS.get_cmdline_user_args():
  for key in ["world","foundation","platform"]:write(k.models[key],"res://art/district/"+key)
  release(w)
  return
 w.city.setup(w,k)
 w.skyline.setup(w,k)
 w.frontier.build(w,k)
 w.dungeon.setup(w,k,w.get_child_count())
 w.wings.setup(w,k)
 w.loot.setup(w,k)
 w.arsenal.setup_tanks(w,k)
 for i in 3:
  w.sector.machinery(k,i)
  w.sector.bulkhead(k,i)
  w.sector.hazard(k,i)
  w.detail.facade(k,i)
  w.detail.combine(k,"tower"+str(i))
  w.detail.chassis(k,i)
  w.detail.combine(k,"car"+str(i))
 w.detail.plant(k)
 w.detail.combine(k,"works")
 var keys=k.models.keys()
 print(keys)
 for key in keys:
  if key in ["shadow","shoe","headlights","drop"] or key.begins_with("walker") or key.ends_with("_trim"):continue
  if key in ["car0","car1","car2","air0","air1","spire0","spire1","spire2","terminal"]:continue
  var mesh=k.models[key]
  var city=key.begins_with("tower") or key.begins_with("store") or key.begins_with("car") and !key.begins_with("cargo") or key.begins_with("air") or key.begins_with("spire") or key.begins_with("trail") or key.begins_with("shutter") or key.begins_with("descent") or key.begins_with("biome") or key.begins_with("holo") or key in ["lane_marks","foundation","platform","world","terminal","grate","salvage","skywalk"]
  var path="res://art/"+("district/" if city else "dungeon/")+key
  write(mesh,path)
  if w.detail.pairs.has(mesh):write(w.detail.pairs[mesh],path+"_near")
 release(w)

func release(w):
 for n in [w.cam,w.hud,w.shift.case.voice,w.mixer.music,w.mixer.rain,w.mixer,w.impacts.sparks,w.impacts.jet,w.impacts.ring,w.impacts.lamp]:n.free()
 w.free()
 quit()

func write(mesh,path):
 var scene=Node3D.new()
 var node=MeshInstance3D.new()
 scene.name="NeonRift"
 node.name=path.get_file()
 scene.add_child(node)
 node.owner=scene
 var arrays=mesh.surface_get_arrays(0)
 arrays[Mesh.ARRAY_TEX_UV2]=null
 node.mesh=ArrayMesh.new()
 node.mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arrays)
 var mat=StandardMaterial3D.new()
 mat.vertex_color_use_as_albedo=true
 mat.metallic=.58
 mat.roughness=.5
 node.mesh.surface_set_material(0,mat)
 var doc=GLTFDocument.new()
 var state=GLTFState.new()
 assert(doc.append_from_scene(scene,state)==OK)
 assert(doc.write_to_filesystem(state,path+".glb")==OK)
 scene.free()
