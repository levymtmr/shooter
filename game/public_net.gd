extends RefCounted
const Addr=preload("res://addresses.gd")
var FLAT=Addr.FLAT
var PORT=Addr.VEKTOR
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
		if s.step==s.VISIT:
			if s.pos.distance_to(s.desk)<1.68:return "home"
			if s.pos.distance_to(s.bedside)<1.48:return "bed"
			if life.built and s.pos.distance_to(life.SITES[life.spots[3]])<1.44:return "rig"
		else:
			for i in 2:
				if s.pos.distance_to(address.seats[i])<1.95:
					seat=i
					return "port"
		return ""
	return ""
func try_enter(w):
	var s=w.shift
	var i=address.entering(w.actors[0].p,w.axis[0])
	if i<0:return false
	if s.active() and s.step!=s.STREET and !(s.step==s.Case.RETURN_HOME and i==0):return false
	address.inside=1.
	w.mixer.cue("dash",-20.,.76)
	var entry=(s.home if i==0 else s.office).get_node("Entrada").position
	s.pos=Vector2(entry.x,entry.z)
	if s.step==s.Case.RETURN_HOME:
		s.case.interact(w,s,0)
	else:
		street=s.step
		if i==0:s.go(w,s.VISIT)
		else:s.go(w,s.LINK if street==s.STREET else s.WORK)
	return true

func exit_room(w):
	var s=w.shift
	var door=FLAT if s.step in [s.VISIT,s.LEAVE] else PORT
	w.dungeon.arrival=door
	if s.step in [s.LEAVE,s.Case.EXIT]:
		w.spawn()
		s.go(w,s.step+1)
	else:
		w.actors[0].p=door
		w.slide(w.actors[0],Vector2.ZERO)
		s.go(w,street)
	w.follow(door,1.)
	address.arrive(door==PORT)
	w.mixer.cue("dash",-20.,.58)

func open(w,which):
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
const SERVICES={
	"food":[["Onigiri","Rice ball",10,20],["Lámen","Ramen",20,50],["Menu completo","Full meal",32,90]],
	"clinic":[["Eletrólitos","Electrolytes",14,18],["Reposição IV","IV therapy",29,42],["Tratamento","Treatment",52,80]]
}
func purchase(w,row):
	var en=int(w.lang.english)
	var item=SERVICES[mode][row]
	var field="food" if mode=="food" else "energy"
	var gain=mini(item[3],100-life.get(field))
	if gain<=0:
		note=["Você já está no máximo","Already full"][en]
		return
	if !life.pay(w,item[2]):return
	life.set(field,life.get(field)+gain)
	note=item[en]+"   +"+str(gain)+"   •   −"+str(item[2])+" CR"

func list_ids(w):
	if mode in SERVICES:return [0,1,2]
	if w.shift.step==w.shift.LINK:return [3,0,1,2]
	return [0,1,2]
func activate(w,row):
	var ids=list_ids(w)
	if row<0 or row>ids.size():return
	if row==ids.size():
		close(w)
		return
	if mode in SERVICES:
		purchase(w,row)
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
	if s.step==s.LINK and s.elapsed<3.:line=["Bem-vindo ao seu primeiro turno.","Welcome to your first shift."][en]
	w.hud.draw_rect(Rect2(mid-218,78,436,42),w.D)
	w.label(Vector2(mid,99),line,18,w.Y)
	var action=place(w)
	if action=="":return
	var names={"home":["APARTAMENTO","APARTMENT"],"bed":["DESCANSO","REST"],"rig":["TERMINAL","TERMINAL"],"port":["MISSÕES","MISSIONS"]}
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
	var service=mode in SERVICES
	if service:
		title=w.gear.nearby+"    /    "+(["Alimentação","Food"][en]+" %d/100"%life.food if mode=="food" else ["Energia","Energy"][en]+" %d/100"%life.energy)
	w.hud.draw_rect(Rect2(Vector2.ZERO,w.size),Color("020817a8"))
	var frame=Rect2(p-Vector2(343,129),Vector2(686,522))
	w.hud.draw_rect(frame,Color("071525f5"))
	w.hud.draw_rect(frame,w.C,false,2.)
	w.label(p-Vector2(0,90),title+"     •     %d CR"%w.gear.credits,22,w.C)
	if !service:note=["Escolha a missão para conectar","Select a mission to connect"][en]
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
		if service:
			var item=SERVICES[mode][j]
			name=item[en]+"   •   %d CR"%item[2]
			desc="+%d "%item[3]+(["alimentação","food"][en] if mode=="food" else ["energia","energy"][en])
		elif i==3:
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
