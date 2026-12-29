extends RefCounted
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
var chest
var lid
var pos=Vector2.ZERO
var opened=false
var kills=0
var drops=[]
var notice=""
var time=0.
var last=""
var total=0
var legendary=""

func setup(w,kit):
 kit.part(0,.4,0,1.6,.73,1.03,kit.STEEL)
 kit.part(0,.39,.52,1.34,.43,.04,kit.BLACK)
 for side in [-1,1]:
  kit.part(side*.61,.45,0,.12,.8,1.09,kit.GOLD)
 kit.part(0,.55,.57,.34,.23,.08,kit.ICE)
 chest=kit.finish(w,"cache")
 kit.part(0,.11,.52,1.66,.23,1.1,kit.BLACK)
 kit.part(0,.24,.52,1.34,.06,.25,kit.GOLD)
 lid=kit.finish(chest,"cache_lid")
 lid.position=Vector3(0,.77,-.52)
 for i in 15:
  if i==0:
   kit.part(0,.14,0,.56,.28,.49,kit.BLACK)
   kit.part(0,.33,0,.44,.11,.4,kit.ICE)
  var node=kit.finish(w,"drop")
  node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
  drops.append({n=node,id=-1,p=Vector2.ZERO})

func reset(w):
 opened=false
 kills=0
 total=0
 legendary=""
 last=""
 time=0.
 pos=Vector2(0,5 if w.wave%2 else -5) if w.dungeon.index==0 else Vector2(6 if w.wave%2 else -6,0)
 if w.dungeon.index>=0 and w.wave%5!=0:pos=Vector2(21 if (w.wave+w.dungeon.index)%2 else -21,0)
 chest.position=w.at(pos)
 chest.visible=w.dungeon.index>=0
 lid.rotation.x=0.
 for d in drops:
  d.id=-1
  d.n.hide()

func roll(w,cache):
 var r=randf()
 var tier=2 if r<(.3 if cache else .07) else (1 if r<(.79 if cache else .35) else 0)
 return 9+tier*2+randi_range(0,1)

func grant(w,id):
 w.gear.collect(id)
 total+=1
 last=TIERS[tier_of(id)]+"  •  "+DATA[id-9][0]
 if id>=15:legendary=last
 notice=last
 if time<=0. or id>=15:w.mixer.cue("cash",-15.,1.+tier_of(id)*.1)
 time=2.5

static func tier_of(id):
 return mini(3,int((id-9)/2))

func death(w,a):
 if w.dungeon.index<0:return
 kills+=1
 if a.role=="boss":
  var base=15 if w.dungeon.boss_name=="TITÃ" else 17
  var id=base+randi_range(0,1)
  if w.gear.owned.has(id):id=base+1-(id-base)
  grant(w,id)
 elif randf()<.24:
  for d in drops:
   if d.id>=0:continue
   d.id=roll(w,false)
   d.p=a.p
   d.n.position=w.at(a.p)
   d.n.show()
   break

func sweep(w):
 if !opened and kills>=3:
  opened=true
  grant(w,roll(w,true))
 for d in drops:
  if d.id>=0:take(w,d)
 if !legendary.is_empty():last=legendary

func take(w,d):
 grant(w,d.id)
 d.id=-1
 d.n.hide()

func tick(w,p,dt):
 time=maxf(0.,time-dt)
 if opened:lid.rotation.x=move_toward(lid.rotation.x,-1.95,dt*5.)
 elif kills>=3 and p.distance_to(pos)<1.85 and !w.blocked(p,pos,true):
  opened=true
  grant(w,roll(w,true))
  w.impacts.burst(w.at(pos,.8),Vector3.UP,14,w.impacts.HOT)
 for d in drops:
  if d.id<0:continue
  d.n.rotation.y+=dt*2.
  if d.p.distance_to(p)<1.55 and !w.blocked(p,d.p,false):take(w,d)

func paint(w):
 if w.dungeon.index<0:return
 var hud=w.hud
 if !opened:
  var marker=w.map_center+pos*w.map_scale()
  hud.draw_rect(Rect2(marker-Vector2(5,5),Vector2(10,10)),w.Y)
  if w.state=="map":return
  var pt=w.cam.unproject_position(w.at(pos,1.7))
  hud.draw_rect(Rect2(pt-Vector2(63,15),Vector2(126,30)),w.D)
  w.label(pt,"BAÚ   %d / 3"%kills if kills<3 else "COLETAR",16,w.Y)
 if w.state=="map":return
 for d in drops:
  if d.id>=0:
   var pt=w.cam.unproject_position(w.at(d.p,.73))
   hud.draw_line(pt,pt-Vector2(0,26),COLORS[tier_of(d.id)],4.)
 if time>0:
  var center=Vector2(w.size.x*.5,95)
  hud.draw_rect(Rect2(center-Vector2(192,19),Vector2(384,38)),w.D)
  w.label(center,notice,18,w.Y)
