extends RefCounted
const NAMES=[["Depósito oeste","West depot"],["Ala clínica leste","East clinic"],["Relé norte","North relay"]]
const CLUES=[["Carga L-17 enviada à clínica Helix.","Shipment L-17 went to Helix."],["Paciente L-17 mantida em suporte neural.","Patient L-17 kept on neural support."],["O pulso de L-17 coincide com o de Lyra.","L-17's pulse matches Lyra's."]]
const BASE=Vector3(0,190,0)
const START=Vector2(0,6)
const TARGETS=[Vector2(-2,-5),Vector2(2,-5),Vector2(0,-6)]
var roots=[]
var targets=[]
var actor
var zone=-1
var found=0
var pos=START
var reading=false
var phase=0.
func title(i,en):return NAMES[i][en]
func clue(i,en):
 if found & (1<<i):return CLUES[i][en]
 return ["Explore o túnel indicado no mapa","Explore the marked tunnel"][en]
func setup(w,k):
 actor=k.citizen(w,0)
 actor.hide()
 for scene in [preload("res://scenes/tuneis/DepositoOeste.tscn"),preload("res://scenes/tuneis/ClinicaLeste.tscn"),preload("res://scenes/tuneis/ReleNorte.tscn")]:
  var room=scene.instantiate()
  room.get_node("Referencia").free()
  w.add_child(room)
  room.position=BASE
  roots.append(room)
  room.hide()
  k.metropolis.bind_scene(room,k.material)
  var point=room.get_node("Terminal").position
  targets.append(Vector2(point.x,point.z))
func snapshot():return {zone=zone,found=found,pos=pos}
func restore(d):
 zone=d.get("zone",-1)
 found=d.get("found",0)
 pos=d.get("pos",START)
 reading=false
 actor.visible=zone>=0
 for i in 3:roots[i].visible=i==zone
func try_enter(w,moved):
 if moved.is_zero_approx() or (w.shift.active() and w.shift.step!=w.shift.STREET):return false
 var p=w.actors[0].p
 var i=w.dungeon.gate(p)
 if i<0:return false
 # Cross the stair landing toward the interior, never by passing across the street.
 var gate=w.dungeon.GATES[i]
 var inward=gate.normalized()
 if moved.dot(inward)<=0. or (p-gate).dot(inward)<-.35:return false
 if absf((p-gate).cross(inward))>(1.3 if i==2 else 1.8):return false
 zone=i
 var entry=roots[zone].get_node("Entrada").position
 pos=Vector2(entry.x,entry.z)
 roots[zone].show()
 actor.show()
 w.net.walker.hide()
 w.screen("play")
 tick(w,0.)
 return true
func leave(w):
 var gate=w.dungeon.GATES[zone]
 var me=w.actors[0]
 me.p=gate-gate.normalized()*2.6
 w.slide(me,Vector2.ZERO)
 roots[zone].hide()
 zone=-1
 actor.hide()
 reading=false
 w.screen("play")
 w.net.sync(w)
 w.follow(w.actors[0].p,1.)
func near():return pos.distance_to(targets[zone])<1.9
func tick(w,dt):
 var v=w.axis[0] if !reading else Vector2.ZERO
 for step in [Vector2(v.x,0),Vector2(0,v.y)]:
  var q=(pos+step*dt*4.6*w.net.life.pace()).clamp(Vector2(-3,-6.6),Vector2(3,6.75))
  if q.y> -4.25 and abs(q.x)>1.5:continue
  if q.distance_to(targets[zone])>.65:pos=q
 if pos.y>=6.65 and v.y>0. and dt>0.:
  leave(w)
  return
 actor.position=BASE+w.xyz(pos)
 if v.length()>.1:actor.rotation.y=-v.angle()
 phase+=dt*v.length()*10.
 actor.get_node("Skeleton3D").stroll(-.45*sin(phase)*v.length(),phase,v.length())
 var look=actor.position+Vector3.UP*.8
 w.cam.position=look+Vector3(7,11,7)
 w.cam.look_at(look)
func use(w):
 if reading:
  reading=false
 elif near():
  found|=1<<zone
  reading=true
  w.mixer.cue("cash")
 elif pos.y>4.9:leave(w)
func handle(w,e):
 if e is InputEventJoypadMotion:
  if e.axis in [JOY_AXIS_LEFT_X,JOY_AXIS_LEFT_Y]:
   w.pad.sticks[0][e.axis]=e.axis_value
   var v=w.pad.sticks[0].limit_length()
   w.axis[0]=w.to_world(v) if v.length()>.21 else Vector2.ZERO
 elif e is InputEventJoypadButton and e.pressed:
  if e.button_index==JOY_BUTTON_A:use(w)
  if e.button_index==JOY_BUTTON_START:w.screen("pause")
  if e.button_index==JOY_BUTTON_B:leave(w)
 elif e is InputEventScreenTouch or e is InputEventScreenDrag:
  if e is InputEventScreenTouch and e.pressed:
   if e.position.x>w.size.x-185 and e.position.y<95:w.screen("pause")
   elif w.gear.shop(w).has_point(e.position):use(w)
   elif w.sticks[0]<0:
    w.sticks[0]=e.index
    w.origin[0]=e.position
  elif w.sticks[0]==e.index:
   if e is InputEventScreenDrag:w.axis[0]=w.to_world(((e.position-w.origin[0])/80.).limit_length())
   else:
    w.sticks[0]=-1
    w.axis[0]=Vector2.ZERO
func paint(w):
 var en=int(w.lang.english)
 var mid=w.size.x*.5
 w.label(Vector2(w.size.x-106,42),"II   PAUSA")
 w.glass.panel(w.hud,Rect2(mid-250,10,500,90))
 w.label(Vector2(mid,38),"LYRA   /   "+title(zone,en),21,w.C)
 var seen=bool(found & (1<<zone))
 var hint=["Investigue o arquivo","Inspect the archive"][en]
 if seen:hint=["Volte à escada ou reveja o arquivo","Return to the stairs or review the file"][en]
 w.label(Vector2(mid,73),hint,17)
 var point=w.cam.unproject_position(BASE+w.xyz(START if seen else targets[zone],1.8))
 w.label(point.clamp(Vector2(70,137),w.size-Vector2(70,155)),"▼",26,w.Y)
 if reading:
  var y=w.size.y-176
  w.glass.panel(w.hud,Rect2(mid-320,y-56,640,111))
  w.label(Vector2(mid,y-18),clue(zone,en),20)
  var next=["Evidência salva no apartamento 412","Evidence filed at apartment 412"][en]
  if found==7:next=["LYRA   /   Transferência para Orpheus confirmada","LYRA   /   Transfer to Orpheus confirmed"][en]
  w.label(Vector2(mid,y+20),next,16,w.Y)
 if reading or near() or pos.y>4.9:
  var text=["Sair do túnel","Exit tunnel"][en]
  if near():text=["Ler registro","Read log"][en]
  if reading:text=["Guardar","Close"][en]
  w.glass.panel(w.hud,w.gear.shop(w))
  w.label(w.gear.shop(w).get_center(),text,19)
 if !w.pad.active:w.glass.stick(w.hud,w.origin[0] if w.sticks[0]>=0 else Vector2(176,w.size.y-150),w.axis[0].rotated(w.YAW)*70)
