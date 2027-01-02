extends RefCounted
# Compact active particles into a single dynamic draw, without per-hit nodes.
const CAP=256
const MAX_GPU_SPARKS=64
const MAX_OMNI=1
const MAX_DECALS=8
const MAX_WET=2
const MAX_MARKS=MAX_DECALS-MAX_WET-1
const MAX_DROPS=33
var damp=[]
var foot
var shadows=MultiMesh.new()
var debug=ProjectSettings.get_setting("visual/debug_metrics",false)
var elapsed=0.
const HOT=Color(3.8,1.48,.18)
const BLUE=Color(.12,2.9,3.6)
var mesh=MultiMesh.new()
var particles=[]
var cursor=0
var ammo_fx=preload("res://ballistics.gd").new()
var lamp=OmniLight3D.new()
var sparks=GPUParticles3D.new()
var jet=MeshInstance3D.new()
var flare_time=0.
var pulse=0.
var eco=false
var ring=MeshInstance3D.new()
var age=1.
var radius=6.

func setup(world):
	ammo_fx.setup(world)
	var cloud=MultiMeshInstance3D.new()
	mesh.transform_format=MultiMesh.TRANSFORM_3D
	mesh.use_colors=true
	mesh.instance_count=CAP
	mesh.visible_instance_count=0
	var shard=SphereMesh.new()
	shard.radial_segments=6
	shard.rings=2
	mesh.mesh=shard
	mesh.custom_aabb=AABB(Vector3(-115,-3,-47),Vector3(230,20,94))
	cloud.multimesh=mesh
	cloud.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var mat=StandardMaterial3D.new()
	mat.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.vertex_color_use_as_albedo=true
	cloud.material_override=mat
	world.add_child(cloud)
	sparks.emitting=false
	sparks.amount=MAX_GPU_SPARKS
	sparks.lifetime=.81
	sparks.fixed_fps=30
	sparks.local_coords=false
	sparks.visibility_aabb=AABB(Vector3(-116,-8,-48),Vector3(232,30,96))
	sparks.process_material=ShaderMaterial.new()
	sparks.process_material.shader=preload("res://ricochet.gdshader")
	sparks.draw_pass_1=shard
	sparks.material_override=mat
	sparks.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	world.add_child(sparks)
	var flame=SurfaceTool.new()
	flame.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in 9:
		var radial=Vector3.UP.rotated(Vector3.FORWARD,i*TAU/9.)
		var tangent=radial.cross(Vector3.FORWARD)
		for sign_x in [-1,1]:
			flame.set_color(Color(6.,4.,1.6))
			flame.add_vertex(Vector3.ZERO)
			flame.set_color(Color(4.,1.4,.08))
			flame.add_vertex(Vector3.FORWARD*.22+radial*.135+tangent*sign_x*.096)
			flame.set_color(Color(1.5,.19,.018))
			flame.add_vertex(Vector3.FORWARD*(.57+.087*(i%5))+radial*(.026 if i%2 else .264))
	jet.mesh=flame.commit()
	jet.material_override=mat.duplicate()
	jet.material_override.cull_mode=BaseMaterial3D.CULL_DISABLED
	jet.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	world.add_child(jet)
	for i in CAP:
		particles.append({p=Vector3.ZERO,v=Vector3.ZERO,t=0.,life=0.,color=HOT,width=.05})
	lamp.omni_range=6.
	lamp.shadow_enabled=false
	world.add_child(lamp)
	var torus=TorusMesh.new()
	torus.rings=64
	torus.ring_segments=6
	torus.inner_radius=.97
	torus.outer_radius=1.
	ring.mesh=torus
	ring.material_override=mat.duplicate()
	ring.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	world.add_child(ring)
	clear()

func clear():
	ammo_fx.clear()
	flare_time=0.
	jet.hide()
	sparks.restart()
	sparks.emitting=false
	for b in particles:b.t=0.
	mesh.visible_instance_count=0
	pulse=0.
	lamp.hide()
	age=1.
	ring.hide()

func emit(p,v,time,color,width):
	var b=particles[cursor]
	cursor=(cursor+1)%CAP
	b.p=p
	b.v=v
	b.life=time
	b.t=time
	b.color=color
	b.width=width

