extends RefCounted
var selected=0
var headers=[]
var note=""
func scan(w):
	headers.clear()
	for i in 3:
		var cfg=ConfigFile.new()
		var data={}
		if cfg.load(file_path(w,i))==OK:data=cfg.get_value("run","snapshot",{})
		headers.append(data)
func file_path(w,i):
	return w.gear.path+".run"+("" if i==0 else str(i+1))

var confirm=""
const PLAYER=["hp","wave","power","speed","kills","ammo","cd","aim","dash","high","fire"]
const BAG=["credits","equipped","owned","counts"]
const ROOM=["arrival","base_speed","base_power","elapsed"]
const LOOT=["opened","kills","total","last","legendary"]

func capture(obj,keys):
	var values={}
	for key in keys:values[key]=obj.get(key)
	return values

func apply(obj,values,keys):
	for key in keys:obj.set(key,values[key])

func path(w):
	return file_path(w,selected)

func save_run(w):
	var d=w.dungeon
	var data={schema=1,north_lots=true,landings=w.net.address.landings,date=Time.get_datetime_string_from_system(false,true),shift=w.shift.snapshot(w),worn=w.gear.worn,seed=w.gear.world_seed,found=w.gear.found,cleared=w.loot.cleared,growth=w.gear.growth.snapshot(),layout=w.gear.pack.layout,zone=d.index,player=capture(w,PLAYER),bag=capture(w.gear,BAG),
		room=capture(d,ROOM),loot=capture(w.loot,LOOT),drop_mask=w.loot.drop_mask,stage=w.city.stage,progress=w.city.progress,
		arena=w.levels.current,duel=capture(w.encounter,w.encounter.STATE),survey=w.wings.snapshot(),expedition=w.dungeon.expedition,bridge=w.skyline.active,actors=[],tanks=[],drops=[],fired=w.levels.fired}
	for a in w.actors:data.actors.append([a.p,a.hp,a.wait,a.stun,a.n.rotation.y])
	for t in w.arsenal.tanks:data.tanks.append(t.hp)
	for drop in w.loot.drops:data.drops.append([drop.id,drop.p,drop.manual,drop.locked])
	var cfg=ConfigFile.new()
	cfg.set_value("run","snapshot",data)
	var file=ProjectSettings.globalize_path(path(w))
	if cfg.save(file+".tmp")!=OK or DirAccess.rename_absolute(file+".tmp",file)!=OK:
		note="Erro ao salvar a partida"
		return
	scan(w)
	note="Partida salva   /   %s   •   %d CR"%[d.NAMES[d.index] if d.index>=0 else "Distrito 07",w.gear.credits]

