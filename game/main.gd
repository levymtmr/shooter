extends Node3D
const C=Color("45fafa")
const R=Color("ff3265")
const Y=Color("ffc052")
const D=Color("091226")
var glass=preload("res://glass.gd").new()
var hud=Node2D.new()
var cam=Camera3D.new()
var walls=[]
var blocks=[]
var skyline=preload("res://skyline.gd").new()
var levels=preload("res://levels.gd").new()
var map_center=Vector2(202,194)
func map_scale():
	if state=="map":return minf((size.x*.5-88.)/limit.x,(size.y*.5-85.)/limit.y)
	return minf(144./limit.x,94./limit.y)
func map_frame():
	var extent=limit*map_scale()
	if wings.root.visible:extent+=Vector2(10,10)
	glass.radar(self,Rect2(map_center-extent,extent*2))
func floor_y(p):
	if dungeon.index>=0:return levels.height(p)
	return -clampf((abs(p.x)-61.)*.25,0.,2.) if abs(p.y)<2.2 and abs(p.x)<73. else 0.
func at(p,h=0.):
	return xyz(p,h+floor_y(p))
var net=preload("res://public_net.gd").new()
var shift=preload("res://first_shift.gd").new()
var city=preload("res://city.gd").new()
var streets=AStarGrid2D.new()
var frontier=preload("res://frontier.gd").new()
const LIMIT=Vector2(109,41)
const YAW=PI*.25
var arsenal=preload("res://arsenal.gd").new()
var offset=Vector3.ZERO
var elevation=52.
var distance=28.
var lead=Vector2.ZERO
var dungeon=preload("res://dungeons.gd").new()
var limit=LIMIT
var focus=Vector2.ZERO
var actors=[]
var pools={}
var ordnance=preload("res://ordnance.gd").new()
var impacts=preload("res://vfx_pool.gd").new()
const Motion=preload("res://motion.gd")
var ending=""
var finish_time=0.
var outfit=preload("res://outfit.gd").new()
var attachments=[]
var encounter=preload("res://encounter.gd").new()
var squad=preload("res://squad.gd").new()
var sector=preload("res://sector.gd").new()
var wings=preload("res://wings.gd").new()
var loot=preload("res://loot.gd").new()
var pad=preload("res://gamepad.gd").new()
var fitting=preload("res://fitting.gd").new()
var detail=preload("res://detail.gd").new()
var forge=preload("res://forge.gd").new()
var gear=preload("res://gear.gd").new()
var readout=preload("res://readout.gd").new()
var record=ConfigFile.new()
var hive=preload("res://hive.gd").new()
var lang=preload("res://language.gd").new()
var slot=preload("res://slot.gd").new()
var state="menu"
var hp=100
var ammo=30
var wave=1
var kills=0
var power=1
var speed=6.
var high=false
var mixer=preload("res://mixer.gd").new()
var eco=false
var layout=preload("res://layout_builder.gd").new()
var lighting=preload("res://env_controller.gd").new()
var clock=0.
var check=0.
var cd=[0.,0.,0.,0.,0.,0.]
var buttons=["ALTA","DASH","EMP","NOVA","REC","GRAN"]
var times=[0.,2.,8.,5.,1.2,4.]
var sticks=[-1,-1]
var origin=[Vector2.ZERO,Vector2.ZERO]
var axis=[Vector2.ZERO,Vector2.ZERO]
var aim=Vector2.RIGHT
var dash=Vector2.RIGHT
var fire=0.
var covered=false
var frame=0
var size:Vector2
func xyz(p,h=0.):
	return Vector3(p.x,h,p.y)
func _ready():
	$Distrito07/Referencia.free()
	Input.joy_connection_changed.connect(_joy_connection)
	gear.restore()
	record.load("user://stats.cfg")
	lang.english=record.get_value("ui","english",false)
	readout.setup(self)
	add_child(mixer)
	mixer.set_mode(record.get_value("audio","mode",0))
	size=get_viewport().get_visible_rect().size
	add_child(cam)
	cam.projection=Camera3D.PROJECTION_PERSPECTIVE
	cam.fov=30.
	cam.near=1.
	cam.far=94.
	cam.position=Vector3(0,32,20)
	cam.look_at(Vector3.ZERO)
	lighting.setup(self)
	impacts.setup(self)
	var kit=preload("res://kit.gd").new(lighting)
	var start=get_child_count()
	kit.district(self)
	net.address.build(self,kit)
	city.setup(self,kit)
	skyline.setup(self,kit)
	frontier.build(self,kit)
	hive.setup(self,kit)
	streets.region=Rect2i(-Vector2i(LIMIT),Vector2i(LIMIT)*2+Vector2i.ONE)
	streets.diagonal_mode=AStarGrid2D.DIAGONAL_MODE_ONLY_IF_NO_OBSTACLES
	streets.update()
	for w in walls:
		var r=w[0].grow(.54)
		for x in range(ceili(r.position.x),floori(r.end.x)+1):
			for z in range(ceili(r.position.y),floori(r.end.y)+1):
				if streets.is_in_boundsv(Vector2i(x,z)):streets.set_point_solid(Vector2i(x,z))
	frontier.plot(streets)
	dungeon.setup(self,kit,start)
	dungeon.city_nodes.append($Distrito07)
	wings.setup(self,kit)
	loot.setup(self,kit)
	ordnance.setup(self,kit)
	for i in 16:
		var n=Node3D.new()
		add_child(n)
		var pieces=kit.actor(n,0 if !i else ([1,3,3,4,2][(i-1)%5] if i<15 else 5))
		actors.append({motion=Motion.new(),parts=pieces,goal=Vector2.ZERO,n=n,p=Vector2.ZERO,v=Vector2.ZERO,hp=0,wait=0.})
		n.visible=false
	detail.setup(self,kit)
	squad.setup(self,kit)
	sector.setup(self,kit)
	encounter.setup(self,kit)
	hive.populate(self,kit)
	for actor in actors:
		actor.bones=preload("res://puppet.gd").new(false,actor.n==actors[15].n)
		actor.n.add_child(actor.bones)
		if kit.models.has("full_body"):
			actor.bones.attach(actor.parts[0])
			if actor.has("shell"):actor.bones.attach(actor.shell)
	if kit.models.has("full_body"):
		for armor in encounter.armor:actors[15].bones.attach(armor)
	attachments=kit.upgrades(actors[0].parts[0],actors[0].parts[3])
	forge.begin(kit)
	arsenal.setup(self,kit)
	forge.setup(self)
	outfit.setup(self,kit)
	forge.release_builder()
	gear.apply(self)
	hp=gear.growth.life()
	shift.setup(self,kit)
	net.setup(self,kit)
	slot.scan(self)
	impacts.prewarm(self,pools,kit)
	add_child(hud)
	hud.draw.connect(paint)
	get_viewport().scaling_3d_scale=.75
	spawn()
