extends RefCounted
const NAMES=["TITÃ","ESPECTRO","HIDRA"]
const COLORS=[Color("ff802d"),Color("48eaff"),Color("95ff45")]
const SKILLS=["BOMBARDEIO","CORTE LASER","MARÉ ÁCIDA"]
const DURATIONS=[.28,.42,2.8]
const STATE=["delay","warning","active","origin","angle","power","cycle"]
var brood=false
var kind=-1
var delay=0.
var warning=0.
var active=0.
var origin=Vector2.ZERO
var angle=0.
var power=1
var cycle=0
var marks=[]
var hits=[]
var signs=[]
var blasts=[]
var armor=[]
var rig=preload("res://boss_motion.gd").new()
var saved_room=-1
var guns=[]
var torso_material
var gun_node

func setup(w,k):
 rig.setup(w,k)
 torso_material=k.suit.duplicate()
 for plate in armor:plate.material_override=torso_material
 gun_node=w.actors[15].parts[3]
 gun_node.material_override=k.suit
 for t in 3:
  var c=[k.GOLD,k.ICE,Color("95ff45")][t]
  var p=k.pilot
  p.pad(Vector3(.49,1.2,.35),Vector3(.67,.25,.25),k.BLACK)
  p.pad(Vector3(.78,1.16,.35),Vector3(.55,.34,.34),[Color("af4d1e"),k.EDGE,Color("426635")][t])
  match t:
   0:
    p.sleeve(Vector3(.82,1.19,.35),Vector3(1.93,1.19,.35),.31,.22,k.BLACK)
    for j in 8:
     w.detail.collar(k,Vector3(1.+j*.12,1.19,.35),Vector3.RIGHT,.31-.009*j,.081,k.GOLD if j%3==1 else k.STEEL)
    w.detail.collar(k,Vector3(1.94,1.19,.35),Vector3.RIGHT,.145,.046,c)
   1:
    for s in [-1,1]:
     p.sleeve(Vector3(.87,1.19,.35),Vector3(1.99,1.19+s*.18,.35),.12,.03,Color("b4cde4"))
    p.sleeve(Vector3(1.1,1.19,.35),Vector3(1.96,1.19,.35),.043,.017,c)
    for j in 6:k.part(1.+j*.1,1.19,.35,.042,.39,.105,c if j%2 else k.STEEL)
   2:
    for j in 3:
     var v=Vector2.from_angle(TAU*j/3)*.14
     var a=Vector3(1.,1.19+v.x,.35+v.y)
     p.sleeve(a,a+Vector3.RIGHT*.94,.13,.106,Color("355234"))
     for h in [.1,.35,.85]:w.detail.collar(k,a+Vector3.RIGHT*h,Vector3.RIGHT,.136,.075,k.STEEL if h<.8 else c,16)
  guns.append(k.bake("boss_gun"+str(t)))
  if t==1:
   for s in [-1,1]:k.part(0,.12,.54*s,9.,.05,.055,c)
   for i in 13:k.part(i*.7-4.2,.14,0,.25,.06,.07,k.PINK)
  else:
   for i in 36:
    var v=Vector2.from_angle(i*TAU/36)
    k.part(v.x,.09,v.y,.13,.075,.13,c)
    if i%3==0:k.part(v.x*.77,.09,v.y*.77,.07,.07,.07,c)
   k.part(0,.1,0,.5,.04,.04,c)
   k.part(0,.1,0,.04,.04,.5,c)
  signs.append(k.bake("alert"+str(t)))
  match t:
   0:
    for j in 15:
     var v=Vector2.from_angle(j*TAU/15)*.73
     k.part(v.x,.66,v.y,.24,1.2+j%3*.3,.24,c,2)
    k.part(0,1.1,0,.72,2.7,.72,Color.WHITE,2)
   1:
    for j in 5:k.part(0,.18+.33*j,0,9.,.08,.09,k.PINK if j%2 else c)
    k.part(0,.11,0,9.,.04,1.,k.PINK)
   2:
    k.part(0,.08,0,2.,.13,2.,Color("3e6312"),1)
    for j in 22:
     var v=Vector2.from_angle(j*2.4)*sqrt((j+1.)/24.)
     k.part(v.x,.16,v.y,.11,.17+j%3*.21,.11,c,2)
  blasts.append(k.bake("impact_boss"+str(t)))
  for group in [marks,hits]:
   var n=MeshInstance3D.new()
   n.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
   n.hide()
   w.add_child(n)
   group.append(n)

