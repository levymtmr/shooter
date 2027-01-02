extends RefCounted
# Shared meshes for three factions and two ranks. No per-shot node allocation.
const SPARKS=[Color(4.,1.32,.12),Color(.31,2.86,4.),Color(1.43,3.6,.21)]
const PAINT=[Color("c65120"),Color("bfdcea"),Color("50712e")]
var shells=[]
var weapons=[]
var vanes=[]
var bolts=[]
var materials=[]
var charges=[]
var bursts=[]

func setup(w,k):
	for t in 3:
		var c=[k.GOLD,k.ICE,Color("95ff45")][t]
		bolts.append(w.ordnance.bullet(true,t))
		k.part(0,0,0,.24,.24,.24,c,2)
		charges.append(k.bake("charge_squad"+str(t)))
		for j in 18:
			var v=Vector2.from_angle(TAU*j/18)
			k.part(v.x,.06,v.y,.18,.095,.18,c,2)
		bursts.append(k.bake("burst_squad"+str(t)))
		var mat=k.suit.duplicate()
		mat.set_shader_parameter("squad_paint",PAINT[t])
		materials.append(mat)
		for elite in [false,true]:
			var key=str(t)+str(elite)
			if !k.models.has("troop"+key):suit(w,k,t,c,elite)
			shells.append(k.bake("troop"+key))
			gun(w,k,t,c,elite)
			weapons.append(k.bake("troop_gun"+key))
			mechanism(k,t,c,elite)
			vanes.append(k.bake("troop_rig"+key))
	for j in range(1,15):
		var a=w.actors[j]
		for key in ["shell","rig"]:
			var n=MeshInstance3D.new()
			n.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			n.material_override=k.suit
			a.parts[0].add_child(n)
			a[key]=n
		if j in w.sector.UNITS:
			a.effect=MeshInstance3D.new()
			w.add_child(a.effect)
			a.effect.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			a.effect.hide()
		a.elite=false
		a.flare=false
		a.seed_angle=j*1.77

func suit(w,k,t,c,elite):
	var p=k.pilot
	var paint=PAINT[t]
	var trim=k.EDGE if !elite else k.GOLD
	p.head=true
	p.pad(Vector3(.053,1.897,0),Vector3(.51,.217,.51),paint,Basis.IDENTITY,20)
	for s in [-1,1]:
		var z=.213*s
		w.detail.collar(k,Vector3(.034,1.759,z),Vector3.BACK,.115,.116,k.BLACK,16)
		w.detail.collar(k,Vector3(.034,1.759,.283*s),Vector3.BACK,.066,.035,trim,16)
		match t:
			0:
				p.pad(Vector3(.33,1.725,s*.115),Vector3(.132,.335,.217),k.BLACK)
				for j in 4:k.part(.399,1.635+j*.054,s*.106,.032,.017,.145,c if j==3 else k.EDGE)
			1:
				p.pad(Vector3(.295,1.77,s*.09),Vector3(.18,.205,.282),Color("12304e"))
				p.pad(Vector3(.382,1.79,s*.09),Vector3(.039,.033,.224),c)
				p.sleeve(Vector3(-.105,1.81,z),Vector3(-.246,2.08,z),.052,.017,paint)
			2:
				var point=Vector3(.321,1.672,s*.147)
				w.detail.collar(k,point,Vector3.RIGHT,.113,.166,k.BLACK)
				for j in 3:w.detail.collar(k,point+Vector3.RIGHT*(.029+j*.04),Vector3.RIGHT,.102-j*.013,.026,c if j==2 else k.EDGE,16)
				p.sleeve(point,Vector3(.021,1.51,.245*s),.056,.04,k.BLACK)
	p.head=false
	for s in [-1,1]:
		for j in (4 if elite else 2):
			var pos=Vector3(-.015,1.518-j*.071,s*(.476+.031*j))
			p.pad(pos,Vector3(.492,.14,.243),paint if j%2==0 else k.EDGE,Basis(Vector3.RIGHT,s*.4),16)
			p.sleeve(pos+Vector3(.046,.049,.104*s),pos+Vector3(.212,.04,.082*s),.021,.021,c)
		p.sleeve(Vector3(.149,1.54,.255*s),Vector3(.281,1.166,.131*s),.046,.05,k.BLACK)
		for j in 3:
			p.pad(Vector3(.247,1.391-j*.092,s*.114),Vector3(.103,.111,.21),paint,Basis(Vector3.RIGHT,s*.26))
	if elite:
		w.detail.collar(k,Vector3(.318,1.38,0),Vector3.RIGHT,.126,.087,k.BLACK)
		w.detail.collar(k,Vector3(.368,1.38,0),Vector3.RIGHT,.079,.029,c)
		for s in [-1,1]:
			p.sleeve(Vector3(-.22,1.38,.31*s),Vector3(-.48,1.84,.59*s),.128,.062,paint)

