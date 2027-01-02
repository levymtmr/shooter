extends RefCounted
const MAX_CASES=18
var visual_rng=RandomNumberGenerator.new()
var rounds=[]
var brass=MultiMesh.new()
var clouds=[]
var next=0
var next_cloud=0
var game

func setup(w):
	game=weakref(w)
	var shell=CylinderMesh.new()
	shell.radial_segments=7
	shell.rings=0
	shell.height=.18
	shell.top_radius=.043
	shell.bottom_radius=.052
	var metal=StandardMaterial3D.new()
	metal.albedo_color=Color("ffae47")
	metal.metallic=.64
	metal.roughness=.31
	metal.emission_enabled=true
	metal.emission=Color("ab5e19")
	shell.material=metal
	brass.transform_format=MultiMesh.TRANSFORM_3D
	brass.mesh=shell
	brass.instance_count=MAX_CASES
	var group=MultiMeshInstance3D.new()
	group.multimesh=brass
	group.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	w.add_child(group)
	for i in MAX_CASES:rounds.append({p=Vector3.ZERO,v=Vector3.ZERO,time=0.,spin=0.,floor_h=0.})
	var quad=QuadMesh.new()
	quad.size=Vector2.ONE*1.95
	for i in 5:
		var n=MeshInstance3D.new()
		n.mesh=quad
		n.material_override=ShaderMaterial.new()
		n.material_override.shader=preload("res://ignition.gdshader")
		n.material_override.set_shader_parameter("grain",w.lighting.surface_map)
		n.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		w.add_child(n)
		clouds.append({node=n,age=1.,velocity=Vector3.ZERO})
	clear()

func clear():
	brass.visible_instance_count=0
	for b in rounds:b.time=0.
	for puff in clouds:
		puff.age=1.
		puff.node.hide()

func fire(p,dir,player):
	var puff=clouds[next_cloud]
	next_cloud=(next_cloud+1)%clouds.size()
	puff.node.position=p+dir*.18
	puff.velocity=dir*1.6+Vector3.UP*.86
	puff.age=0.
	puff.node.material_override.set_shader_parameter("age",0.)
	puff.node.show()
	var w=game.get_ref()
	if !player or w.gear.model==6:return
	var b=rounds[next]
	next=(next+1)%MAX_CASES
	b.p=p-dir*1.02
	b.time=1.45
	b.v=dir.cross(Vector3.UP)*visual_rng.randf_range(2.2,3.8)+Vector3.UP*visual_rng.randf_range(2.1,3.4)-dir*.8
	b.spin=visual_rng.randf_range(0.,TAU)
	b.floor_h=w.actors[0].n.position.y+.048

func tick(dt):
	for puff in clouds:
		if puff.age>=1.:continue
		puff.age+=dt*3.85
		puff.node.position+=puff.velocity*dt
		puff.node.material_override.set_shader_parameter("age",puff.age)
		if puff.age>=1.:puff.node.hide()
	var count=0
	for b in rounds:
		if b.time<=0.:continue
		b.time-=dt
		b.v.y-=16.*dt
		b.p+=b.v*dt
		b.spin+=dt*24.
		if b.p.y<=b.floor_h:
			b.p.y=b.floor_h
			b.v*=Vector3(.71,-.4,.71)
			if b.v.y<.54:b.spin=PI*.5
		var rotation=Basis(Vector3.UP,b.p.x)*Basis(Vector3.RIGHT,b.spin)
		brass.set_instance_transform(count,Transform3D(rotation,b.p))
		count+=1
	brass.visible_instance_count=count