func reset(id):
 kind=id-2 if id>=2 else -1
 rig.reset(kind)
 if kind>=0:
  torso_material.set_shader_parameter("boss_paint",COLORS[kind])
  gun_node.mesh=guns[kind]
 delay=3.2
 cycle=0
 power=1
 warning=0.
 active=0.
 hide()
 for i in 3:
  armor[i].visible=i==kind
  if kind>=0:
   marks[i].mesh=signs[kind]
   hits[i].mesh=blasts[kind]

func hide():
 for n in marks:n.hide()
 for n in hits:n.hide()

func phase(w):
 var life=w.actors[15].hp
 return 3 if life*3<=w.dungeon.boss_hp else (2 if life*3<=2*w.dungeon.boss_hp else 1)

func cast(w,p):
 power=phase(w)
 cycle+=1
 origin=p
 angle=(p-w.actors[15].p).angle() if kind==1 else cycle*2.4
 warning=1.6-.15*power
 w.mixer.cue("reload",-9.,.8+.18*kind)
 draw(w)

func center(i):
 if brood and i:return origin+Vector2.from_angle(angle+(i-1)*PI)*4.35
 if kind!=0 or !i:return origin
 return origin+Vector2.from_angle(angle+(i-1)*PI)*3.7

func radius():
 if brood:return 1.7+.19*power
 return 1.92 if kind==0 else 2.1+power*.58

func rotation(i):
 return angle+PI*.5*i+(.25*PI if i==2 else 0.)

func count():
 return 1 if kind==2 and !brood else power

func draw(w):
 for i in count():
  var p=center(i)
  var size=1. if kind==1 else radius()
  var tr=Transform3D(Basis(Vector3.UP,-rotation(i)).scaled(Vector3(size,1,size)),w.at(p,.11))
  marks[i].transform=tr
  hits[i].transform=tr
  marks[i].visible=true
  hits[i].visible=active>0.

func inside(w,p):
 for i in count():
  var q=center(i)
  if absf(w.floor_y(q)-w.floor_y(p))>.65:continue
  var local=(p-q).rotated(-rotation(i))
  if kind==1:
   if absf(local.x)<=4.5 and absf(local.y)<=.55:return true
  elif local.length_squared()<=radius()*radius():return true
 return false

func strike(w,p):
 if inside(w,p) and w.cd[1]<w.times[1]-.19:
  w.hp-=w.gear.incoming*[2,2,1][kind]
  w.impacts.burst(w.at(p,.8),Vector3.UP,12,w.impacts.BLUE if kind==1 else w.impacts.HOT)

func tick(w,p,dt):
 if kind<0:return
 var boss=w.actors[15]
 if boss.hp<=0:return
 if active>0.:
  var before=active
  active=maxf(0.,active-dt)
  if kind==2 and floori(before/.7)!=floori(active/.7) and before<2.8:strike(w,p)
  if active<=0.:
   hide()
   delay=4.8-.85*phase(w)
 elif warning>0.:
  if boss.stun>0.:return
  warning=maxf(0.,warning-dt)
  if warning<=0.:
   rig.recoil=1.
   active=DURATIONS[kind]
   draw(w)
   w.mixer.cue("blast",-9.,[.7,1.45,.95][kind])
   w.impacts.burst(w.at(origin,.3),Vector3.UP,23,w.impacts.BLUE if kind==1 else w.impacts.HOT)
   strike(w,p)
 else:
  delay-=dt
  if delay<=0. and boss.stun<=0.:cast(w,p)