func obstacle(p,d,tall):
	var rect=Rect2(p-d/2,d)
	walls.append([rect,tall,AABB(xyz(rect.position,-1),xyz(d,2)),rect.grow(.53)])
func to_world(v):
	var amount=v.length()
	return Vector2(v.x,v.y/sin(deg_to_rad(elevation))).normalized().rotated(-YAW)*amount

func follow(p,dt):
	detail.update(self,p,dt)
	focus=focus.lerp(p,1.-exp(-10.*dt))
	var lane=dungeon.index<0 and abs(p.x)>5. and abs(p.y)>5.
	var blend=1.-exp(-4.*dt)
	var tunnel=frontier.open_roof(p) if dungeon.index<0 else 0.
	var scoped=gear.model==5 and axis[1].length()>.1
	distance=lerpf(distance,-2.*tunnel+(25. if lane else (31. if dungeon.index>=0 else 29.))+(3. if scoped else 0.),blend)
	elevation=lerpf(elevation,12.*tunnel+(55. if lane else (49. if dungeon.index>=0 else 52.)),blend)
	var angle=deg_to_rad(elevation)
	offset=Vector3(sin(YAW)*cos(angle),sin(angle),cos(YAW)*cos(angle))*distance
	lead=lead.lerp(axis[1].normalized()*(2.2 if scoped else 1.1) if axis[1].length()>.1 else Vector2.ZERO,blend)
	if dungeon.index<0:
		net.address.update(p,dt)
		skyline.update(self,p,dt)
		if abs(p.x)>60.:actors[0].n.position.y=floor_y(p)
		for b in blocks:
			var local=p-b[1]
			if abs(local.x)<4. and local.y> -1.5 and local.y<5.4:
				actors[0].n.position.y=.24*clampf((5.4-local.y)*2.,0.,1.)
				break
	levels.rise=lerpf(levels.rise,floor_y(p),blend)
	var target=xyz(focus+lead,.65+skyline.lift+levels.rise)
	cam.position=offset+target
	cam.look_at(target)
	if ordnance.shake>0.:cam.position+=xyz(Vector2.from_angle(clock*183.)*ordnance.shake)
	if dungeon.index>=0:return
	for b in blocks:
		var rel=b[1]-p
		# Test the camera ray against the building footprint.
		var height=1.
		var entry=maxf(rel.x-5.5,rel.y-5.)
		var exit_dist=minf(rel.x+5.5,rel.y+5.)
		if exit_dist>0. and entry<exit_dist+1.3:
			height=clampf((entry-.75)*1.12/b[0].get_meta("height",b[2]),.035,1.)
		var inside=abs(rel.x)<5.5 and abs(rel.y)<5.
		var open=inside or (abs(rel.x)<2.7 and rel.y< -4. and rel.y> -7.6)
		b[4].visible=open
		if open:
			var clerk=b[4].get_child(0).get_node_or_null("Skeleton3D")
			if clerk:clerk.stroll(.05*sin(clock*2.),clock,0.)
		b[0].visible=!open
		b[5].visible=!eco and height>.85 and rel.length_squared()<324.
		if b[5].visible:
			b[5].rotation.y=clock*1.5+b[1].x
			b[5].position.y=4.36+.22*sin(clock*2.+b[1].x)
		if abs(b[0].scale.y-height)>.001:
			b[0].scale.y=lerpf(b[0].scale.y,height,1.-exp(-22.*dt))
func street_cell(p):
	var cell=Vector2i(p.round())
	if streets.is_in_boundsv(cell) and !streets.is_point_solid(cell):return cell
	for step in [Vector2i.LEFT,Vector2i.RIGHT,Vector2i.UP,Vector2i.DOWN]:
		if streets.is_in_boundsv(cell+step) and !streets.is_point_solid(cell+step):return cell+step
	return cell
