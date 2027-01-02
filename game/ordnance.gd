extends RefCounted

var grenade
var shadow
var fuse=0.
var velocity=Vector3.ZERO
var puffs=[]
var next=0
var shake=0.

func setup(w,kit):
	kit.part(0,0,0,.39,.49,.39,Color("625732"),2)
	kit.part(0,.23,0,.19,.16,.19,kit.BLACK,1)
	kit.part(.12,.19,0,.3,.08,.12,kit.EDGE)
	for i in [-1,0,1]:
		kit.part(0,.105*i,0,.41-.04*abs(i),.052,.41-.04*abs(i),kit.GOLD if i==0 else kit.BLACK,1)
	grenade=kit.finish(w,"grenade")
	kit.part(0,0,0,.57,.022,.49,kit.BLACK,1)
	shadow=kit.finish(w,"bomb_shadow")
	shadow.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var quad=QuadMesh.new()
	for i in 8:
		var node=MeshInstance3D.new()
		node.mesh=quad
		node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		node.material_override=ShaderMaterial.new()
		node.material_override.shader=preload("res://fireball.gdshader")
		node.material_override.set_shader_parameter("noise_map",w.lighting.surface_map)
		node.material_override.set_shader_parameter("seed",Vector2(randf(),randf()))
		w.add_child(node)
		puffs.append({node=node,age=1.,speed=1.,size=1.,velocity=Vector3.ZERO})
	clear()

func clear():
	fuse=0.
	shake=0.
	grenade.hide()
	shadow.hide()
	for puff in puffs:
		puff.node.hide()
		puff.age=1.

func launch(w):
	var a=w.actors[0]
	var dir=w.axis[1].normalized() if w.axis[1].length()>.1 else Vector2.RIGHT.rotated(-a.n.rotation.y)
	grenade.position=w.at(a.p,1.32)
	velocity=w.xyz(dir*10.,5.8)
	fuse=1.04
	shadow.position=w.at(a.p,.04)
	grenade.show()
	shadow.show()
	w.mixer.cue("reload",-17.,1.6)

func explosion(w,point,nova=false):
	w.impacts.blast(point,false)
	w.mixer.cue("blast",-6.,.75 if nova else .94)
	Input.vibrate_handheld(24,.55)
	shake=.13 if !w.eco else .045
	var scorch=w.fx("mark",Vector2(point.x,point.z),Vector2.ZERO,6.,Vector3(2.8,.012,2.45),.017)
	scorch.rotation.y=randf()*TAU
	var count=3 if w.eco else 7
	for i in count:
		var puff=puffs[next]
		next=(next+1)%puffs.size()
		var dir=Vector3.RIGHT.rotated(Vector3.UP,TAU*i/count+randf_range(-.2,.2))
		puff.age=0.
		puff.size=randf_range(2.6,4.1)
		puff.speed=randf_range(.82,1.35)
		puff.node.position=point+Vector3.UP*.44+dir*(1.13 if nova else .22)
		puff.velocity=dir*randf_range(1.5,3.1)+Vector3.UP*randf_range(1.1,2.5)
		puff.node.basis=w.cam.basis*Basis.from_scale(Vector3.ONE*.45)
		puff.node.material_override.set_shader_parameter("age",0.)
		puff.node.show()
	for i in (9 if w.eco else 22):
		var v=Vector3(randf_range(-8.,8.),randf_range(2.,10.),randf_range(-8.,8.))
		w.impacts.emit(point+Vector3.UP*.4,v,.9,Color(.14,.084,.048),randf_range(.065,.16))

