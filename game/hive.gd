extends RefCounted
const ZONE=2
const GATE=Vector2(0,-27)
var meshes={}
var carapace=[]
var ramparts=[]
var swarm=[]
var cordon
var nursery

func setup(w,k):
	var registry=w.lighting.library.assets
	for key in ["nursery","cordon","airlock","bunker","brood"]:
		meshes[key]=registry.scene_mesh("res://art/hive/"+key+".glb")
	for i in 3:
		var source=["wolf-spider","stag-beetle","desert-scorpion"][i]
		var mesh=registry.scene_mesh("res://art/cast/"+source+".glb")
		meshes[["razor","spitter","matriarch"][i]]=mesh
		var original=mesh.surface_get_material(0)
		var mat=ShaderMaterial.new()
		mat.shader=preload("res://chitin.gdshader")
		mat.set_shader_parameter("shell",original.albedo_texture)
		mat.set_shader_parameter("relief",original.normal_texture)
		mat.set_shader_parameter("orm",original.roughness_texture)
		mat.set_shader_parameter("species",i)
		mat.set_shader_parameter("signal_color",[k.GOLD,Color("95ff45"),k.PINK][i])
		carapace.append(mat)
	var portal=place(w,"airlock",k.material)
	portal.position=w.xyz(GATE)
	for s in [-1,1]:w.obstacle(GATE+Vector2(2.153*s,0),Vector2(.76,2.2),true)
	var label=Label3D.new()
	label.position=portal.position+Vector3.UP*3.94
	label.text="▼  "+w.net.trail.title(ZONE,int(w.lang.english))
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
	var colony=preload("res://scenes/dungeons/Colonia09.tscn").instantiate()
	colony.get_node("Referencia").free()
	w.add_child(colony)
	cordon=colony.get_node("Perimetro")
	nursery=colony.get_node("Incubadora")
	for item in colony.get_children():
		item.hide()
		for n in item.find_children("*","MeshInstance3D",true,false):n.material_override=k.material
		if item.name.begins_with("Defesa"):ramparts.append(item)
	for i in 15:
		var n=place(w.actors[i+1].n,"razor",carapace[0])
		n.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		n.hide()
		swarm.append(n)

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
	n.material_override=carapace[2 if queen else (1 if i%3==0 else 0)]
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
