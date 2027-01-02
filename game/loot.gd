extends RefCounted
const Relic=preload("res://relic.gd")
const TIERS=["COMUM","RARO","ÉPICO","LENDÁRIO"]
const COLORS=[Color("d1deeb"),Color("4dcaff"),Color("d085ff"),Color("ffc54c")]
# Name, sale price, damage (weapon) or incoming damage (armor), fire interval.
const DATA=[
	["Ferro 9",25,2,.14],["Trama urbana",25,6,0.],
	["Arco azul",65,3,.14],["Escamas",65,4,0.],
	["Íris",135,4,.125],["Carapaça",135,3,0.],
	["Martelo do Titã",300,8,.16],["Égide do Titã",300,1,0.],
	["Eco do Espectro",300,4,.072],["Véu do Espectro",300,2,0.]
]
var cleared=false
var confirm=0.
var chest
var lid
var pos=Vector2.ZERO
var opened=false
# One ordinary drop and one elite drop at most per wave, independent of chests.
const COMMON_CHANCE=.04
const ELITE_CHANCE=.18
var drop_mask=0
var kills=0
var drops=[]
var notice=""
var time=0.
var last=""
var total=0
var legendary=""

func setup(w,kit):
	if !kit.models.has("cache"):
		kit.part(0,.4,0,1.6,.73,1.03,kit.STEEL,kit.BEVEL)
		kit.trim_case(0,0,1.6,.71,1.03,kit.ICE)
		kit.part(0,.39,.52,1.34,.43,.04,kit.BLACK)
		for side in [-1,1]:
			kit.part(side*.61,.45,0,.12,.8,1.09,kit.GOLD)
		kit.part(0,.55,.57,.34,.23,.08,kit.ICE)
	chest=kit.finish(w,"cache")
	if !kit.models.has("cache_lid"):
		kit.part(0,.11,.52,1.66,.23,1.1,kit.BLACK,kit.BEVEL)
		for s in [-1,1]:
			kit.part(.56*s,.22,.52,.14,.1,1.04,kit.EDGE,kit.BEVEL)
			kit.part(.49*s,.04,.02,.43,.13,.13,kit.STEEL,1,1)
		kit.part(0,.24,.52,1.34,.06,.25,kit.GOLD)
	lid=kit.finish(chest,"cache_lid")
	lid.position=Vector3(0,.77,-.52)
	for i in 33:
		if i==0:
			kit.part(0,.14,0,.56,.28,.49,kit.BLACK,kit.BEVEL)
			kit.part(0,.33,0,.44,.11,.4,kit.ICE)
		var node=kit.finish(w,"drop")
		node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		drops.append({n=node,id=-1,p=Vector2.ZERO,age=0.,retry=0.,manual=false,locked=false})

func reset(w):
	opened=false
	cleared=false
	confirm=0.
	kills=0
	drop_mask=0
	total=0
	legendary=""
	last=""
	time=0.
	pos=Vector2(3 if w.wave%2 else -3,1)
	if w.dungeon.index>=0 and w.wave%5!=0:pos=w.wings.cache_point
	chest.position=w.at(pos)
	chest.visible=w.dungeon.index>=0
	lid.rotation.x=0.
	for d in drops:
		d.id=-1
		d.n.hide()

func roll(w,cache):
	var r=randf()
	var tier=2 if r<(.3 if cache else .07) else (1 if r<(.79 if cache else .35) else 0)
	if randf()<(.65 if cache else .46):
		return Relic.roll(randi_range(0,5),tier)
	return 9+tier*2+randi_range(0,1)

func grant(w,id):
	if !w.gear.collect(id):
		notice="Mochila cheia • organize ou desmonte"
		time=1.
		return false
	total+=1
	last=TIERS[tier_of(id)]+"  •  "+w.gear.title(id)
	if tier_of(id)==3:legendary=last
	notice=last
	if time<=0. or tier_of(id)==3:w.mixer.cue("cash",-15.,1.+tier_of(id)*.1)
	time=2.5
	return true

static func tier_of(id):
	if Relic.valid(id):return Relic.tier(id)
	return clampi(int((id-9)/2),0,3)

func death(w,a):
	if w.dungeon.index<0:return
	kills+=1
	if a.role=="boss":
		var base=15 if w.dungeon.boss_name=="TITÃ" else 17
		var id=base+randi_range(0,1)
		if w.gear.owned.has(id):id=base+1-(id-base)
		if w.encounter.kind==2:id=Relic.roll(4,3)
		drop(w,id,a.p)
		var point=a.p
		for dir in [Vector2.RIGHT,Vector2.LEFT,Vector2.UP,Vector2.DOWN]:
			var q=a.p+dir*1.25
			if q==q.clamp(-w.limit,w.limit) and !w.blocked(a.p,q,false):
				point=q
				break
		drop(w,Relic.trophy(w.encounter.kind),point)
	else:
		enemy_drop(w,a,randf())

