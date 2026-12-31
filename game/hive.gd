extends RefCounted
const ZONE=2
const GATE=Vector2(0,-27)
var meshes={}
var carapace=ShaderMaterial.new()
var ramparts=[]
var swarm=[]
var cordon
var nursery

func setup(w,k):
 var registry=w.lighting.library.assets
 for key in ["nursery","cordon","airlock","bunker","brood","razor","spitter","matriarch"]:
  meshes[key]=registry.scene_mesh("res://art/hive/"+key+".glb")
 carapace.shader=preload("res://chitin.gdshader")
 carapace.set_shader_parameter("relief",preload("res://art/pbr/actors/normal.png"))
 carapace.set_shader_parameter("scales",preload("res://art/pbr/actors/patina.png"))
 var portal=place(w,"airlock",k.material)
 portal.position=w.xyz(GATE)
 for s in [-1,1]:w.obstacle(GATE+Vector2(2.153*s,0),Vector2(.76,2.2),true)
 var label=Label3D.new()
 label.position=portal.position+Vector3.UP*3.94
 label.text="▼  "+w.lang.localize(w.dungeon.NAMES[ZONE])
 label.billboard=BaseMaterial3D.BILLBOARD_ENABLED
 label.font_size=52
 label.pixel_size=.012
 label.modulate=w.dungeon.COLORS[ZONE]
 w.frontier.signs.append(label)
 w.add_child(label)

func place(w,key,mat):
 var n=MeshInstance3D.new()
 n.mesh=meshes[key]
 n.material_override=mat
 w.add_child(n)
 return n

func populate(w,k):
 cordon=place(w,"cordon",k.material)
 cordon.hide()
 nursery=place(w,"nursery",k.material)
 nursery.hide()
 for i in 15:
  var n=place(w.actors[i+1].n,"razor",carapace)
  n.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
  n.hide()
  swarm.append(n)
 for s in [-1,1]:
  for t in [-1,1]:
   for spec in [["brood",6.79,8.98],["bunker",2.6,8.88],["brood",9.87,4.49]]:
    var n=place(w,spec[0],k.material)
    n.position=Vector3(s*spec[1],3.29 if spec[1]>9. else 0.,t*spec[2])
    n.rotation.y=atan2(t*spec[2],-s*spec[1])
    n.hide()
    ramparts.append(n)

func select_room(w):
 var active=w.dungeon.index==ZONE
 w.lighting.floor_mat.set_shader_parameter("hive",active)
 cordon.visible=active
 nursery.visible=active and w.levels.current<2
 for n in ramparts:n.visible=active
 if !active:return
 for i in w.sector.props.size():
  w.sector.props[i].mesh=meshes.bunker if i%2 else meshes.brood
 if w.levels.current<2:
  w.wings.batches.tower.mesh=meshes.brood
  w.wings.batches.case.mesh=meshes.bunker
  # Copy collision data before adding the outpost defenses to the wing grid.
  w.walls=w.walls.duplicate()
  for n in ramparts:
   if n.position.y==0.:w.obstacle(Vector2(n.position.x,n.position.z),Vector2(1.8,1.8),true)
 else:
  for n in ramparts:
   if n.position.y==0.:n.visible=false

func equip(w,a,i):
 var active=w.dungeon.index==ZONE
 for j in 3:a.parts[j].visible=!active
 var n=swarm[i-1]
 n.visible=active
 if !active:return
 var queen=i==15
 n.mesh=meshes.matriarch if queen else (meshes.spitter if i%3==0 else meshes.razor)
 n.scale=Vector3.ONE*(1.18 if queen else (1.08 if i%3==0 else .86))
 n.position=Vector3.ZERO
 n.set_instance_shader_parameter("gait",Vector4.ZERO)
 if a.hp>0 and !queen:
  a.role="warden" if i%3==0 else "stalker"
  a.n.scale=Vector3.ONE*(1.16 if a.elite else 1.)

func animate(a,i):
 var n=swarm[i-1]
 var walk=minf(1.,a.v.length()*.3) if a.stun<=0 else 0.
 n.position.y=.038*absf(sin(a.motion.phase))+.017*sin(a.motion.breath)
 n.set_instance_shader_parameter("gait",Vector4(a.motion.phase,walk,maxf(a.motion.kick,clampf(1.-a.wait*3.,0.,1.)),0.))

func collapse(a,i,dt):
 a.motion.fall+=dt
 var t=smoothstep(.0,.66,a.motion.fall)
 swarm[i-1].set_instance_shader_parameter("gait",Vector4(0,0,0,t))
 if a.motion.fall>1.05:a.n.hide()