func tick(w,dt):
	shake=move_toward(shake,0.,dt*.82)
	for puff in puffs:
		if puff.age>=1.:continue
		puff.age+=dt*puff.speed
		var t=puff.age
		puff.node.visible=t<1.
		puff.node.position+=puff.velocity*dt
		puff.velocity.x*=.94
		puff.velocity.z*=.94
		puff.node.scale=Vector3.ONE*puff.size*(.16+.68*(1.-exp(-14.*t))+t*.32)
		puff.node.material_override.set_shader_parameter("age",t)
	if fuse<=0.:return
	fuse-=dt
	velocity.y-=19.*dt
	var pos=grenade.position
	pos.y+=velocity.y*dt
	var floor_h=w.floor_y(Vector2(pos.x,pos.z))
	if pos.y<.21+floor_h:
		pos.y=.21+floor_h
		if velocity.y< -2.:w.mixer.cue("reload",-22.,2.)
		velocity*=Vector3(.55,-.34,.55)
	for axis in [0,2]:
		var q=pos
		q[axis]+=velocity[axis]*dt
		var flat=Vector2(q.x,q.z)
		var blocked=flat!=flat.clamp(-w.limit,w.limit)
		for wall in w.walls:
			if wall[0].grow(.17).has_point(flat) and (wall[1] or pos.y<1.1):
				blocked=true
				break
		if blocked:velocity[axis]*=-.54
		else:pos=q
	grenade.position=pos
	grenade.rotate_z(dt*11.)
	shadow.position=Vector3(pos.x,.04+floor_h,pos.z)
	if fuse<=0.:
		grenade.hide()
		shadow.hide()
		var origin=Vector2(pos.x,pos.z)
		explosion(w,w.at(origin))
		for tank in w.arsenal.tanks:
			if tank.p.distance_to(origin)<4. and !w.blocked(origin,tank.p,true):w.arsenal.damage_tank(w,tank,8)
		for a in w.actors:
			if a.role=="player" or a.hp<=0:continue
			var dist=origin.distance_to(a.p)
			if dist<=5. and !w.blocked(origin,a.p,true):
				w.hit(a,roundi(14.-2.*dist)+(5 if 7 in w.gear.growth.skills else 0),origin)

# The tip is at the collision point. The tail extends along local +Z.
func burn_texture():
	var img=Image.create(96,96,false,Image.FORMAT_RGBA8)
	for y in 96:
		for x in 96:
			var p=Vector2(x-48,y-48)/48.
			var r=p.length()*(1.+.095*sin(p.angle()*17.)+.085*cos(p.angle()*23.))
			var c=Color("070812").lerp(Color("703819"),smoothstep(.26,.62,r))
			c.a=1.-smoothstep(.24,.94,r)
			img.set_pixel(x,y,c)
	img.generate_mipmaps()
	return ImageTexture.create_from_image(img)

func scar(w,p):
	w.fx("mark",p,Vector2.ZERO,3.4,Vector3(.47,.32,.37),.025).rotation.y=p.x+p.y

func bullet(enemy,theme=0):
	var surface=SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	var widths=[.018,.081,.058,.018,.002]
	var depths=[-.08,.055,.19,.48,1.35]
	var colors=[Color.WHITE,Color("fff6b1"),Color("ff853e"),Color("c43514"),Color("511411")] if enemy else [Color.WHITE,Color.WHITE,Color("ffe983"),Color("ee9b39"),Color("8b4820")]
	if theme==1:
		colors=[Color.WHITE,Color("a2fbff"),Color("2fcbff"),Color("2c7ce1"),Color("472976")]
		depths=[-.14,.03,.37,.95,1.65]
	elif theme==2:
		colors=[Color.WHITE,Color("ddff66"),Color("84ff45"),Color("599828"),Color("1c481d")]
		widths=[.02,.15,.13,.051,.002]
		depths=[-.12,.034,.16,.38,.59]
	for section in 4:
		for side in 6:
			for v in [0,1,2,2,1,3]:
				var k=section+(v>>1)
				var angle=TAU*(side+(v%2))/6.
				surface.set_color(colors[k].srgb_to_linear())
				surface.add_vertex(Vector3(cos(angle)*widths[k],sin(angle)*widths[k],depths[k]))
	var mat=StandardMaterial3D.new()
	mat.vertex_color_use_as_albedo=true
	mat.albedo_color=Color(2.9,2.1,1.45) if !enemy else Color(1.38,1.26,1.08)
	mat.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.cull_mode=BaseMaterial3D.CULL_DISABLED
	surface.set_material(mat)
	return surface.commit()

func trace(w,start,end):
	var travel=end-start
	var size=travel.length()
	if size<.1:return
	var n=w.fx("ray",Vector2.ZERO,Vector2.ZERO,.046,Vector3.ONE,0.)
	var ray=w.pools.ray.back()
	ray.start=start
	ray.travel=travel
	var width=.69 if w.gear.model!=2 else .95
	n.basis=Basis.looking_at(travel)*Basis.from_scale(Vector3(width,width,minf(2.6,size*.32)))
	n.position=start+travel*.33

func update_ray(ray):
	ray.n.position=ray.start+ray.travel*clampf(1.-ray.life/.068,.33,1.)