func spawn():
	skyline.active=-1
	skyline.lift=0.
	for e in readout.events:e.life=0.
	levels.select_room(self)
	impacts.zone(dungeon.index>=0)
	loot.reset(self)
	ending=""
	impacts.clear()
	ordnance.clear()
	arsenal.clear()
	arsenal.reset_tanks(self)
	dungeon.elapsed=0.
	focus=dungeon.position(0)
	follow(focus,1.)
	for group in pools.values():
		for e in group:
			e.life=0.
			e.n.hide()
	for i in actors.size():
		var a=actors[i]
		if a.has("effect"):a.effect.hide()
		a.p=dungeon.position(i)
		a.shelter=a.p
		a.motion=Motion.new()
		a.motion.breath=i*1.47
		if i==0:a.motion.bind(outfit)
		for part in a.parts:part.transform=Transform3D.IDENTITY
		Motion.fit(a.parts,i==15)
		if i==15:
			a.parts[1].show()
			a.parts[2].show()
		a.n.scale=Vector3.ONE
		a.v=Vector2.ZERO
		a.goal=a.p
		dungeon.configure(self,a,i)
		if i:hive.equip(self,a,i)
		a.max_hp=a.hp
		a.n.visible=a.hp>0
		a.n.position=at(a.p)
		a.n.rotation.y=PI if a.p.x>0 else 0.
		a.motion.pose(a,Vector2.ZERO,1./60)
	detail.update(self,focus,1.)
	ammo=gear.capacity()
	cd.fill(0.)
	net.sync(self)
func fx(k,p,v,life,dims,h):
	var group=pools[k]
	var e=group.pop_front()
	group.append(e)
	e.p=p
	e.v=v
	e.life=life
	if k=="mark":
		e.n.size=Vector3(dims.x,.32,dims.z)
	else:e.n.scale=dims
	if k=="shot" and !v.is_zero_approx():
		var width=dims.x*3.25
		e.n.basis=Basis.looking_at(xyz(v))*Basis.from_scale(Vector3(width,width,.87+v.length()*.025))
	e.height=h
	e.n.position=at(p,h)
	e.n.show()
	return e.n
func obstruction(p,q,raised):
	var start=xyz(p)
	var end=xyz(q)
	var distance=INF
	for w in walls:
		if raised and !w[1]:continue
		var contact=w[2].intersects_segment(start,end)
		if contact!=null:distance=minf(distance,start.distance_to(contact))
	return distance
func blocked(p,q,raised):
	return obstruction(p,q,raised)<INF
func slide(a,v):
	for step in [Vector2(v.x,0),Vector2(0,v.y)]:
		var q=(a.p+step).clamp(-limit,limit)
		if dungeon.index>=0 and abs(q.x)<26 and abs(q.y)>11:continue
		var ok=true
		for w in walls:
			if skyline.active>=0 and !w[1]:continue
			if w[3].has_point(q):
				ok=false
				break
		if ok and dungeon.index<0 and skyline.active<0 and city.avenue.blocks(a.p,q):continue
		if ok and (dungeon.index>=0 or skyline.allows(a.p,q)):a.p=q
	a.n.position=at(a.p)
func move(a,v,dt):
	var old=a.p
	slide(a,v+a.motion.push*dt)
	if a.role!="player":
		if dungeon.index==2:
			a.motion.phase=fposmod(a.motion.phase+a.p.distance_to(old)*4.9,TAU)
			a.motion.breath+=dt*2.4
			a.motion.kick=maxf(0.,a.motion.kick-dt*6.)
		else:a.motion.pose(a,a.p-old,dt)
	return a.p-old
func hit(a,damage,source_point=null):
	if a.hp<=0:return
	var dir=(actors[0].p if source_point==null else source_point).direction_to(a.p)
	if gear.bonus[1]>0 and randf()*100.<gear.bonus[1]:damage*=2
	readout.add(self,a,damage)
	a.hp-=damage
	a.motion.push=dir*minf(7.,2.+damage)
	impacts.burst(at(a.p,1.),xyz(-dir),10 if a.hp>0 else 18)
	if a.hp<=0:
		if a.has("effect"):a.effect.hide()
		a.motion.fall=0.
		a.motion.tilt=randf_range(-.4,.4)
		a.n.rotation.y=-dir.angle()+PI
		kills+=1
		gear.growth.gain(self,125 if a.role=="boss" else 15)
		if 2 in gear.growth.skills:hp=mini(gear.growth.life(),hp+2)
		loot.death(self,a)
		gear.earn(150 if a.role=="boss" else 10)
		if a.role=="boss":
			encounter.hide()
			encounter.rig.begin_death(self,a)
		fx("mark",a.p,Vector2.ZERO,8.,Vector3(.87,.012,.52),.022).rotation.y=randf()*PI
func action(i):
	if dungeon.index<0:return
	if cd[i]>0:return
	cd[i]=times[i]
	if i==1:mixer.cue("dash",-10.)
	if i==2:mixer.cue("blast",-9.,1.35)
	if i==4:mixer.cue("reload",-12.)
	Input.vibrate_handheld(14,.35)
	match i:
		0:high=!high
		1:dash=axis[0].normalized() if axis[0].length()>.1 else aim
		5:ordnance.launch(self)
		2,3:
			if i==2:impacts.blast(at(actors[0].p),true)
			else:ordnance.explosion(self,at(actors[0].p),true)
			if i==3:
				for tank in arsenal.tanks:
					if tank.p.distance_to(actors[0].p)<6.:arsenal.damage_tank(self,tank,8)
			for j in range(1,16):
				var a=actors[j]
				if a.hp>0 and a.p.distance_to(actors[0].p)<(10 if i==2 else 6):
					if i==2:a.stun=4. if 4 in gear.growth.skills else 2.5
					hit(a,1 if i==2 else (11 if 1 in gear.growth.skills else 8))