func enemy_drop(w,a,chance):
	var bit=2 if a.elite else 1
	if drop_mask & bit or chance>=(ELITE_CHANCE if a.elite else COMMON_CHANCE):return
	# Weapons belong to marksmen, armour to tanks, trinkets to specialists.
	var tier=1 if a.elite else 0
	var id
	match a.role:
		"sniper","guard":id=9+tier*2
		"heavy","smelter":id=10+tier*2
		"left","right":id=Relic.roll(2 if a.role=="left" else 1,tier)
		"warden":id=Relic.roll(0,tier)
		"stalker":id=Relic.roll(3,tier)
		_:id=Relic.roll(4 if a.elite else 1,tier)
	if drop(w,id,a.p):drop_mask|=bit

func drop(w,id,point,manual=false):
	# Keep 17 places for kills and the cache even when unloading a full bag.
	for i in range(17,33) if manual else range(17):
		var d=drops[i]
		if d.id>=0:continue
		d.manual=manual
		d.locked=manual
		d.id=id
		d.p=point
		d.age=0.
		d.retry=0.
		d.n.position=w.at(point,.55)
		d.n.show()
		return true
	return false

func advance(w):
	for d in drops:
		if d.id>=0 and confirm<=0.:
			notice="Toque novamente para deixar o saque"
			time=2.
			confirm=2.
			return
	if !legendary.is_empty():last=legendary
	w.net.complete(w)
	w.screen("upgrade")

func tick(w,p,dt):
	confirm=maxf(0.,confirm-dt)
	time=maxf(0.,time-dt)
	if opened:lid.rotation.x=move_toward(lid.rotation.x,-1.95,dt*5.)
	elif w.dungeon.index>=0 and kills>=3 and p.distance_to(pos)<1.85 and !w.blocked(p,pos,true):
		opened=true
		drop(w,roll(w,true),pos)
		w.impacts.burst(w.at(pos,.8),Vector3.UP,14,w.impacts.HOT)
	for d in drops:
		if d.id<0:continue
		if d.locked and d.p.distance_to(p)>2.:d.locked=false
		d.age+=dt
		d.retry=maxf(0.,d.retry-dt)
		d.n.rotation.y+=dt*2.
		d.n.position.y=w.floor_y(d.p)+maxf(0.,.55+3.8*d.age-7.*d.age*d.age)
		if d.retry==0. and d.age>.7 and d.p.distance_to(p)<1.55 and !w.blocked(p,d.p,false):
			if d.locked:continue
			if w.gear.collect(d.id) if d.manual else grant(w,d.id):
				if d.manual:
					notice=w.gear.title(d.id)
					time=1.6
				d.id=-1
				d.n.hide()
			else:d.retry=.35

func paint(w):
	var hud=w.hud
	if cleared and !w.shift.active() and w.state!="map":
		w.glass.panel(hud,w.gear.shop(w))
		var finish=w.net.payable(w)
		var caption=("GET PAID" if w.lang.english else "RECEBER") if finish else "AVANÇAR  ›"
		w.label(w.gear.shop(w).get_center(),caption if confirm<=0 else "DEIXAR SAQUE?",19,Color.WHITE)
	for d in drops:
		if d.id>=0 and w.wings.known(d.p):hud.draw_circle(w.map_center+d.p*w.map_scale(),4.,w.gear.color(d.id))
	if !opened and w.dungeon.index>=0 and w.wings.known(pos):
		var marker=w.map_center+pos*w.map_scale()
		hud.draw_rect(Rect2(marker-Vector2(5,5),Vector2(10,10)),w.Y)
		if w.state=="map":return
		if w.actors[15].hp<=0 or (w.encounter.warning<=0. and w.encounter.active<=0.):
			var pt=w.cam.unproject_position(w.at(pos,1.7))
			hud.draw_rect(Rect2(pt-Vector2(63,15),Vector2(126,30)),w.D)
			w.label(pt,"BAÚ   %d / 3"%kills if kills<3 else "COLETAR",16,w.Y)
	if w.state=="map":return
	for d in drops:
		if d.id>=0 and w.cam.is_position_in_frustum(d.n.position):
			var pt=w.cam.unproject_position(d.n.position+Vector3.UP*.35)
			if !Rect2(Vector2.ZERO,w.size).grow(64).has_point(pt):continue
			var tint=w.gear.color(d.id)
			hud.draw_line(pt,pt-Vector2(0,42),tint,3.)
			w.gear.sprite(hud,d.id,Rect2(pt-Vector2(30,24),Vector2(60,48)))
			var boss=w.actors[15]
			if boss.n.visible and boss.motion.fall>=0. and boss.motion.fall<1.12 and d.p.distance_squared_to(boss.p)<4.:continue
			if cleared or d.p.distance_to(w.actors[0].p)<5.:
				hud.draw_rect(Rect2(pt-Vector2(85,63),Vector2(170,24)),w.D)
				w.label(pt-Vector2(0,51),w.gear.title(d.id),15,tint)
	if time>0:
		var center=Vector2(w.size.x*.5,95)
		hud.draw_rect(Rect2(center-Vector2(192,19),Vector2(384,38)),w.D)
		w.label(center,notice,18,w.Y)
