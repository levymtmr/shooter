extends RefCounted

const TITLES=["FÁBRICA","LAB. ABANDONADO","ESGOTOS"]
const COLORS=[Color("ff782a"),Color("58dfff"),Color("93ff56")]
const ROLES=["smelter","warden","stalker"]
const UNITS=[5,8,11,14]
var kind=-1
var walls=[]
var clues=[]
var towers=[]
var crates=[]
var gear=[]
var packs=[]
var props=[]
var plates=[]
var pulses=[]
var extra=[]
var active=0
var original
var deck
var tinted

func machinery(k,t):
	if !k.models.has("works"+str(t)):
		match t:
			0: # Refractory crucible with a glowing core and hoist brackets.
				for i in 4:
					k.part(0,.3+i*.49,0,1.82,.44,1.82,k.STEEL if i%2 else k.BLACK,1)
					k.part(0,.52+i*.49,0,1.68,.07,1.68,k.GOLD,1)
				k.part(0,2.,0,1.87,.16,1.87,k.BLACK,1)
				k.part(0,2.08,0,1.36,.06,1.36,k.GOLD,1)
				k.part(0,2.13,0,1.07,.04,1.07,k.BLACK,1)
				k.part(0,2.16,0,.61,.028,.61,Color("a14a25"),1)
				for j in 4:k.part(0,2.187,j*.151-.226,.73,.041,.067,k.STEEL)
				for s in [-1,1]:
					k.part(.89*s,1.16,0,.24,2.29,.38,Color("b05222"))
					k.part(.89*s,1.98,0,.35,.35,.52,k.STEEL,1,2)
			1: # Cryogenic capsule, cracked screen and status console.
				for y in [.24,2.17]:
					k.part(0,y,0,1.88,.47,1.88,Color("dae8ed"),1)
					k.part(0,y+.24,0,1.45,.07,1.45,k.ICE,1)
				k.part(0,1.19,0,1.47,1.5,1.47,Color("227684"),1)
				for i in 8:
					var v=Vector2.from_angle(i*TAU/8)*.76
					k.part(v.x,1.21,v.y,.095,1.54,.095,k.ICE if i%2 else k.BLACK)
				k.part(0,2.47,0,1.25,.13,1.25,k.BLACK,1)
				for s in [-1,1]:
					k.part(0,2.55,0,.19 if s<0 else .84,.04,.84 if s<0 else .19,k.ICE)
				k.part(0,1.,.86,1.13,.83,.26,k.BLACK)
				for i in 4:k.part(-.15,1.26-i*.14,1.01,.65-i*.08,.05,.035,k.PINK if i==1 else k.ICE)
				k.segment(Vector3(-.49,1.41,1.04),Vector3(.1,.89,1.04),.04,k.STEEL)
			2: # Oxidised pumping station with return pipes and a valve wheel.
				k.part(0,.32,0,2,.65,2,k.BLACK)
				for s in [-1,1]:
					k.part(.48*s,1.26,0,.73,1.87,.73,Color("426545"),1)
					for y in [.76,1.87,2.17]:k.part(.48*s,y,0,.86,.12,.86,k.STEEL,1)
					k.part(.48*s,1.44,.43,.14,1.24,.13,Color("95ff45"))
				k.part(0,2.1,0,1.4,.49,.49,Color("995431"),1,1)
				for i in 12:
					var a=Vector2.from_angle(i*TAU/12)*.61
					var b=Vector2.from_angle((i+1)*TAU/12)*.61
					k.segment(Vector3(a.x,2.48,a.y),Vector3(b.x,2.48,b.y),.12,Color("cf5224"))
				k.part(0,2.46,0,1.19,.1,.1,k.STEEL)
				k.part(0,2.46,0,.1,.1,1.19,k.STEEL)
		for s in [-1,1]:
			for z in [-1,1]:
				k.part(.83*s,.13,.83*z,.33,.26,.33,k.BLACK,k.BEVEL)
				k.part(.83*s,.28,.83*z,.14,.075,.14,k.EDGE,1)
	towers.append(k.bake("works"+str(t)))
	if !k.models.has("cargo"+str(t)):
		match t:
			0:
				k.part(0,.37,0,2,.74,2,k.BLACK,k.BEVEL)
				for j in 7:
					k.part(0,.8,-.84+j*.28,1.88,.25,.22,Color("b5612d") if j%3 else k.GOLD,1,1)
			1:
				k.part(0,.41,0,2,.82,1.92,Color("b6d1df"),k.BEVEL)
				k.part(0,.83,0,1.8,.09,1.72,k.BLACK)
				for j in 4:
					k.part(j*.36-.56,.95,0,.25,.25,1.32,k.ICE if j==1 else Color("346b92"),1,2)
			2:
				for x in [-.48,.48]:
					for z in [-.48,.48]:
						k.part(x,.45,z,.92,.9,.92,Color("735321"),1)
						for h in [.18,.81]:k.part(x,h,z,.96,.09,.96,k.BLACK,1)
						k.part(x,.92,z,.73,.04,.73,Color("95ff45"),1)
		if t<2:k.trim_case(0,0,2,.74 if t==0 else .82,1.98,[k.GOLD,k.ICE][t])
	crates.append(k.bake("cargo"+str(t)))

