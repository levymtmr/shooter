extends RefCounted
# Source meshes are adapted offline to the collision envelopes. The importer
# generates native index LODs. Never duplicate meshes or textures per instance.
const KIT={
 "link_seat":"gaming-chair","recliner":"fabric-recliner-chair","bed":"wooden-platform-bed",
 "wardrobe":"sliding-door-wardrobe","table":"oak-dining-table","fridge":"mini-fridge",
 "lamp":"industrial-pipe-lamp","display":"desktop-computer-monitor","keyboard":"mechanical-keyboard",
 "laptop":"open-laptop-computer","desk":"standing-desk","task_seat":"executive-leather-office-chair",
 "car0":"cyberpunk-sports-car","car1":"futuristic-concept-car","car2":"futuristic-police-car",
 "air0":"futuristic-flying-car","spire0":"cyberpunk-city-building",
 "spire1":"futuristic-skyscraper","spire2":"industrial-factory-building",
 "terminal":"sci-fi-computer-terminal","vendor":"outdoor-vending-machine",
 "cabinet":"sci-fi-server-rack","reactor":"sci-fi-power-generator",
 "panel":"sci-fi-control-panel","coil":"electrical-transformer-model",
 "incubator":"laboratory-incubator","lantern":"modern-led-street-light",
 "signal":"three-lamp-traffic-light","ramen":"japanese-ramen-shop",
 "pavement":"asphalt-road-segment","drain":"cast-iron-manhole-cover"
}
const ICE=Color("50dfff")
const WARM=Color("ff9439")
var meshes={}
func load_pack(registry,models):
 for key in KIT:
  var source=registry.scene_mesh("res://art/metropolis/"+KIT[key]+".glb")
  if !source:
   push_error("Missing Mint module "+key)
   continue
  var mesh=source.duplicate()
  var src=source.surface_get_material(0)
  var mat=ShaderMaterial.new()
  mat.shader=preload("res://metropolis.gdshader")
  mat.set_shader_parameter("paint",src.albedo_texture)
  mat.set_shader_parameter("grain",src.normal_texture)
  mat.set_shader_parameter("finish_map",src.roughness_texture)
  var warm=key in ["spire2","reactor","signal","ramen","vendor","coil"]
  mat.set_shader_parameter("lamp",WARM if warm else ICE)
  var gain=.62 if key in ["spire0","reactor","terminal","lantern","cabinet","panel","signal"] else .04
  mat.set_shader_parameter("light_gain",gain)
  mat.set_shader_parameter("tint",Color("637589") if key in ["spire1","car1","incubator","terminal"] else Color("becad6"))
  mat.set_shader_parameter("asphalt",key=="pavement")
  mat.set_shader_parameter("vehicle",key.begins_with("car"))
  mesh.surface_set_material(0,mat)
  meshes[key]=mesh
  models[key]=mesh
 models.air1=meshes.air0

func prop(parent,key,at,yaw=0.,distance=24.):
 var n=MeshInstance3D.new()
 n.mesh=meshes[key]
 n.position=at
 n.rotation.y=yaw
 n.visibility_range_end=maxf(24.,distance) if key in ["panel","drain","lantern","coil","incubator"] else maxf(42.,distance)
 n.visibility_range_end_margin=1.4
 n.lod_bias=.26
 n.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
 parent.add_child(n)
 return n

func shop(outside,room,style,x,z):
 # Reuse the podium and retract the upper structure with the existing camera cutaway.
 var h=5.+style*1.2
 var roof=["ramen","spire1","spire0"][style]
 if abs(x)>40:roof="spire2" if style==0 else "spire0"
 var upper=prop(outside,roof,Vector3(0,h-.12,-.42),0.,51.)
 if roof=="spire1":upper.scale.y=.79
 outside.set_meta("height",h+upper.mesh.get_aabb().size.y*upper.scale.y)
 var console=["vendor","incubator","cabinet"][style]
 prop(room,console,Vector3(4.63,.19,3.64),-.9,21.)
 prop(outside,"panel",Vector3(-3.5,1.48,5.12),0.,18.)
 for side in [-1,1]:
  prop(room,console,Vector3(3.54*side,.24,-2.39),-.35*side,15.)
 prop(room,"terminal",Vector3(-2.12,1.39,-1.96),.23,15.).scale=Vector3.ONE*.61
 prop(room,"panel",Vector3(.15,1.83,-3.86),0.,15.)

func street(w):
 # The 80 m straight ends before the lane split. Fit the kerbs below tyre clearance.
 for j in 8:
  prop(w,"pavement",Vector3(j*10.-35.,-.265,0.),0.,32.)
 for s in [-1,1]:
  for t in [-1,1]:
   for j in 3:
    var x=(6.+16.*j)*s
    prop(w,"drain",Vector3(x,.016,2.45*t),0.,16.)
    var post=prop(w,"lantern",Vector3(x,1.01,3.87*t),PI if t>0 else 0.,29.)
    post.scale.y=.79
    if j==0:prop(w,"signal",Vector3(x-.36*s,3.16,3.78*t),-s*PI*.5,23.)

 # Follow the actual dual carriageway past the two tunnel mouths.
 for side in [-1,1]:
  for bank in [-1,1]:
   for j in 6:
    var x=side*(45.+10.*j)
    var lane=1.92+2.78*smoothstep(44.,59.,absf(x))
    var angle=-side*bank*atan2(2.78*(smoothstep(44.,59.,absf(x)+5.)-smoothstep(44.,59.,absf(x)-5.)),10.)
    var strip=prop(w,"pavement",Vector3(x,-.265,bank*lane),angle)
    strip.scale=Vector3(1.012,1.,.47)
   for x in [52.,68.,84.,100.]:
    prop(w,"drain",Vector3(x*side,.026,bank*6.53))
    prop(w,"lantern",Vector3(x*side,0,bank*7.91),PI if bank>0 else 0.).scale.y=.91
   for x in [3.,19.,35.,51.,84.,104.]:
    prop(w,"lantern",Vector3(x*side,0.,bank*34.8),PI if bank<0 else 0.).scale.y=.83
    prop(w,"drain",Vector3(x*side,.018,bank*33.4))

func machines(sector):
 for i in sector.props.size():
  var n=sector.props[i]
  if sector.kind<0:continue
  var key=[["reactor","coil"],["incubator","cabinet"],["coil","reactor"]][sector.kind][i%2]
  n.mesh=meshes[key]
  n.material_override=null
  n.lod_bias=.26
  n.rotation.y=PI if n.position.z>0 else 0.
