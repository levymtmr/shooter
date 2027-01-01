extends RefCounted
const BOARD=Vector2(8.6,-5.24)
const PORT=Vector2(4.9,-5.24)
const FLAT=Vector2(2,-5.24)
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
var sites=[]
var walker
var phase=0.
var mode=""
var cursor=0
var note=""
func setup(w,k):
 walker=k.citizen(w,0)
 for p in [BOARD,PORT,FLAT]:
  var node=k.metropolis.prop(w,"panel" if p==FLAT else "terminal",w.at(p),0.,44.)
  if p==FLAT:node.position.y=1.1
  sites.append(node)
  var label=Label3D.new()
  label.text="JOBS" if p==BOARD else ("412" if p==FLAT else "NEXUS")
  label.billboard=BaseMaterial3D.BILLBOARD_ENABLED
  label.font_size=52
  label.pixel_size=.009
  label.position.y=1.94
  label.modulate=w.Y if p==BOARD else w.C
  node.add_child(label)
 life.setup(w,k)
 trail.setup(w,k)
 restore({})
 sync(w)

func snapshot():return {accepted=accepted,running=running,resume=resume,owned=owned,life=life.snapshot(),trail=trail.snapshot()}
func restore(data):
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
 for node in sites:node.visible=physical and !w.shift.indoors() and (!w.shift.active() or w.shift.step in [w.shift.STREET,w.shift.LINK])
func walk(w,dt,moved):
 var me=w.actors[0]
 walker.position=me.n.position
 if moved.length_squared()>.000001:
  walker.rotation.y=lerp_angle(walker.rotation.y,-moved.angle(),1.-exp(-15.*dt))
  phase+=moved.length()*2.35
 var weight=clampf(moved.length()/maxf(.001,dt*5.),0.,1.)
 walker.get_node("Skeleton3D").stroll(-.49*sin(phase)*weight,phase,weight)
func place(w):
 if w.dungeon.index>=0 or w.shift.indoors():return ""
 if w.shift.active() and w.shift.step not in [w.shift.STREET,w.shift.LINK]:return ""
 var p=w.actors[0].p
 if p.distance_to(BOARD)<1.65:return "board"
 if p.distance_to(PORT)<1.65:return "port"
 if w.dungeon.gate(p)>=0:return "tunnel"
 if p.distance_to(FLAT)<1.35:return "home"
 return ""
func open(w,which):
 if which=="tunnel":
  trail.enter(w)
  return
 mode=which
 note=""
 cursor=0
 if which=="home":
  w.shift.pos=Vector2(2.7,1.6)
  w.shift.go(w,w.shift.VISIT)
  life.camera(w)
 w.screen("services")
func close(w):
 if remote:
  remote=false
  life.page(w,"rig")
  return
 if mode=="home":
  w.shift.go(w,resume)
  w.follow(w.actors[0].p,1.)
 mode=""
 w.screen("play")
func list_ids(w):
 if mode!="port":return [0,1,2]
 var ids=[]
 if w.shift.step==w.shift.LINK or (remote and resume==w.shift.LINK):ids.append(3)
 for i in 3:
  if accepted & (1<<i):ids.append(i)
 return ids
func activate(w,row):
 var ids=list_ids(w)
 if row<0 or row>ids.size():return
 if row==ids.size():
  close(w)
  return
 var i=ids[row]
 var en=int(w.lang.english)
 if mode=="board":
  accepted|=1<<i
  note=["Aceito. Escolha no terminal NEXUS.","Accepted. Select at a NEXUS terminal."][en]
 else:
  if remote:
   w.shift.go(w,resume)
   remote=false
  life.advance([2,3,5,2][i])
  mode=""
  w.mixer.cue("dash")
  if i==3:
   w.shift.go(w,w.shift.LOGIN)
  else:
   resume=w.shift.step
   running=i
   w.shift.go(w,w.shift.FREE)
   w.dungeon.switch(w,i)
  return
 w.mixer.cue("cash")
func leave(w):
 if running>=0:
  running=-1
  w.shift.go(w,resume)
 elif w.shift.active():w.shift.go(w,w.shift.LINK)
 w.dungeon.switch(w,-1)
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
 var x=w.size.x*.5 if mode!="home" else w.size.x-365.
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
  if where=="home":resume=w.shift.step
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
 var title={"board":["MURAL   /   ACEITAR","BOARD   /   ACCEPT"],"port":["NEXUS   /   CONECTAR","NEXUS   /   CONNECT"],"home":["412   /   MOBILIAR","412   /   FURNISH"]}[mode][en]
 if mode!="home":w.hud.draw_rect(Rect2(Vector2.ZERO,w.size),Color("020817a8"))
 var frame=Rect2(p-Vector2(343,129),Vector2(686,522))
 w.hud.draw_rect(frame,Color("071525f5"))
 w.hud.draw_rect(frame,w.C,false,2.)
 w.label(p-Vector2(0,90),title+"     •     %d CR"%w.gear.credits,22,w.C)
 if ids.is_empty():note=["Sem contratos. Visite o mural JOBS.","No contracts. Visit the JOBS board."][en]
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
   if mode=="board" and accepted & (1<<i):desc+=["   •   ACEITO","   •   ACCEPTED"][en]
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
 w.label(box.get_center(),{"tunnel":["EXPLORAR TÚNEL","EXPLORE TUNNEL"],"port":["TERMINAL NEXUS","NEXUS TERMINAL"],"board":["CONTRATOS","CONTRACTS"],"home":["CASA  /  412","HOME  /  412"]}[where][en],18,w.Y)