func bulkhead(k,t):
	# Reversible wall panels keep access to the passage clear on either side.
	if !k.models.has("bulkhead"+str(t)):
		k.part(0,.76,0,4,1.52,.36,k.BLACK)
		k.part(0,1.53,0,4,.09,.58,k.EDGE)
		match t:
			0:
				for i in 6:
					var x=-1.65+i*.66
					k.part(x,.78,0,.57,1.29,.47,Color("864433"))
					k.part(x,.63,0,.43,.51,.54,k.BLACK)
					k.part(x,1.15,0,.46,.08,.55,k.GOLD)
				for i in 3:k.part(0,.42+i*.18,0,4,.07,.61,k.STEEL)
			1:
				for s in [-1,1]:
					k.part(s*1.45,.8,0,1.,1.36,.54,Color("c8e3e8"),k.BEVEL)
					k.part(s*.89,.81,0,.09,1.42,.57,k.ICE)
				k.part(0,.88,0,1.54,.95,.5,Color("1b3947"))
				for j in 5:
					k.part(-.23,.69+j*.12,0,.81-j*.12,.047,.52,k.ICE if j!=2 else k.PINK)
				k.part(.47,1.,0,.24,.24,.56,Color.WHITE)
			2:
				for i in 3:
					k.part(0,.39+i*.42,0,4,.37,.37,Color("6e5626"),1,1)
					for s in [-1,1]:k.part(1.56*s,.39+i*.42,0,.16,.47,.47,k.STEEL,1,1)
				k.part(0,.85,0,.69,.69,.55,Color("af4d23"),1,2)
				k.part(0,.85,0,.38,.38,.61,k.BLACK,1,2)
				k.part(0,1.59,0,1.53,.064,.095,Color("95ff45"))
	walls.append(k.bake("bulkhead"+str(t)))

func specialist(k,t):
	for s in [-1,1]:
		match t:
			0:
				k.part(-.34,1.42,s*.43,.6,.37,.36,Color("b75725"))
				for j in 3:k.part(-.33+j*.14,1.62,s*.43,.055,.05,.3,k.GOLD)
			1:
				k.part(-.33,1.31,s*.4,.44,.57,.22,Color("dbe7e8"))
				k.part(-.38,1.7,s*.4,.09,.43,.09,k.ICE)
			2:
				k.part(-.43,1.17,s*.2,.31,.81,.31,Color("5f8633"),1)
				k.part(-.43,1.56,s*.2,.33,.11,.33,Color("95ff45"),1)
	gear.append(k.bake("specialist"+str(t)))