func _physics_process(dt):
	clock+=dt
	size=get_viewport().get_visible_rect().size
	hud.queue_redraw()
	if state=="shop" or (state=="bag" and !gear.pack.tree):
		if pad.active and absf(pad.sticks[1].x)>.2:fitting.rotate(-pad.sticks[1].x*dt*3.)
		fitting.refresh(self)
	if state=="services":net.life.tick_home(self,dt)
	if state!="play":return
	if !shift.modal():net.life.tick(dt)
	if net.trail.zone>=0:
		net.trail.tick(self,dt)
		return
	if shift.case.pending and dungeon.index<0:
		shift.case.pending=false
		shift.pos=Vector2(1,0)
		shift.go(self,shift.Case.LOG)
	if shift.active() and shift.tick(self,dt):return
	readout.tick(dt)
	impacts.tick(dt)
	impacts.contacts(self,dt)
	ordnance.tick(self,dt)
	arsenal.tick(self,dt)
	for body in actors:
		if body.motion.fall>=0. and body.n.visible:
			slide(body,body.motion.push*dt)
			body.motion.push=body.motion.push.move_toward(Vector2.ZERO,dt*18.)
			if dungeon.index==2 and body.role!="player":hive.collapse(body,actors.find(body),dt)
			elif body.role=="boss":encounter.rig.death(self,body,dt)
			elif body.role!="player":squad.collapse(self,body,dt)
			else:body.motion.collapse(body,dt)
	if ending!="":
		finish_time-=dt
		if finish_time<=0.:
			screen(ending)
			ending=""
		return
	frame+=1
	check+=dt
	if check>1.5:
		check=0.
		var vp=get_viewport()
		var fps=Engine.get_frames_per_second()
		vp.scaling_3d_scale=.6 if eco else clampf(vp.scaling_3d_scale+(-.05 if fps<58 else (.025 if fps>=60 else 0.)),.6,.8)
	for i in cd.size():
		if i==4 and cd[i]>0 and cd[i]<=dt:ammo=gear.capacity()
		cd[i]=maxf(0.,cd[i]-dt)
	var me=actors[0]
	var moved=move(me,(dash*26 if cd[1]>times[1]-.19 else axis[0]*net.life.pace()*speed*(1.+.02*gear.growth.stats[1]+.01*gear.bonus[2]))*dt,dt)
	var p=me.p
	if dungeon.index<0:axis[1]=Vector2.ZERO
	follow(p,dt)
	gear.tick(self,dt)
	if dungeon.index<0:
		if net.try_enter(self) or net.trail.try_enter(self,moved):return
		net.walk(self,dt,moved)
		if net.place(self)!="":gear.nearby=""
	gear.growth.alert=maxf(0.,gear.growth.alert-dt)
	var near=false
	for w in walls:
		if !w[1] and w[0].grow(.85).has_point(p):near=true
	if near and !covered:Input.vibrate_handheld(12,.3)
	covered=near
	me.motion.weapon=gear.model
	me.motion.aim_target=1. if high or axis[1].length()>.1 else 0.
	me.motion.duck_target=1. if near and !high else 0.
	me.motion.lift_target=1. if high else 0.
	me.motion.reload_progress=clampf(1.-cd[4]/times[4],0.,1.) if cd[4]>0. else 0.
	fire-=dt
	if axis[1].length()>.1:aim=axis[1].normalized()
	if axis[1].length()>.1:me.n.rotation.y=-aim.angle()
	elif axis[0].length()>.1:
		me.n.rotation.y=lerp_angle(me.n.rotation.y,-axis[0].angle(),1.-exp(-18.*dt))
	me.motion.contact=arsenal.reload_pose(me.motion.reload_progress)
	me.motion.pose(me,moved,dt)
	if axis[1].length()<=.35 or cd[4]>0:fire=maxf(fire,0.)
	if axis[1].length()>.35 and fire<=0 and cd[4]<=0:
		fire=maxf(-dt,fire)+gear.interval
		if gear.model<3:mixer.cue("shot",-14.,[1.,1.24,.76][gear.model])
		ammo-=1
		if !ammo:action(4)
		if gear.model>=3:arsenal.fire(self,me,aim)
		else:
			var dist=36.
			var target=null
			for j in range(1,16):
				var a=actors[j]
				var delta=a.p-p
				if a.hp>0 and delta.dot(aim)>0 and abs(delta.cross(aim))<.82*a.n.scale.x and delta.length()<dist:
					dist=delta.length()
					target=a
			var stop=obstruction(p,p+aim*dist,high)
			if stop<dist:
				dist=stop
				target=null
			var tank=arsenal.nearest_tank(p,aim,dist)
			if tank!=null:
				arsenal.damage_tank(self,tank,power+gear.damage-1)
				dist=(tank.p-p).dot(aim)
				target=null
			me.motion.kick=1.35 if gear.model==2 else 1.
			var muzzle=me.parts[3].to_global(Vector3(2.25 if gear.model==2 else 1.96,1.19,.35))
			impacts.muzzle(muzzle,xyz(aim),true)
			if stop<=dist:
				impacts.burst(at(p+aim*stop,.83 if !high else 1.4),xyz(-aim),7)
				ordnance.scar(self,p+aim*maxf(0.,stop-.17))
			if target!=null:hit(target,power+gear.damage-1)
			var end=at(p+aim*dist,1.35 if high else .8)
			if dist>2.:ordnance.trace(self,muzzle,end)
	if dungeon.index<0:
		loot.tick(self,p,dt)
		if shift.active():city.animate(dt,p)
		else:city.tick(self,p,dt)
		frontier.tick(self,p)
		for mark in pools["mark"]:
			if mark.life>0.:
				mark.life-=dt
				if mark.life<=0.:mark.n.hide()
		for ray in pools["ray"]:
			if ray.life>0.:
				ray.life-=dt
				ordnance.update_ray(ray)
				if ray.life<=0.:ray.n.hide()
		return
	loot.tick(self,p,dt)
	wings.explore(self,p)
	dungeon.elapsed+=dt
	encounter.tick(self,p,dt)
	if !loot.cleared:levels.tick(self,p)
	dungeon.scenery(self)
	var alive=false
	for j in range(1,16):
		var a=actors[j]
		if a.hp<=0:continue
		alive=true
		a.wait-=dt
		a.stun=maxf(0.,a.stun-dt)
		if j%3==frame%3 and a.stun<=0.:dungeon.decide(self,a,j,p)
		if dungeon.index==2:
			move(a,a.v*dt if a.stun<=0. else Vector2.ZERO,dt)
			hive.animate(a,j)
			continue
		if j==15:encounter.rig.prepare(self,a,dt)
		else:squad.prepare(self,a,p)
		move(a,a.v*dt if a.stun<=0. else Vector2.ZERO,dt)
		if j==15:encounter.rig.animate(self,a)
	for k in pools:
		for e in pools[k]:
			if e.life<=0:continue
			e.life-=dt
			if k=="ray":ordnance.update_ray(e)
			if k=="shot":
				var q=e.p+e.v*dt
				if blocked(e.p,q,e.height>1.):
					impacts.burst(at(e.p,.8),xyz(-e.v.normalized()),5,squad.SPARKS[sector.kind])
					e.life=0.
				elif q.distance_to(p)<.62 and cd[1]<times[1]-.19:
					mixer.cue("blast",-18.,1.75)
					me.motion.push=e.v.normalized()*2.6
					impacts.burst(xyz(p,1.),xyz(-e.v.normalized()),9,impacts.BLUE)
					hp-=gear.incoming
					Input.vibrate_handheld(16,.4)
					e.life=0.
				e.p=q
				e.n.position=at(q,e.height)
			if e.life<=0:e.n.hide()
	if hp<=0:
		me.motion.fall=0.
		me.motion.tilt=.32
		impacts.burst(xyz(p,.92),Vector3.UP,22,impacts.BLUE)
		mixer.cue("blast",-10.,.7)
		ending="dead"
		finish_time=.94
	elif !alive and !loot.cleared:
		loot.cleared=true
		gear.growth.gain(self,40)
		for n in levels.hazards:n.hide()
		for n in sector.extra:n.hide()
	else:return
	for shot in pools["shot"]:
		shot.life=0.
		shot.n.hide()