func gun(w,k,t,c,elite):
	var p=k.pilot
	p.pad(Vector3(.457,1.228,.35),Vector3(.64,.207,.18),k.BLACK)
	k.part(.803,1.189,.35,.59,.264,.212,PAINT[t],k.BEVEL)
	k.part(.72,.996,.35,.16,.25,.16,k.BLACK,k.BEVEL)
	k.part(.819,1.34,.35,.57,.042,.127,k.EDGE)
	var size=1.19 if elite else 1.
	match t:
		0:
			for s in [-1,1]:
				var z=.35+.103*s
				p.sleeve(Vector3(.97,1.19,z),Vector3(1.93,1.19,z),.118*size,.083*size,k.BLACK)
				for j in 6:w.detail.collar(k,Vector3(1.1+j*.145,1.19,z),Vector3.RIGHT,(.125-j*.006)*size,.057,c if j==4 else k.EDGE,12)
		1:
			p.sleeve(Vector3(.91,1.19,.35),Vector3(2.,1.19,.35),.093,.036,c)
			for s in [-1,1]:
				p.sleeve(Vector3(1.,1.19+.105*s,.35),Vector3(1.97,1.19+.062*s,.35),.083*size,.044,k.EDGE)
			p.sleeve(Vector3(.64,1.436,.35),Vector3(1.09,1.436,.35),.083,.062,k.BLACK)
			w.detail.collar(k,Vector3(1.09,1.436,.35),Vector3.RIGHT,.049,.029,c,16)
		2:
			p.sleeve(Vector3(1.,1.19,.35),Vector3(1.87,1.19,.35),.14,.089,PAINT[t])
			for j in 5:w.detail.collar(k,Vector3(1.3+j*.14,1.19,.35),Vector3.RIGHT,.158*size,.055,k.BLACK if j%2 else c,16)
			p.sleeve(Vector3(1.12,.87,.35),Vector3(1.12,1.18,.35),.107,.105,k.EDGE)

func mechanism(k,t,c,elite):
	var p=k.pilot
	for s in [-1,1]:
		var z=.31*s
		match t:
			0:
				for j in 4:
					p.pad(Vector3(-.345,1.325+j*.114,z),Vector3(.34,.094,.21),k.EDGE)
					k.part(-.505,1.358+j*.114,z,.05,.047,.159,c)
				if elite:p.sleeve(Vector3(-.32,1.53,z),Vector3(-.45,2.04,.52*s),.094,.073,k.BLACK)
			1:
				for j in (4 if elite else 2):
					var tip=Vector3(-.38,1.62+.134*j,s*(.64-.051*j))
					p.sleeve(Vector3(-.18,1.37,z),tip,.079,.033,k.EDGE)
					p.pad(tip,Vector3(.104,.128,.121),c)
			2:
				p.sleeve(Vector3(-.45,1.04,z),Vector3(-.44,1.68,z),.126,.126,PAINT[t])
				for j in 4:k.part(-.45,1.13+j*.15,z,.27,.043,.27,c if j==2 else k.BLACK,1)
				if elite:
					for j in 3:p.sleeve(Vector3(-.36,1.32+j*.115,z),Vector3(-.59,1.39+j*.196,.74*s),.078,.008,c)

func equip(w,a,i):
	var t=w.sector.kind
	a.elite=i in w.sector.UNITS and w.wave%5!=0
	if a.has("effect"):
		a.effect.hide()
		a.effect.mesh=charges[t]
	a.flare=false
	var id=2*t+int(a.elite)
	a.shell.mesh=shells[id]
	a.rig.mesh=vanes[id]
	a.rig.transform=Transform3D.IDENTITY
	a.shell.visible=a.elite
	a.rig.visible=a.elite
	a.shell.material_override=materials[t]
	a.parts[3].mesh=weapons[id]
	a.parts[3].material_override=materials[t]
	if a.elite:a.hp+=2+int(w.wave/3)