func hazard(k,t):
	var c=[k.GOLD,k.ICE,Color("95ff45")][t]
	if !k.models.has("warning"+str(t)):
		if t==1:
			for s in [-1,1]:
				k.part(0,.15,s*.42,4.8,.05,.07,c)
				k.part(s*2.31,.18,0,.17,.17,1.03,k.BLACK)
		else:
			var radius=1.13 if !t else 1.72
			for j in 20:
				var v=Vector2.from_angle(j*TAU/20)*radius
				k.part(v.x,.14,v.y,.22,.09,.22,c)
	plates.append(k.bake("warning"+str(t)))
	if !k.models.has("pulse_sector"+str(t)):
		match t:
			0:
				for j in 7:
					var v=Vector2.from_angle(j*TAU/7)*.59
					var h=.72+.38*(j%3)
					k.part(v.x,.21,v.y,.38,.31,.38,Color("ea4021"),2)
					k.part(v.x,h*.5,v.y,.29,h,.29,k.GOLD,2)
					k.part(v.x*.82,h,v.y*.82,.098,.35,.098,k.GOLD,2)
				k.part(0,.86,0,.42,1.71,.42,Color.WHITE,2)
			1:
				for j in 4:k.part(0,.25+j*.34,0,4.8,.055,.065,k.PINK if j%2 else k.ICE)
			2:
				k.part(0,.13,0,3.4,.045,3.4,Color("466721"),1)
				for j in 12:
					var v=Vector2.from_angle(j*TAU/12)*(.66 if j%2 else 1.34)
					k.part(v.x,.21,v.y,.25,.25,.25,c,2)
	pulses.append(k.bake("pulse_sector"+str(t)))

var metropolis
func setup(w,k):
	metropolis=k.metropolis
	original=w.levels.hazards[0].mesh
	tinted=k.material.duplicate()
	deck=k.material.duplicate()
	deck.set_shader_parameter("deck",true)
	var maps={}
	w.lighting.library.add_floor_maps(maps)
	for key in maps:deck.set_shader_parameter(key,maps[key])
	for t in 3:
		bulkhead(k,t)
		machinery(k,t)
		specialist(k,t)
		hazard(k,t)
	for door in w.wings.doors:
		if clues.is_empty():
			for s in [-1,1]:k.part(s*.19,1.63,0,.11,.07,.49,k.GOLD)
		var clue=k.finish(door,"sector_clue")
		clues.append(clue)
	for i in UNITS:
		var n=MeshInstance3D.new()
		w.actors[i].parts[0].add_child(n)
		packs.append(n)
	for s in [-1,1]:
		for z in [-1,1]:
			for p in [Vector3(s*10.5,3.24,z*4.85),Vector3(s*5.,1.36,z*11.94)]:
				var n=MeshInstance3D.new()
				n.position=p
				w.add_child(n)
				props.append(n)
	for i in 8:
		if i>=4:
			var n=MeshInstance3D.new()
			w.add_child(n)
			w.levels.hazards.append(n)
			w.levels.fired.append(false)
		var flash=MeshInstance3D.new()
		flash.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		w.add_child(flash)
		extra.append(flash)