func load_run(w):
	var cfg=ConfigFile.new()
	if cfg.load(path(w))!=OK:
		note="Nenhuma partida salva"
		return
	var data=cfg.get_value("run","snapshot",{})
	if data.get("schema",0)!=1 or data.actors.size()!=16 or data.zone not in [-1,0,1,2]:
		note="Save incompatível"
		return
	var d=w.dungeon
	var g=w.gear
	d.switch(w,data.zone)
	apply(d,data.room,ROOM)
	apply(g,data.bag,BAG)
	g.worn=data.get("worn",g.Relic.EMPTY.duplicate())
	g.world_seed=data.get("seed",g.world_seed)
	g.found=data.get("found",[])
	w.frontier.generate(w)
	g.growth=preload("res://growth.gd").new()
	g.growth.restore(data.get("growth",[]))
	g.pack.layout=data.get("layout",{})
	g.pack.rebuild(g)
	g.apply(w)
	g.dirty=true
	w.city.reset()
	w.city.stage=data.stage
	w.city.progress=data.progress
	for i in 3:
		var vendor=w.city.vendors[i]
		vendor.visible=data.stage[i]==0 or (data.stage[i]==1 and i!=2)
		if data.stage[i]==1:vendor.position=w.xyz(w.city.ROUTES[i][1])
	w.dungeon.expedition=data.get("expedition",0)
	w.wave=data.player.wave
	var survey=data.get("survey",{})
	w.wings.legacy_wave=survey.get("legacy",w.wave)
	if d.index>=0 and w.wave%5==0:
		w.encounter.saved_room=data.get("arena",2+posmod(d.index+int(w.wave/5)-1,2))
	w.spawn()
	w.wings.restore(survey)
	apply(w,data.player,PLAYER)
	apply(d,data.room,ROOM)
	apply(w.loot,data.loot,LOOT)
	w.loot.drop_mask=data.get("drop_mask",0)
	w.loot.cleared=data.get("cleared",false)
	for i in mini(data.fired.size(),w.levels.fired.size()):w.levels.fired[i]=data.fired[i]
	w.skyline.active=data.bridge
	for i in w.actors.size():
		var a=w.actors[i]
		var entry=data.actors[i]
		a.p=entry[0]
		a.goal=a.p
		a.hp=entry[1]
		a.wait=entry[2]
		a.stun=entry[3]
		a.n.rotation.y=entry[4]
		a.n.position=w.at(a.p)
		a.n.visible=a.hp>0
	for i in data.tanks.size():
		var tank=w.arsenal.tanks[i]
		tank.hp=data.tanks[i]
		tank.n.visible=tank.hp>0
	for i in data.drops.size():
		var drop=w.loot.drops[i]
		drop.manual=data.drops[i].size()>2 and data.drops[i][2]
		drop.locked=drop.manual and data.drops[i][3]
		drop.age=1.
		drop.retry=0.
		drop.id=data.drops[i][0]
		drop.p=data.drops[i][1]
		drop.n.position=w.at(drop.p)
		drop.n.visible=drop.id>=0
	if w.encounter.kind>=0 and w.actors[15].hp>0 and data.has("duel"):
		apply(w.encounter,data.duel,w.encounter.STATE)
		if w.encounter.warning>0. or w.encounter.active>0.:w.encounter.draw(w)
	if w.encounter.kind>=0 and w.actors[15].hp>0:
		w.encounter.rig.restore(w,w.actors[15])
	var previous=data.get("landings",[w.net.Addr.FLAT,w.net.Addr.VEKTOR] if data.get("north_lots",false) else w.net.Addr.OLD)
	d.arrival=city_spawn(w,d.arrival,previous)
	if data.zone<0:
		var player=w.actors[0]
		player.p=city_spawn(w,player.p,previous)
		player.n.position=w.at(player.p)
	w.focus=w.actors[0].p
	w.follow(w.focus,1.)
	w.screen("play")
	w.shift.restore(w,data.get("shift",[0,Vector2.ZERO,0,false]))

# A new lot can cover the saved street position or the return from NEXUS.
func city_spawn(w,point,previous):
	var p=w.net.address.relocate(point,previous)
	for wall in w.dungeon.city_walls:
		if !wall[3].has_point(p):continue
		var origin=Vector2i(p.round())
		for radius in range(1,13):
			for offset in range(-radius,radius+1):
				for delta in [Vector2i(offset,radius),Vector2i(offset,-radius),Vector2i(radius,offset),Vector2i(-radius,offset)]:
					var cell=origin+delta
					var grid=w.dungeon.city_grid
					if grid.is_in_boundsv(cell) and !grid.is_point_solid(cell):return Vector2(cell)
		return w.net.FLAT
	return p

func new_game(w):
	var old_path=w.gear.path
	w.gear=preload("res://gear.gd").new()
	w.gear.path=old_path
	w.frontier.generate(w)
	w.gear.dirty=true
	w.gear.apply(w)
	w.dungeon.switch(w,-1)
	w.city.reset()
	w.dungeon.arrival=Vector2.ZERO
	w.kills=0
	w.power=1
	w.speed=6.
	w.fire=0.
	w.high=false
	w.aim=Vector2.RIGHT
	w.spawn()
	w.shift.start(w)