func screen(s):
	slot.note=""
	slot.confirm=""
	pad.cursor=0
	pad.sticks.fill(Vector2.ZERO)
	gear.flush()
	if s in ["dead","upgrade","pause"] and kills>record.get_value("stats","best",0):
		record.set_value("stats","best",kills)
		record.save("user://stats.cfg")
	state=s
	shift.case.voice.stream_paused=s!="play"
	if s=="shop":
		fitting.reset()
		gear.notice=""
		gear.pending=-1
	if s=="bag":
		fitting.reset()
		gear.pack.rebuild(gear)
		gear.pack.tree=false
		gear.pack.from_menu=false
		gear.pack.drag=-1
		gear.pack.held=false
		gear.pack.moving=false
		gear.pack.selected=gear.equipped[0]
		gear.pack.cursor=Vector2i.ZERO
		gear.pending=-1
		gear.notice=""
	map_center=size*.5 if s=="map" else Vector2(202,194)
	sticks.fill(-1)
	axis.fill(Vector2.ZERO)
func center(i):
	return Vector2(size.x-[152,292,396,438,328,308][i],size.y-[360,322,240,127,70,198][i])
func options():
	if state=="upgrade":return ["+1  DANO","+20%  VELOCIDADE","REPARO TOTAL"]
	var actions=["CONTINUAR" if state=="pause" else (("FREE PLAY" if lang.english else "MODO LIVRE") if state=="menu" else "JOGAR"),"ATUALIZAR","ECO  "+("ON" if eco else "OFF"),"NOVO JOGO","CARREGAR","SALVAR" if state=="pause" else "PERSONAGEM","VIDA INIMIGA  "+("ON" if readout.bars else "OFF"),"DANO  "+("ON" if readout.damage else "OFF")]
	return actions
func tile(i):
	if state=="upgrade":return Rect2(size*.5+Vector2(-410+i*280,68),Vector2(260,68))
	return Rect2(Vector2(62+204*(i%2),170+int(i/2)*72),Vector2(193,60))