func select_room(w,id):
	w.lighting.switch_floor(id>=0)
	kind=((w.wave-1)%5+int((w.wave-1)/5)+w.dungeon.index)%3 if id in [0,1] else -1
	if id>=2:kind=id-2
	if w.dungeon.index==2:kind=2
	w.lighting.apply_zone(kind)
	w.lighting.floor_mat.set_shader_parameter("sector",kind)
	var profile=["factory","lab","sewer"][kind] if kind>=0 else "district"
	for mat in [tinted,deck]:w.lighting.library.apply_finish(mat,profile)
	for n in props:n.material_override=tinted
	for n in w.detail.works:n.material_override=tinted
	for n in w.layout.batches.values():
		if n.material_override==w.lighting.library.cache.alloy or n.material_override==tinted:n.material_override=tinted
	tinted.set_shader_parameter("sector",kind)
	deck.set_shader_parameter("sector",kind)
	for i in w.dungeon.rooms.size():
		w.dungeon.rooms[i].shell.material_override=tinted if i==id and kind>=0 else null
	for n in props:
		n.visible=kind>=0
		n.rotation.y=0.
		if kind>=0:n.mesh=towers[kind]
	if w.dungeon.index!=2:metropolis.machines(self)
	if id>=0:
		var mounts=w.dungeon.rooms[id].mounts
		for i in props.size():
			props[i].visible=i<mounts.size()
			if props[i].visible:props[i].transform=mounts[i]
	for n in packs:
		n.visible=id in [0,1]
		if kind>=0:n.mesh=gear[kind]
	for n in extra:n.hide()
	for i in w.levels.SITES.size():
		w.levels.hazards[i].transform=Transform3D(Basis.IDENTITY,w.xyz(w.levels.SITES[i],.08))
	for n in w.levels.hazards:n.mesh=plates[kind] if kind>=0 else original
	if kind<0:return
	for n in extra:n.mesh=pulses[kind]
	if id>=2:
		active=w.levels.SITES.size()
		for i in active:extra[i].transform=w.levels.hazards[i].transform
		return
	for suffix in ["","-1","1"]:w.wings.batches["rim"+suffix].mesh=walls[kind]
	for door in w.wings.doors:
		door.mesh=walls[kind]
		door.material_override=tinted
	var industrial=w.dungeon.index!=2
	w.wings.batches.tower.mesh=props[0].mesh if industrial else towers[kind]
	w.wings.batches.case.mesh=crates[kind]
	for n in w.wings.root.get_children():
		if n is MultiMeshInstance3D:
			n.material_override=deck if n.multimesh.use_custom_data else tinted
			if industrial and n.multimesh==w.wings.batches.tower:n.material_override=null

func layout(w):
	var l=w.levels
	var locations=l.SITES.duplicate()
	if w.wings.modern:
		for s in [-1,1]:
			for x in [28,52]:
				var best=INF
				var pos=Vector2.ZERO
				for q in w.wings.tiles:
					var tile=w.wings.tiles[q]
					if tile[1] or tile[0]!="bridge" or q.x*s<0:continue
					var v=Vector2(q)*4
					if v.distance_to(Vector2(s*x,0))<best and !locations.has(v):
						pos=v
						best=v.distance_to(Vector2(s*x,0))
				if best<INF:locations.append(pos)
	for i in locations.size():
		var n=l.hazards[i]
		n.transform=Transform3D(Basis.IDENTITY,w.at(locations[i],.02))
		var vertical=i>=4 and !w.wings.tiles.has(Vector2i(locations[i]/4)+Vector2i.RIGHT)
		n.rotation.y=PI*.5 if vertical else 0.
		extra[i].transform=n.transform
	active=locations.size()

func tick(w,p):
	var l=w.levels
	for i in active:
		var period=4.6 if w.encounter.kind<0 else 4.5-.35*w.encounter.phase(w)
		var phase=fposmod(w.dungeon.elapsed+i*period/4.,period)
		var live=phase>period-[.54,.38,1.46][kind]
		var n=l.hazards[i]
		n.visible=phase>period-[1.75,1.6,2.52][kind]
		n.scale.y=1.+.19*sin(phase*24.)
		var flash=extra[i]
		flash.visible=live
		if !live:
			l.fired[i]=false
			continue
		flash.scale.y=1.+.22*sin(phase*31.)
		if kind==0:flash.rotation.y=phase*3.7
		var delta=p-Vector2(n.position.x,n.position.z)
		var inside=delta.length_squared()<(2.96 if kind==2 else 1.44)
		if kind==1:
			var local=delta.rotated(n.rotation.y)
			inside=abs(local.x)<2.4 and abs(local.y)<.46
		if inside and !l.fired[i] and w.cd[1]<w.times[1]-.19:
			l.fired[i]=true
			w.hp-=w.gear.incoming*(1 if kind==2 else 2)
			w.impacts.burst(w.at(p,.55),Vector3.UP,14,w.impacts.BLUE if kind==1 else w.impacts.HOT)
			w.mixer.cue("blast",-14.,[.85,1.52,.63][kind])