func prepare(w,a,p):
	var t=w.sector.kind
	var m=a.motion
	var near=a.p.distance_squared_to(p)<(144. if w.eco else 324.)
	a.shell.visible=near and a.elite
	a.rig.visible=near and a.elite
	if a.elite:a.effect.hide()
	if !near:
		m.brace=0.
		m.rock=0.
		m.barrel=0.
		return
	var rush=a.elite and a.hp*2<=a.max_hp
	if rush and !a.flare:
		a.flare=true
		w.impacts.burst(w.at(a.p,1.6),Vector3.UP,12,SPARKS[t])
	var load=1.-smoothstep(.02,.42,a.wait) if a.wait>0. and a.mode!="hide" else 0.
	if a.elite and load>.05 and a.stun<=0. and a.p.distance_squared_to(p)<[64.,324.,25.][t]:
		var muzzle=a.parts[3].to_global(Vector3(1.96,1.19,.35))
		var ray=w.at(p,1.)-muzzle
		a.effect.position=muzzle
		if t==1 and ray.length_squared()>.01 and !w.blocked(a.p,p,true):
			var dir=ray.normalized()
			a.effect.position+=ray*.5
			a.effect.basis=Basis.looking_at(dir,Vector3.RIGHT if absf(dir.y)>.98 else Vector3.UP).scaled_local(Vector3(.18*load,.18*load,ray.length()/.24))
		else:a.effect.basis=Basis.from_scale(Vector3.ONE*(.45+load))
		a.effect.show()
	var step=sin(m.phase)*minf(1.,m.stride.length())
	var pulse=sin(m.breath*2.+a.seed_angle)
	var turn=0.
	match t:
		0:
			m.brace=-.09*absf(step)-.13*load
			m.rock=.09*absf(step)-.16*m.kick
			m.barrel=.14*load
			turn=-.27*load+.17*m.kick
		1:
			m.brace=.052*pulse+.064*load
			m.rock=-.07*load
			m.barrel=-.062*load
			turn=.21*pulse+.42*load
		2:
			m.brace=-.14-.094*load
			m.rock=.22+.08*step+.16*load-.2*m.kick
			m.barrel=-.076*load
			turn=.14*pulse-.31*m.kick
	var basis=Basis(Vector3.BACK,turn)
	var pivot=Vector3(-.25,1.31,0)
	var offset=Vector3(-.11,.16,0) if rush else Vector3.ZERO
	a.rig.transform=Transform3D(basis,pivot+offset-basis*pivot)
	if rush:a.rig.scale=Vector3(1.,1.08,1.42)

func collapse(w,a,dt):
	var t=w.sector.kind
	var m=a.motion
	var before=m.fall
	m.collapse(a,dt)
	var f=m.fall
	var body=a.parts[0]
	var u=smoothstep(.03,.59,f)
	if t==0:
		body.rotation.z=-1.49*u
		body.position.y=.39*u-.19*sin(u*PI)
	elif t==1:
		body.rotation=Vector3(0,TAU*u,1.43*u)
		body.position.y=.42*sin(PI*u)+.27*u
		body.scale=preload("res://motion.gd").FRAME*maxf(.02,1.-smoothstep(.34,.87,f))
		if f>.82:a.n.hide()
	else:
		body.rotation=Vector3(1.43*u,.21*sin(PI*u),-.31*u)
		body.position.y=.37*u
	a.rig.rotation.z=-.92*u
	if a.elite:
		var wave=clampf((f-.36)/.44,0.,1.)
		a.effect.visible=wave>0. and wave<1.
		if a.effect.visible:
			a.effect.mesh=bursts[t]
			a.effect.position=w.at(a.p,.11+(.9*wave if t==1 else 0.))
			var radius=2.12*(1.-pow(1.-wave,2))
			a.effect.basis=Basis.from_scale(Vector3(radius,1.-wave,radius))
	if before<.36 and f>=.36 and a.p.distance_squared_to(w.actors[0].p)<400:
		var amount=20 if a.elite else 9
		var source=w.at(a.p,.58)
		w.impacts.burst(source,Vector3.UP,amount,SPARKS[t])
		if a.elite:
			w.impacts.flash(source,w.sector.COLORS[t],5.)
			w.mixer.cue("blast",-15.,[.77,1.58,.57][t])
		for i in (4 if w.eco else 8):
			var dir=Vector3.RIGHT.rotated(Vector3.UP,i*TAU/8.)
			var v=dir*4.+Vector3.UP*3.
			if t==1:v=dir+Vector3.UP*(6.+i%4)
			if t==2:v=dir*5.+Vector3.UP*1.8
			w.impacts.emit(source,v,.52,SPARKS[t],.09 if !t else .14)