func flash(p,color,energy):
	if eco or energy< pulse:return
	lamp.position=p
	lamp.light_color=color
	lamp.light_energy=minf(energy,10.)
	lamp.show()
	pulse=energy

func burst(p,dir,count,color=HOT):
	for i in range(maxi(2,count/2) if eco else count):
		var v=Vector3(randf_range(-1,1),randf_range(.05,1.3),randf_range(-1,1))
		v=(v+dir*.55).normalized()*randf_range(3.,10.)
		emit(p,v,randf_range(.17,.56),color,randf_range(.028,.071))

func muzzle(p,dir,player):
	var col=Color(4.,3.1,1.3) if player else HOT
	emit(p,dir*3.,.065,col,.21)
	burst(p,dir,4 if player else 2,col)
	if !eco:ammo_fx.fire(p,dir,player)
	if player:
		if !eco:
			jet.transform=Transform3D(Basis.looking_at(dir),p)
			jet.show()
			flare_time=.064
			var floor_h=ammo_fx.game.get_ref().floor_y(Vector2(p.x,p.z))+.035
			for i in 5:
				var v=dir*ammo_fx.visual_rng.randf_range(1.,5.)+Vector3.UP*(i*.81-3.4)+dir.cross(Vector3.UP)*(i-2)*.83
				sparks.emit_particle(Transform3D(Basis.IDENTITY,p),v,HOT,Color(floor_h,0,0,0),GPUParticles3D.EMIT_FLAG_POSITION|GPUParticles3D.EMIT_FLAG_VELOCITY|GPUParticles3D.EMIT_FLAG_CUSTOM)
		flash(p-dir*.22,Color("ffae60"),7.)
		if !eco:
			for j in 4:emit(p,dir*ammo_fx.visual_rng.randf_range(5.,13.)+Vector3.UP*ammo_fx.visual_rng.randf_range(-.6,.6),.074,HOT,.071)
	else:flash(p,Color("ff7636"),2.1)

func blast(p,emp):
	age=0.
	radius=10. if emp else 6.
	ring.position=p+Vector3.UP*.15
	ring.material_override.albedo_color=Color("52b9cb") if emp else Color("e38c45")
	ring.visible=emp
	var col=BLUE if emp else HOT
	flash(p+Vector3.UP*1.7,ring.material_override.albedo_color,14.)
	for i in (24 if eco else 48):
		var angle=TAU*i/(24 if eco else 48)
		var d=Vector3(cos(angle),0,sin(angle))
		emit(p+d*.7+Vector3.UP*.35,d*randf_range(6.,radius*2.6)+Vector3.UP*randf_range(1.,6.),randf_range(.26,.63),col,.065)
		if !emp and i%2==0:
			emit(p+d*randf_range(.42,1.2)+Vector3.UP*.4,d*randf_range(3.,11.)+Vector3.UP*randf_range(1.,8.),randf_range(.19,.42),Color(3.,randf_range(.16,.92),.028),randf_range(.18,.54))

func tick(dt):
	ammo_fx.tick(dt)
	if flare_time>0.:
		flare_time-=dt
		jet.visible=flare_time>0.
		jet.scale=Vector3.ONE*maxf(.04,flare_time/.064)
	if pulse>0.:
		pulse=maxf(0.,pulse-65.*dt)
		lamp.light_energy=minf(pulse,10.)
		lamp.visible=pulse>0. and !eco
	if age<.42:
		age+=dt
		var r=maxf(.05,radius*(1.-pow(1.-minf(age/.42,1.),2.)))
		ring.scale=Vector3(r,2.,r)
		ring.visible=radius>6. and age<.42
	var active=0
	for b in particles:
		if b.t<=0.:continue
		b.t-=dt
		if b.t<=0.:continue
		b.v.y-=19.*dt
		b.p+=b.v*dt
		if b.p.y<.055:
			b.p.y=.055
			b.v*=Vector3(.65,-.39,.65)
		var f=b.t/b.life
		var w=b.width*(.3+.7*f)
		var basis=Basis.looking_at(b.v.normalized(),Vector3.RIGHT if abs(b.v.normalized().y)>.98 else Vector3.UP)
		basis=basis*Basis.from_scale(Vector3(w,w,w+b.v.length()*.038*f))
		mesh.set_instance_transform(active,Transform3D(basis,b.p))
		mesh.set_instance_color(active,b.color*(.16+.84*f))
		active+=1
	mesh.visible_instance_count=active

