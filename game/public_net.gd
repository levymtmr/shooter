extends RefCounted
const Addr=preload("res://addresses.gd")
const FLAT=Addr.FLAT
const PORT=Addr.VEKTOR
var address=Addr.new()
var seat=0
var street=0
var return_pos=Addr.ENTRY
const DEST=["FUNDIÇÃO","NÚCLEO","COLÔNIA 09"]
const JOBS=[["Vektor  /  Limpeza","Vektor  /  Cleanup"],["Helix  /  Quarentena","Helix  /  Quarantine"],["Enxame  /  Matriarca","Swarm  /  Matriarch"]]
const WAVES=[1,2,5]
const PAY=[120,280,750]
var life=preload("res://household.gd").new()
var trail=preload("res://underpass.gd").new()
var remote=false
var accepted=0
var running=-1
var resume=0
var owned=0
var walker
var phase=0.
var mode=""
var cursor=0
var note=""
func setup(w,k):
 walker=k.citizen(w,0)
 life.setup(w,k)
 trail.setup(w,k)
 restore({})
 sync(w)

func snapshot():return {street=street,seat=seat,return_pos=return_pos,accepted=accepted,running=running,resume=resume,owned=owned,life=life.snapshot(),trail=trail.snapshot()}
func restore(data):
 street=data.get("street",0)
 seat=data.get("seat",0)
 return_pos=data.get("return_pos",Addr.ENTRY)
 accepted=data.get("accepted",0)
 running=data.get("running",-1)
 resume=data.get("resume",0)
 owned=data.get("owned",0)
 mode=""
 remote=false
 life.restore(data.get("life",{}),owned)
 trail.restore(data.get("trail",{}))
func sync(w):
 var physical=w.dungeon.index<0
 w.actors[0].n.visible=!physical
 walker.visible=physical and !w.shift.indoors() and trail.zone<0
 if trail.zone>=0:trail.tick(w,0.)
 walker.transform=w.actors[0].n.transform
 walker.scale=Vector3(.74,1.,.69)
func walk(w,dt,moved):
 var me=w.actors[0]
 walker.position=me.n.position
 if moved.length_squared()>.000001:
  walker.rotation.y=lerp_angle(walker.rotation.y,-moved.angle(),1.-exp(-15.*dt))
  phase+=moved.length()*2.35
 var weight=clampf(moved.length()/maxf(.001,dt*5.),0.,1.)
 walker.get_node("Skeleton3D").stroll(-.49*sin(phase)*weight,phase,weight)
func place(w):
 var s=w.shift
 if w.dungeon.index>=0:return ""
 if s.step in [s.VISIT,s.WORK,s.LINK]:
  if s.pos.distance_to(Addr.EXIT)<1.18:return "leave"
  if s.step==s.VISIT:
   if s.pos.distance_to(Vector2(1,-.68))<1.68:return "home"
   if s.pos.distance_to(Vector2(-2.6,-.14))<1.48:return "bed"
   if life.built and s.pos.distance_to(life.SITES[life.spots[3]])<1.44:return "rig"
  else:
   for i in 2:
    if s.pos.distance_to(Addr.SEATS[i])<1.95:
     seat=i
     return "port"
  return ""
 if s.indoors() or (s.active() and s.step!=s.STREET):return ""
 var p=w.actors[0].p
 if p.distance_to(PORT)<1.85:return "office"
 if w.dungeon.gate(p)>=0:return "tunnel"
 if p.distance_to(FLAT)<1.42:return "flat"
 return ""
func exit_room(w):
 var s=w.shift
 var door=FLAT if s.step==s.VISIT else PORT
 w.dungeon.arrival=door
 w.actors[0].p=door
 w.slide(w.actors[0],Vector2.ZERO)
 s.go(w,street)
 w.follow(door,1.)
 w.mixer.cue("dash",-20.,.58)