func audio_rect():
	if state=="upgrade":return Rect2(size*.5+Vector2(-152,178),Vector2(304,58))
	return Rect2(62,460,217,55)
func language_rect():return Rect2(286,460,173,55)
func city_exit():
	return dungeon.back(size*.5) if state=="upgrade" else Rect2(62,525,397,55)
func save_card(i):return Rect2(size.x*.5+8,177+111*i,520,94)
func menu():
	if state in ["menu","pause"]:
		if state=="menu":
			hud.draw_rect(Rect2(Vector2.ZERO,size),Color("050d19"))
			for j in 22:hud.draw_line(Vector2(0,j*36),Vector2(size.x,j*36),Color("102035"))
		var en=int(lang.english)
		var x=save_card(0).get_center().x
		hud.draw_rect(Rect2(x-286,70,572,571),Color("071523f9"))
		hud.draw_line(Vector2(x-286,70),Vector2(x+286,70),C,3.)
		label(Vector2(x,121),["PARTIDAS   /   DISTRITO 07","SAVES   /   DISTRICT 07"][en],24,C)
		for j in 3:
			var rect=save_card(j)
			var data=slot.headers[j]
			hud.draw_rect(rect,Color("112738"))
			hud.draw_rect(rect,Y if j==slot.selected else Color("255268"),false,2.)
			var title="%02d     "%(j+1)
			var desc=["Livre","Empty"][en]
			if !data.is_empty():
				title+=("NEXUS" if data.get("zone",-1)>=0 else ["Cidade","City"][en])+"   •   %d CR"%data.get("bag",{}).get("credits",0)
				desc=data.get("date","Neon Rift")
			label(rect.get_center()-Vector2(0,14),title,20,Y if slot.selected==j else C)
			label(rect.get_center()+Vector2(0,16),desc,16)
		label(Vector2(x,536),["Selecione o espaço e use CARREGAR ou SALVAR.","Select a slot, then LOAD or SAVE."][en],16)
		label(Vector2(x,570),["Controle   /   LB para trocar de espaço","Controller   /   LB cycles slots"][en],16,C)
		if state=="pause":
			hud.draw_rect(Rect2(x-184,590,368,40),Color("17384a"))
			label(Vector2(x,610),["MENU PRINCIPAL  •  SEM SALVAR","MAIN MENU  •  WITHOUT SAVING"][en],15,Y)

	hud.draw_rect(Rect2(40,32,440,645),Color("071123f5"))
	hud.draw_line(Vector2(40,32),Vector2(480,32),C,4.)
	hud.draw_texture_rect(preload("res://icon.png"),Rect2(62,53,96,96),false)
	label(Vector2(310,84),{"menu":"NEON RIFT","pause":"PAUSA","dead":"SINAL PERDIDO"}[state],32)
	label(Vector2(310,126),"NV %d   •   %d CR   /   V %s"%[gear.growth.level,gear.credits,ProjectSettings.get_setting("application/config/version")],16,C)
	for i in options().size():
		hud.draw_rect(tile(i),C if !i else Color("1a304e"))
		label(tile(i).get_center(),options()[i],17,D if !i else C)
	hud.draw_rect(audio_rect(),Color("11243a"))
	hud.draw_rect(language_rect(),Color("17384a"))
	label(language_rect().get_center(),"PT-BR  /  ENGLISH",15,Y)
	label(audio_rect().get_center(),["MÚSICA + EFEITOS","SÓ EFEITOS","SEM SOM"][mixer.mode],17,C)
	if dungeon.index>=0 and state=="pause":
		hud.draw_rect(city_exit(),Y)
		label(city_exit().get_center(),"VOLTAR À CIDADE",17,D)
	elif state=="pause" and shift.case.lead>=0:label(Vector2(260,554),"LYRA   /   "+shift.Case.BUTTONS[shift.Case.TALK][shift.case.lead][int(lang.english)],16,C)
	else:label(Vector2(260,554),"RECORDE   /   %d ABATES"%record.get_value("stats","best",0),18,C)
	label(Vector2(260,605),slot.note if slot.note else (("NEW GAME  •  Story" if lang.english else "NOVO JOGO  •  Campanha") if state=="menu" else ("VEKTOR • Missions   412 • Home" if lang.english else "VEKTOR • Missões   412 • Casa")),15,Y)
	if pad.active:
		hud.draw_rect(tile(pad.cursor).grow(3),Y,false,2.)
		label(Vector2(260,647),"A confirmar    Y áudio    X voltar à cidade",15)
func _joy_connection(id,connected):
	pad.connection_changed(self,id,connected)
