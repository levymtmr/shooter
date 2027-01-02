extends RefCounted
# One isolated turntable per world. Meshes and materials stay shared with gameplay.
var view
var cam
var model
var copies={}
var last=[]
var installed=[]
var angle=-1.03
var pointer=-1
var trial=-1
var current=-1
var dirty=true

func setup(w):
	view=SubViewport.new()
	view.size=Vector2i(540,612)
	view.own_world_3d=true
	view.transparent_bg=true
	view.render_target_update_mode=SubViewport.UPDATE_DISABLED
	w.add_child(view)
	cam=Camera3D.new()
	cam.position=Vector3(0,1.45,5)
	cam.projection=Camera3D.PROJECTION_ORTHOGONAL
	view.add_child(cam)
	cam.look_at(Vector3(0,.98,0))
	var env=Environment.new()
	env.background_mode=Environment.BG_COLOR
	env.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color=Color("b5cce6")
	env.ambient_light_energy=.54
	cam.environment=env
	for lamp in [[Vector3(3,4,4),Color("fff1db"),1.55],[Vector3(-2,2,-2),Color("5deaff"),2.3],[Vector3(-3,1,2),Color("93b8ff"),1.]]:
		var light=DirectionalLight3D.new()
		light.light_color=lamp[1]
		light.light_energy=lamp[2]
		view.add_child(light)
		light.look_at(-lamp[0])
	var actor=w.actors[0]
	model=Node3D.new()
	view.add_child(model)
	# Only copy the four articulated branches, never gameplay scripts or effects.
	for i in [0,1,2]:
		var part=actor.parts[i]
		clone_branch(part,model)
		copies[part].transform=Transform3D.IDENTITY
		if i:copies[part].position=Vector3(.066 if i==1 else -.066,0.,-.113 if i==1 else .113)
	preload("res://motion.gd").fit([copies[actor.parts[0]],copies[actor.parts[1]],copies[actor.parts[2]]])
	if actor.parts[0].skin:
		var bones=preload("res://puppet.gd").new()
		model.add_child(bones)
		bones.attach(copies[actor.parts[0]])
	var gun=copies[actor.parts[3]]
	gun.transform=Transform3D(Basis.from_scale(Vector3(.76,.69,.69)),Vector3(.11,.49,.007))

func clone_branch(src,parent):
	var node=MeshInstance3D.new()
	node.mesh=src.mesh
	node.material_override=src.material_override
	node.transform=src.transform
	parent.add_child(node)
	copies[src]=node
	for child in src.get_children():
		if child is MeshInstance3D:clone_branch(child,node)

func compare(g,cursor):
	var id=g.item_at(cursor)
	current=-1 if current==id else id

func reset():
	current=-1
	trial=-1
	pointer=-1
	angle=-1.03
	dirty=true

func rotate(amount):
	angle=wrapf(angle+amount,-PI,PI)
	dirty=true

func refresh(w):
	var g=w.gear
	var shop=w.state=="shop"
	if shop:
		trial=g.item_at(w.pad.cursor)
		if current!=trial:current=-1
		elif current>=0:trial=-1
	elif trial!=g.pack.selected or g.wearing(trial) or trial not in g.pack.layout:trial=-1
	var slots=g.slots()
	var mods=[]
	for id in [6,7,8]:
		if id in g.owned or trial==id:mods.append(id)
	if trial>=0 and trial not in [6,7,8]:
		var slot=g.slot_of(trial)
		if slot==6 and slots[6]>=0 and slots[8]<0:slot=8
		slots[slot]=trial
	if !dirty and last==slots and installed==mods:return
	installed=mods
	if view==null:setup(w)
	last=slots
	dirty=false
	model.rotation.y=angle
	w.forge.dress(w,slots,mods,copies)
	var gun=g.weapon_model(slots[0])
	copies[w.arsenal.drum].visible=gun==4
	copies[w.arsenal.drum].position=Vector3.ZERO
	for i in 4:
		copies[w.arsenal.weapons[i]].visible=gun==3+i
		copies[w.arsenal.moving[i]].visible=gun==3+i
		copies[w.arsenal.moving[i]].position=[Vector3(1.86,1.,.35),Vector3(2.13,1.19,.35),Vector3(1.39,1.32,.61),Vector3(1.81,1.28,.35)][i]
	for i in w.outfit.pieces.size():
		var id=slots[i+2]
		for tier in 4:
			for piece in w.outfit.pieces[i][tier]:
				copies[piece].visible=id>=0 and g.Relic.tier(id)==tier
	# Fit long barrels at every angle without moving the actor in the live world.
	var left=-.65
	var right=.65
	for node in copies.values():
		if !node.visible or !node.mesh:continue
		var bounds=node.global_transform*node.get_aabb()
		left=minf(left,bounds.position.x)
		right=maxf(right,bounds.end.x)
	cam.size=maxf(2.28,(right-left+.16)*view.size.y/view.size.x)
	cam.position.x=(left+right)*.5
	view.render_target_update_mode=SubViewport.UPDATE_ONCE