func prewarm(world,pools,kit):
	var scorch=world.ordnance.burn_texture()
	var projectiles={"shot":world.ordnance.bullet(true),"ray":world.ordnance.bullet(false)}
	for k in ["shot","ray","mark"]:
		pools[k]=[]
		for i in {"shot":64,"ray":32,"mark":MAX_MARKS}[k]:
			var n
			if k=="mark":
				n=Decal.new()
				n.texture_albedo=scorch
				n.normal_fade=.64
				n.distance_fade_enabled=true
				n.distance_fade_begin=36.
			else:
				n=MeshInstance3D.new()
				n.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
				n.mesh=projectiles[k]
			world.add_child(n)
			n.visible=false
			pools[k].append({n=n,p=Vector2.ZERO,v=Vector2.ZERO,life=0.})
	# One projected contact for the player. Crowds and loot use soft receivers
	# to avoid exhausting the Mobile limit on a single floor mesh.
	var img=Image.create(64,64,false,Image.FORMAT_RGBA8)
	for y in 64:
		for x in 64:
			var p=(Vector2(x,y)-Vector2(31.5,31.5))/32.
			img.set_pixel(x,y,Color(.012,.018,.025,.63*(1.-smoothstep(.04,.94,p.length_squared()))))
	img.generate_mipmaps()
	foot=Decal.new()
	foot.texture_albedo=ImageTexture.create_from_image(img)
	foot.size=Vector3(1.53,.46,1.32)
	foot.normal_fade=.78
	world.actors[0].n.add_child(foot)
	for y in 64:
		for x in 64:
			var p=(Vector2(x,y)-Vector2(31.5,31.5))/32.
			var r=p.length()+.052*sin(p.angle()*5.)+.04*cos(p.angle()*9.)
			img.set_pixel(x,y,Color(.048,.078,.103,.53*(1.-smoothstep(.49,.95,r))))
	img.generate_mipmaps()
	var albedo=ImageTexture.create_from_image(img)
	img.fill(Color(1.,.055,.76))
	img.generate_mipmaps()
	var orm=ImageTexture.create_from_image(img)
	for i in MAX_WET:
		var patch=Decal.new()
		patch.texture_albedo=albedo
		patch.texture_orm=orm
		patch.normal_fade=.8
		patch.size=Vector3(2.7,.22,1.08)
		world.add_child(patch)
		damp.append(patch)
	shadows.transform_format=MultiMesh.TRANSFORM_3D
	shadows.mesh=kit.models.shadow
	shadows.instance_count=MAX_DROPS
	shadows.visible_instance_count=0
	var batch=MultiMeshInstance3D.new()
	batch.multimesh=shadows
	batch.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	world.add_child(batch)

func zone(inside):
	shadows.visible_instance_count=0
	for i in damp.size():
		var side=i*2-1
		damp[i].position=Vector3(side*6.12,.021,side*2.35) if inside else Vector3(side*10.,.021,side*3.22)
		damp[i].rotation.y=PI*.5 if inside else 0.

func contacts(world,dt):
	var count=0
	for d in world.loot.drops:
		if d.id<0 or !d.n.visible:continue
		var ground=world.floor_y(d.p)
		var radius=.47-.12*clampf(d.n.position.y-ground,0.,1.)
		shadows.set_instance_transform(count,Transform3D(Basis.from_scale(Vector3(radius,1.,radius)),world.xyz(d.p,ground+.051)))
		count+=1
	shadows.visible_instance_count=count
	if !debug:return
	elapsed+=dt
	if elapsed<3.:return
	elapsed=0.
	var marks=0
	for mark in world.pools.mark:
		if mark.n.visible:marks+=1
	print("Visual ",world.lighting.ZONES[world.lighting.zone][0]," fps=",Engine.get_frames_per_second(),
		" draws=",RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME),
		" omni=",int(lamp.visible),"/",MAX_OMNI," decals=",marks+damp.size()+int(foot.is_visible_in_tree()),"/",MAX_DECALS,
		" particles=",mesh.visible_instance_count,"/",CAP," gpu_capacity=",sparks.amount," drops=",count)