func _input(e):
	if ending!="":return
	if net.handle(self,e):return
	if shift.handle(self,e):return
	if pad.handle(self,e):return
	if !(e is InputEventScreenTouch or e is InputEventScreenDrag):return
	if state=="bag":
		gear.pack.input(self,e)
		return
	var p=e.position
	if state=="shop" and gear.inspect_input(self,e):return
	if e is InputEventScreenTouch and e.pressed:
		if state in ["menu","pause"]:
			for j in 3:
				if save_card(j).has_point(p):
					slot.selected=j
					slot.confirm=""
					slot.note=""
					return
			if state=="pause" and Rect2(save_card(0).get_center().x-184,590,368,40).has_point(p):
				if slot.confirm=="quit":screen("menu")
				else:
					slot.confirm="quit"
					slot.note="Confirm exit" if lang.english else "Toque novamente para sair"
				return
		if state in ["menu","pause","dead"] and language_rect().has_point(p):
			lang.english=!lang.english
			record.set_value("ui","english",lang.english)
			record.save("user://stats.cfg")
			for i in frontier.signs.size():frontier.signs[i].text="▼  "+net.trail.title(i,int(lang.english))
			hud.queue_redraw()
			return
		if state=="map":
			screen("play")
			return
		if state=="play" and Rect2(52,94,300,200).has_point(p):
			screen("map")
			return
		if state=="play" and loot.cleared and gear.shop(self).has_point(p):
			loot.advance(self)
			return
		if state in ["pause","upgrade"] and dungeon.index>=0 and city_exit().has_point(p):
			net.leave(self)
			return
		if gear.touch(self,p):return
		if state!="play":
			if audio_rect().has_point(p):
				mixer.set_mode((mixer.mode+1)%3)
				if mixer.mode==2:shift.case.voice.stop()
				record.set_value("audio","mode",mixer.mode)
				record.save("user://stats.cfg")
				mixer.cue("cash",-18.)
				return
			for i in options().size():
				if !tile(i).has_point(p):continue
				if i==3:
					if slot.confirm=="new":slot.new_game(self)
					else:
						slot.confirm="new"
						slot.note="Confirme para zerar mochila e nível. Save mantido."
					return
				if i==5 and state=="pause" and !slot.headers[slot.selected].is_empty() and slot.confirm!="save":
					slot.confirm="save"
					slot.note="Confirm overwrite" if lang.english else "Confirme para substituir o save"
					return
				slot.confirm=""
				if i==4:
					slot.load_run(self)
					return
				if i>=6:
					if i==6:readout.bars=!readout.bars
					else:readout.damage=!readout.damage
					record.set_value("hud","bars",readout.bars)
					record.set_value("hud","damage",readout.damage)
					record.save("user://stats.cfg")
					return
				if i==5:
					if state=="pause":slot.save_run(self)
					else:
						screen("bag")
						gear.pack.tree=true
						gear.pack.from_menu=true
					return
				if state=="upgrade":
					if i==0:power+=1
					if i==1:speed*=1.2
					hp=gear.growth.life() if i==2 else mini(gear.growth.life(),hp+20)
					wave+=1
					spawn()
					screen("play")
				elif i==0:
					if state!="pause":
						if state=="dead" and dungeon.index>=0:
							net.leave(self)
							return
						if state=="menu":
							if net.trail.zone>=0:net.trail.leave(self)
							shift.go(self,shift.FREE)
							net.running=-1
							net.resume=0
						hp=gear.growth.life()
						city.reset()
						if dungeon.index>=0:dungeon.switch(self,-1)
						dungeon.arrival=Vector2.ZERO
						wave=1
						kills=0
						speed=6.
						power=1
						spawn()
					screen("play")
				elif i==1 and Engine.has_singleton("AndroidRuntime"):
					var bridge=Engine.get_singleton("JavaClassWrapper").wrap("com.levymtmr.shooter.Updater")
					if bridge:bridge.launch(Engine.get_singleton("AndroidRuntime").getActivity(),lang.english)
				elif i==2:
					eco=!eco
					detail.update(self,actors[0].p,1.)
					impacts.eco=eco
					lighting.quality(eco)
					get_viewport().scaling_3d_scale=.6 if eco else .75
			return
		if p.y<95 and p.x>size.x-185:
			screen("pause")
			return
		for i in cd.size():
			if dungeon.index>=0 and p.distance_to(center(i))<49:
				action(i)
				return
		var side=int(p.x>size.x*.5)
		if sticks[side]<0:
			sticks[side]=e.index
			origin[side]=p
	else:
		var i=sticks.find(e.index)
		if i<0:return
		if e is InputEventScreenTouch:
			sticks[i]=-1
			axis[i]=Vector2.ZERO
		else:axis[i]=to_world(((p-origin[i])/80.).limit_length())
func label(p,t,n=20,c=Color.WHITE):
	hud.draw_string(ThemeDB.fallback_font,p+Vector2(-300,n*.34),lang.localize(t),HORIZONTAL_ALIGNMENT_CENTER,600,n,c)
