extends RefCounted

const SPANS=[Vector2(0,-15),Vector2(-19,0),Vector2(19,0),Vector2(-35,0),Vector2(35,0)]
var decks=[]
var flights=[]
var active=-1
var lift=0.

func setup(w,k):
	var root=Node3D.new()
	w.add_child(root)
	for p in SPANS:
		if !k.models.has("skywalk"):
			k.part(0,2.84,0,2.8,.32,10,k.BLACK)
			for j in range(-5,5):
				k.part(0,2.98,j+.5,2.52,.04,.95,k.STEEL)
				for side in [-1,1]:
					k.part(side*1.31,3.44,j+.5,.08,.94,.08,k.EDGE)
					k.part(side*1.31,2.77,j+.5,.07,.12,.86,k.GOLD)
			for side in [-1,1]:
				k.part(side*1.31,3.91,0,.1,.08,10,k.ICE)
				k.part(side*1.31,3.47,0,.07,.07,10,k.STEEL)
				for j in 15:
					var z=side*(10.-(j+.5)/3.)
					var h=.2*(j+1)
					k.part(0,h-.11,z,2.68,.22,.34,k.STEEL)
					k.part(0,h,z+side*.14,2.54,.024,.04,k.GOLD if j%3==0 else k.EDGE)
					for s in [-1,1]:
						k.part(s*1.3,h*.5,z,.14,h,.34,k.BLACK)
						k.part(s*1.3,h+.08,z,.14,.16,.33,k.ICE)
		var deck=k.finish(root,"skywalk")
		deck.position=w.xyz(p)
		deck.material_override=ShaderMaterial.new()
		deck.material_override.shader=preload("res://bridge.gdshader")
		w.lighting.library.apply_finish(deck.material_override,"district")
		decks.append(deck)
	for i in 6:
		var key="air"+str(i%2)
		if !k.models.has(key):
			var c=k.GOLD if i else k.ICE
			k.part(0,0,0,3.8,.54,1.38,k.STEEL)
			k.part(.2,.39,0,2.42,.46,1.21,k.BLACK)
			k.part(-.16,.64,0,1.49,.08,1.2,k.EDGE)
			k.part(1.92,.05,0,.08,.12,1.,Color.WHITE)
			for s in [-1,1]:
				k.part(0,0,s*.72,3.44,.1,.12,c)
				k.part(-.8,0,s*.94,2.15,.34,.54,k.BLACK)
				k.part(-1.97,0,s*.94,.32,.22,.34,k.PINK)
				for x in [-1.24,1.24]:
					k.part(x,-.14,s*.97,.72,.38,.72,k.STEEL,1)
					k.part(x,-.34,s*.97,.55,.1,.55,c,1)
		var ship=k.finish(root,key)
		ship.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		flights.append(ship)
	# Beyond the perimeter, stagger service towers and lit window strips.
	var horizon=w.get_node("Distrito07/Horizonte")
	for lot in horizon.get_children():
		if !lot.has_meta("module"):continue
		var key=lot.get_meta("module")
		var i=int(key[-1])
		if !k.models.has(key):
			k.part(0,7,0,9,28,8,k.BLACK)
			for side in [-1,1]:
				k.part(4*side,8,4,.32,27,.5,k.STEEL)
				k.part(4*side,14,4.31,.11,12,.12,[k.ICE,k.GOLD,k.PINK][i%3])
			for j in 13:
				for l in 5:
					k.part(l*1.48-3,j*1.5,4,1.18,.46,.12,k.GOLD if (j*7+l)%6==0 else k.STEEL)
					k.part(4.5,j*1.5,l*1.48-3,.12,.46,1.18,k.ICE if (j+l)%4==0 else k.STEEL)
		var spire=k.finish(root,key)
		spire.name=lot.name
		spire.transform=horizon.get_parent().transform*horizon.transform*lot.transform
		spire.visibility_range_end=48.
		spire.visibility_range_end_margin=3.
		spire.lod_bias=.23
		spire.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	horizon.free()

func allows(p,q):
	if active>=0:
		return abs(q.x-SPANS[active].x)<=1.09
	for center in SPANS:
		var r=q-center
		if abs(r.x)>1.55 or abs(r.y)>=10. or abs(r.y)<4.62:continue
		if abs(p.y-center.y)>=10. and abs(r.x)<=1.09:
			active=SPANS.find(center)
			return true
		return false
	return true

func update(w,p,dt):
	if active>=0 and (abs(p.y-SPANS[active].y)>=10. or abs(p.x-SPANS[active].x)>1.1):active=-1
	var h=clampf((10.-abs(p.y-SPANS[active].y))*.6,0.,3.) if active>=0 else 0.
	w.actors[0].n.position.y=h
	lift=lerpf(lift,h,1.-exp(-12.*dt))
	for i in decks.size():
		var r=p-SPANS[i]
		var target=0. if i==active else (1.-smoothstep(1.35,3.55,absf(r.x+.82)))*(1.-smoothstep(4.4,6.,absf(r.y)))
		var deck=decks[i]
		var fade=move_toward(deck.get_meta("fade",0.),target,dt*5.)
		if fade!=deck.get_meta("fade",0.):
			deck.set_meta("fade",fade)
			deck.material_override.set_shader_parameter("cutaway",fade)
	for i in flights.size():
		var ship=flights[i]
		var dir=1 if i%2 else -1
		var t=fposmod(w.city.elapsed*(8.+i%3)+i*49.,560.)
		var x=clampf(140.-absf(t-280.),-140.,140.)*dir
		var z=[-2.,2.,-18.,18.,-32.,32.][i]
		ship.position=Vector3(x,10.+i%2+.25*sin(w.clock*2.+i),z)
		ship.rotation.y=0. if (dir>0)==(t<280.) else PI
		ship.rotation.x=.08*sin(w.clock+i)
		ship.visible=!w.eco or i<2