func open(w,which):
 var s=w.shift
 if which=="tunnel":
  trail.enter(w)
  return
 if which=="leave":
  exit_room(w)
  return
 if which in ["office","flat"]:
  street=s.step
  s.pos=Addr.ENTRY
  w.mixer.cue("dash",-20.,.76)
  if which=="flat":s.go(w,s.VISIT)
  else:s.go(w,s.VEKTOR if street==s.STREET else s.WORK)
  return
 mode=which
 note=""
 cursor=0
 if which in ["home","bed","rig"]:
  life.camera(w)
  if which=="bed":
   mode="home"
   cursor=1
 w.screen("services")
func close(w):
 if remote:
  remote=false
  life.page(w,"rig")
  return
 mode=""
 w.screen("play")
 if w.shift.indoors():w.shift.interior(w,0.)
func list_ids(w):
 if w.shift.step==w.shift.LINK:return [3,0,1,2]
 return [0,1,2]
func activate(w,row):
 var ids=list_ids(w)
 if row<0 or row>ids.size():return
 if row==ids.size():
  close(w)
  return
 var i=ids[row]
 mode=""
 w.mixer.cue("dash")
 life.advance([2,3,5,2][i])
 resume=w.shift.step
 return_pos=w.shift.pos
 if i!=3:
  accepted|=1<<i
  running=i
 if remote:
  remote=false
  if owned & (1<<4):w.shift.go(w,w.shift.LOGIN)
  else:
   w.shift.go(w,w.shift.FREE)
   w.dungeon.switch(w,i)
 else:w.shift.go(w,w.shift.LOGIN)
func leave(w):
 var s=w.shift
 var destination=s.FREE
 if running>=0:
  running=-1
  destination=resume
 elif s.active():destination=s.LINK
 w.dungeon.switch(w,-1)
 s.pos=return_pos
 s.go(w,destination)
func indoor_hud(w):
 var en=int(w.lang.english)
 var s=w.shift
 var flat=s.step==s.VISIT
 var mid=w.size.x*.5
 var line=["Mesa • Casa     Cama • Descanso","Desk • Home     Bed • Rest"][en] if flat else ["Aproxime-se de uma estação NEXUS","Walk up to a NEXUS station"][en]
 if s.step==s.LINK:line=["Escolha 8841 em uma estação NEXUS","Select 8841 at a NEXUS station"][en]
 w.hud.draw_rect(Rect2(mid-218,78,436,42),w.D)
 w.label(Vector2(mid,99),line,18,w.Y)
 var action=place(w)
 if action=="":return
 var names={"home":["APARTAMENTO","APARTMENT"],"bed":["DESCANSO","REST"],"rig":["TERMINAL","TERMINAL"],"port":["MISSÕES","MISSIONS"],"leave":["SAIR PARA A RUA","EXIT TO STREET"]}
 var rect=w.gear.shop(w)
 w.glass.panel(w.hud,rect)
 w.label(rect.get_center(),names[action][en],18,w.Y)
func payable(w):
 return running>=0 and (accepted & (1<<running))!=0 and w.wave>=WAVES[running] and w.loot.cleared
func complete(w):
 if !payable(w):return false
 var amount=PAY[running]
 accepted &= ~(1<<running)
 w.gear.earn(amount)
 w.mixer.cue("cash")
 return true
func rect(w,i):
 var x=w.size.x*.5
 return Rect2(x-315,w.size.y*.5-151+79*i,630,68)