func paint():
	var mid=size*.5
	if state=="play" and net.trail.zone>=0:
		net.trail.paint(self)
		return
	if state=="services":
		net.paint(self)
		return
	if state=="map":
		hud.draw_rect(Rect2(Vector2.ZERO,size),Color("030a16f5"))
		draw_map()
		label(Vector2(mid.x,39),"DISTRITO  07" if dungeon.index<0 else levels.title(self),28,C)
		label(Vector2(mid.x,size.y-40),"NORTE ↑     /     Você • branco     /     Toque ou B para fechar",19)
		return
	if state=="bag":
		gear.pack.paint(self)
		return
	if state=="shop":
		gear.paint(self)
		return
	if state=="play" and (shift.indoors() or shift.modal()):
		shift.paint(self)
		return
	if !eco and dungeon.index<0:
		for i in 82:
			var p=Vector2(fmod(i*131.+clock*64,size.x),fmod(i*79.+clock*410,size.y))
			hud.draw_line(p,p+Vector2(3,17),Color(.6,.85,1,.25),1.4)
	if state in ["menu","pause","dead"]:
		menu()
		return
	if state!="play":
		hud.draw_rect(Rect2(Vector2.ZERO,size),Color(.01,.025,.07,.7))
		hud.draw_rect(Rect2(mid-Vector2(450,163),Vector2(900,326)),Color("091226ee"))
		hud.draw_line(mid+Vector2(-450,-163),mid+Vector2(450,-163),C,3)
		if dungeon.index>=0 and state in ["pause","upgrade"]:
			hud.draw_rect(dungeon.back(mid),Y)
			label(dungeon.back(mid).get_center(),"VOLTAR À CIDADE",19,D)
		label(mid-Vector2(0,125),"DISTRITO  07    /    RECORDE  %03d"%record.get_value("stats","best",0)+"     •     V "+ProjectSettings.get_setting("application/config/version"),17,C)
		if net.running>=0 and !(net.accepted & (1<<net.running)):
			var paid=("Paid  •  Return or keep fighting" if lang.english else "Pago  •  Volte ou continue lutando")
			label(mid-Vector2(0,60),paid+"   +%d CR"%net.PAY[net.running],25,Y)
		else:label(mid-Vector2(0,60),"ESCOLHA UM MOD",64)
		label(mid+Vector2(0,18),"ONDA  %02d     /     %d ABATES"%[wave,kills],19,Y)
		for i in options().size():
			hud.draw_rect(tile(i),C if !i else Color("243553"))
			label(tile(i).get_center(),options()[i],19,D if !i else C)
		hud.draw_rect(Rect2(mid+Vector2(-152,178),Vector2(304,58)),Color("142339"))
		label(mid+Vector2(0,207),["MÚSICA + EFEITOS","SÓ EFEITOS","SEM SOM"][mixer.mode],18,C)
		if state=="upgrade" and loot.total>0:
			label(mid+Vector2(0,-22),"SAQUE  ×%d  •  %s"%[loot.total,loot.last],16,Y)
		pad.paint(self)
		return
	for enemy in actors:
		if enemy.hp<=0 or enemy==actors[0]:continue
		if !wings.known(enemy.p) and enemy.p.distance_to(actors[0].p)>12.:continue
		readout.bar(self,enemy)
		var point=cam.unproject_position(at(enemy.p,.8))
		var safe=mid-Vector2(54,88)
		var gap=point-mid
		var ratio=maxf(abs(gap.x)/safe.x,abs(gap.y)/safe.y)
		if ratio>1.:
			var tip=mid+gap/ratio
			var unit=gap.normalized()
			hud.draw_colored_polygon(PackedVector2Array([tip,tip-unit*13+unit.orthogonal()*6,tip-unit*13-unit.orthogonal()*6]),R)
	readout.draw(self)
	for panel in [Rect2(52,10,246,65),Rect2(mid.x-124,10,248,54),Rect2(size.x-187,10,162,54)]:
		glass.panel(hud,panel)
	if dungeon.index<0:
		label(Vector2(175,42),"CR   %06d"%gear.credits,22,C)
	else:
		if gear.model>=3:
			hud.draw_rect(Rect2(52,68,246,22),D)
			label(Vector2(175,78),gear.title(gear.equipped[0]),15,Y)
		label(Vector2(175,38),"HP %03d    /    %02d CAR"%[maxi(hp,0),ammo],22,C)
		hud.draw_rect(Rect2(72,56,210,6),D)
		hud.draw_rect(Rect2(72,56,hp*210./gear.growth.life(),6),glass.CYAN)
	var district="DISTRITO  07" if abs(actors[0].p.x)<51. else frontier.NAMES[int(actors[0].p.x>0)]
	label(Vector2(mid.x,42),district if dungeon.index<0 else "ONDA  %02d    •    %03d"%[wave,kills],22)
	draw_map()
	gear.overlay(self)
	label(Vector2(size.x-106,42),"II   PAUSA")
	if shift.active():shift.paint(self)
	net.overlay(self)
	if dungeon.index<0:
		if !pad.active:glass.stick(hud,origin[0] if sticks[0]>=0 else Vector2(176,size.y-150),axis[0].rotated(YAW)*70)
		return
	pad.paint(self)
	if frontier.fade>0.:hud.draw_rect(Rect2(Vector2.ZERO,size),Color(.01,.025,.045,frontier.fade))
	if pad.active:return
	for i in 2:
		var p=origin[i] if sticks[i]>=0 else Vector2(176 if !i else size.x-165,size.y-150)
		glass.stick(hud,p,axis[i].rotated(YAW)*70)
	for i in cd.size():
		var p=center(i)
		glass.control(hud,p,1.-cd[i]/maxf(.1,times[i]),i==0 and high)
		label(p,buttons[i] if !cd[i] else "%.1f"%cd[i],17)
func _exit_tree():
	gear.flush()
func _notification(what):
	if what==NOTIFICATION_APPLICATION_PAUSED:gear.flush()
	if what==NOTIFICATION_APPLICATION_PAUSED and state=="play":screen("pause")

func draw_map():
	if dungeon.index<0:city.paint(self)
	dungeon.paint(self)
	loot.paint(self)
	var dot=map_center+actors[0].p*map_scale()
	hud.draw_circle(dot,6.,D)
	hud.draw_circle(dot,4.5,Color.WHITE)
	hud.draw_line(dot,dot+aim*12.,Color.WHITE,2.)