func handle(w,e):
 if e is InputEventJoypadButton and e.pressed:
  w.pad.active=true
  w.pad.device=e.device
 if w.state=="play" and trail.zone>=0:
  trail.handle(w,e)
  return true
 if w.state=="services":
  if mode in life.PAGES:
   life.handle(w,e)
   return true
  var total=list_ids(w).size()+1
  if e is InputEventScreenTouch and e.pressed:
   for i in total:
    if rect(w,i).has_point(e.position):
     activate(w,i)
     return true
  if e is InputEventJoypadButton and e.pressed:
   match e.button_index:
    JOY_BUTTON_DPAD_UP:cursor=posmod(cursor-1,total)
    JOY_BUTTON_DPAD_DOWN:cursor=(cursor+1)%total
    JOY_BUTTON_A:activate(w,cursor)
    JOY_BUTTON_B,JOY_BUTTON_START:close(w)
  return true
 if w.state!="play":return false
 var where=place(w)
 if where=="":return false
 if (e is InputEventScreenTouch and e.pressed and w.gear.shop(w).has_point(e.position)) or (e is InputEventJoypadButton and e.pressed and e.button_index==JOY_BUTTON_A):
  open(w,where)
  return true
 return false
func paint(w):
 if mode in life.PAGES:
  life.paint(w)
  return
 var en=int(w.lang.english)
 var ids=list_ids(w)
 var p=rect(w,0).get_center()
 var title=("412" if remote else "VEKTOR  0"+str(seat+1))+"  /  "+["ESCOLHER E CONECTAR","SELECT & CONNECT"][en]
 w.hud.draw_rect(Rect2(Vector2.ZERO,w.size),Color("020817a8"))
 var frame=Rect2(p-Vector2(343,129),Vector2(686,522))
 w.hud.draw_rect(frame,Color("071525f5"))
 w.hud.draw_rect(frame,w.C,false,2.)
 w.label(p-Vector2(0,90),title+"     •     %d CR"%w.gear.credits,22,w.C)
 note=["Escolha a missão para conectar","Select a mission to connect"][en]
 for j in ids.size()+1:
  var r=rect(w,j)
  w.hud.draw_rect(r,Color("102339f7"))
  if j==cursor:w.hud.draw_rect(r,w.C,false,2.)
  if j==ids.size():
   w.label(r.get_center(),["Sair","Leave"][en],19)
   continue
  var i=ids[j]
  var name=""
  var desc=""
  if i==3:
   name="VEKTOR  8841    •    160 CR"
   desc=["História  /  Fundição   •   Restaurar três terminais","Story  /  Foundry   •   Restore three terminals"][en]
  else:
   name=JOBS[i][en]+"   •   %d CR"%PAY[i]
   desc=w.lang.localize(DEST[i])+"   /   "+(["Concluir onda ","Clear wave "][en])+str(WAVES[i])
  w.label(r.get_center()-Vector2(0,12),name,19,w.Y)
  w.label(r.get_center()+Vector2(0,14),desc,16)
 w.label(p+Vector2(0,354),note,17,w.C)
func overlay(w):
 var en=int(w.lang.english)
 if running>=0:
  if !(accepted & (1<<running)):return
  w.label(Vector2(w.size.x*.5,94),JOBS[running][en]+"    %d / %d"%[w.wave,WAVES[running]],18,w.Y)
  return
 if w.dungeon.index<0 and !w.shift.active():
  var warning=life.day()>life.due.min() or life.energy<20 or life.food<20
  var banner=Rect2(w.size.x*.5-198,73,396,36)
  w.hud.draw_rect(banner,w.D)
  w.label(banner.get_center(),life.status(en),16,w.Y if warning else w.C)
  if life.day()>life.due.min():w.label(banner.get_center()+Vector2(0,34),["Contas vencidas  •  412","Bills overdue  •  412"][en],16,w.R)
 var where=place(w)
 if where=="" or w.state!="play":return
 var box=w.gear.shop(w)
 w.hud.draw_rect(box,w.D)
 w.glass.panel(w.hud,box)
 w.label(box.get_center(),{"tunnel":["EXPLORAR TÚNEL","EXPLORE TUNNEL"],"office":["ENTRAR • VEKTOR","ENTER • VEKTOR"],"flat":["ENTRAR • 412","ENTER • 412"]}[where][en],18,w.Y)
