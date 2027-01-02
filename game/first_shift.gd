extends RefCounted
enum {FREE, WAKE, COFFEE, RENT, CHANGE, LEAVE, STREET, VEKTOR, LINK, LOGIN, PURGE, FIX_A, FIX_B, FIX_C, CORE, SCAN, ASK, ANSWER, HIDE, SHOCK, REPORT}
const Case=preload("res://no_record.gd")
const DONE=Case.DONE
const VISIT=DONE+1
const WORK=DONE+2
const Addr=preload("res://addresses.gd")
var case=Case.new()
func target():return Case.TARGETS.get(step,POINTS.get(step))
func options():return Case.BUTTONS.get(step,QUESTIONS if step==ASK else [])
func count_buttons():return maxi(1,options().size())
func on_street():return step in [STREET,LINK] or Case.MARKERS.has(step)
const BASE=Vector3(0,135,0)
const STOP=Addr.VEKTOR
const POINTS={COFFEE:Vector2(1,-1),CHANGE:Vector2(-3,2),LEAVE:Addr.EXIT,STREET:STOP,LINK:Addr.SEATS[0],FIX_A:Vector2(-5,-3.37),FIX_B:Vector2(5,-3.37),FIX_C:Vector2(5,3.37),CORE:Vector2(0,-6),SCAN:Vector2(-2,-7)}
const GOALS={
 COFFEE:["Prepare seu café","Make coffee"],
 CHANGE:["Troque de roupa no armário","Get dressed at the locker"],
 LEAVE:["Saia pela porta","Leave through the door"],
 STREET:["Rua Norte  •  Siga para leste até a Vektor","North St  •  Walk east to Vektor"],
 LINK:["Escolha a missão no terminal NEXUS","Select a job at a NEXUS terminal"],
 PURGE:["Elimine os processos corrompidos","Clear the corrupted processes"],
 FIX_A:["Restaure o terminal  1 / 3","Restore terminal  1 / 3"],
 FIX_B:["Restaure o terminal  2 / 3","Restore terminal  2 / 3"],
 FIX_C:["Restaure o terminal  3 / 3","Restore terminal  3 / 3"],
 CORE:["Reinicie o núcleo","Restart the core"],
 SCAN:["Examine a anomalia","Scan the anomaly"]}
# Speaker, two lines in each language, action.
const SCRIPT={
 WAKE:["06:42   /   412","Primeira manhã no meu canto do Distrito 07.","O colchão chegou ontem. O resto pode esperar.","First morning in my own place in District 07.","The mattress came yesterday. The rest can wait.","Levantar","Get up"],
 RENT:["07:05   /   VEKTOR","Meu primeiro turno na Vektor começa às oito.","Vou escolher o serviço na estação de conexão.","My first shift at Vektor starts at eight.","I can pick a job at the neural station.","Ver contas","Check bills"],
 VEKTOR:["VEKTOR    /    NEXUS","Bem-vindo ao seu primeiro turno.","Use uma estação e selecione a ordem 8841.","Welcome to your first shift.","Use either station and select work order 8841.","Continuar","Continue"],
 ASK:["NEXUS   /   ID  NULL   •   ORIGEM  NULL","Você consegue me ver?","Faz tanto tempo que ninguém responde.","Can you see me?","It's been so long since anyone answered."],
 HIDE:["LYRA   /   01","Tem alguém atrás de você.","Por favor… não deixa eles me encontrarem.","There's someone behind you.","Please… don't let them find me.","Olhar para trás","Look behind you"],
 SHOCK:["NEXUS   /   8841","PROTOCOLO DE CONTENÇÃO","Sinal neural instável. Desconexão forçada.","CONTAINMENT PROTOCOL","Unstable neural signal. Forced disconnect.","Despertar","Wake up"],
 REPORT:["VEKTOR   /   08:19","O supervisor confere a gravação. Só você entrou.","No cache, uma voz. “Você consegue me ver?”","Your supervisor checks the log. Only you signed in.","A voice in the cache. “Can you see me?”","Concluir  •  +160 CR","Finish  •  +160 CR"]}
const QUESTIONS=[["Quem é você?","Who are you?"],["Onde está seu corpo?","Where is your body?"],["Como entrou aqui?","How did you get in?"]]
const REPLIES=[
 ["Lyra. Acho que esse é meu nome.","Você pode procurar por mim lá fora?","Lyra. I think that's my name.","Will you look for me out there?"],
 ["Me chamo Lyra. Lembro de uma janela vermelha.","Quando você sai daqui, acorda? Eu nunca acordo.","I'm Lyra. I remember a red window.","Do you wake up when you leave? I never do."],
 ["Sou Lyra. Sempre estive aqui.","Se existe uma saída, nunca encontrei.","I'm Lyra. I've always been here.","If there's a way out, I never found it."]]
var step=FREE
var choice=0
var pos=Vector2(-1.7,0)
var home
var office
var lyra
var resident
var staff=[]
var domestic=false
var login_yaw=0.
const LINK_TIME=2.8
var uniform
var nodes=[]
var elapsed=0.
var stride=0.
var selected=0
var bills=false
func active():return step>FREE and step!=DONE
func indoors():return at_home() or step in [WAKE,COFFEE,RENT,CHANGE,LEAVE,VEKTOR,WORK,LINK,LOGIN,REPORT,Case.LOG,Case.TRACE,Case.EXIT]
func at_home():return (step==LOGIN and domestic) or step in [VISIT,Case.DESK,Case.TALK,Case.REACTION,Case.AFTER]
func modal():return (step>=Case.LOG and step<DONE and !Case.TARGETS.has(step)) or SCRIPT.has(step) or step==ANSWER
func setup(w,k):
 home=room(w,k,false)
 office=room(w,k,true)
 resident=k.citizen(w,0)
 uniform=k.citizen(w,2)
 lyra=k.citizen(w,1)
 var mat=ShaderMaterial.new()
 mat.shader=preload("res://signal_loss.gdshader")
 mat.set_shader_parameter("skin_map",lyra.mesh.surface_get_material(0).albedo_texture)
 lyra.material_override=mat
 lyra.position=w.xyz(POINTS[SCAN])
 for i in range(FIX_A,CORE+1):
  var point=POINTS[i]
  var console=k.metropolis.prop(w,"terminal",w.xyz(point),PI if point.y>0 else 0.,50.)
  nodes.append(console)
 case.setup(w,k,office,home)
 sync(w)

func room(w,k,work):
 var root=Node3D.new()
 w.add_child(root)
 root.position=BASE
 var trim=k.ICE if work else k.GOLD
 var wall=Color("27364a") if work else Color("51414a")
 for i in 9:
  for j in 7:k.part(i-4,-.1,j-3,.994,.2,.992,wall if (i+j)%3 else k.STEEL)
 for i in 9:
  k.part(i-4,1.6,-3.5,.98,3.2,.16,k.BLACK,3)
  k.part(i-4,2.88,-3.38,.94,.07,.06,trim)
  k.part(i-4,.18,-3.38,.92,.05,.09,k.ICE)
  for j in 4:k.part(i-4,1.5+.29*j,-3.38,.86,.22,.04,Color("305872") if j!=2 else Color("386f91"))
 for i in 7:
  k.part(-4.48,1.5,i-3,.14,3,.99,wall)
  k.part(-4.36,2.68,i-3,.06,.045,.94,trim)
  k.part(4.45,.16,i-3,.1,.32,.99,k.STEEL)
 for x in [-3,0,3]:
  k.part(x,.08,3.44,2.96,.14,.08,k.BLACK)
  k.part(x,.16,3.44,2.6,.03,.05,trim)
 if work:
  for x in [-3.72,3.62]:
   k.metropolis.prop(root,"cabinet",Vector3(x,0,-2.64)).scale=Vector3.ONE*.86
  w.net.address.sign_at(root,"V E K T O R    /    N E U R A L    S Y S T E M S",Vector3(0,2.72,-3.23),k.ICE,.0039)
  for i in 2:
   var x=Addr.SEATS[i].x
   k.metropolis.prop(root,"panel",Vector3(x,1.65,-2.98))
   k.metropolis.prop(root,"terminal",Vector3(x+.94,0,-1.55))
   k.metropolis.prop(root,"link_seat",w.xyz(Addr.SEATS[i])).scale=Vector3(.94,.77,.85)
   var z=.62+i*1.82
   var height=.79 if i==0 else .97
   k.metropolis.prop(root,"desk",Vector3(-3.83,0,z),PI*.5).scale.y=height/.92
   if i==0:
    k.metropolis.prop(root,"task_seat",Vector3(-3.03,0,z),PI*.5).scale.y=.82
    k.metropolis.prop(root,"display",Vector3(-4.,height,z),PI*.5)
    k.metropolis.prop(root,"keyboard",Vector3(-3.54,height,z),PI*.5)
   else:
    k.metropolis.prop(root,"laptop",Vector3(-3.66,height,z),PI*.5)
   var worker=k.citizen(root,i)
   worker.position=Vector3(-3.13,0,z)
   worker.rotation.y=PI
   staff.append(worker.get_node("Skeleton3D"))
   w.net.address.sign_at(root,"NEXUS   //   0"+str(i+1),Vector3(x+.94,1.12,-1.37),trim,.0011)
   var tag=w.net.address.sign_at(root,"NEXUS   0"+str(i+1),Vector3(x,2.39,-1.84),trim,.0047)
   tag.billboard=BaseMaterial3D.BILLBOARD_ENABLED
 else:
  k.metropolis.prop(root,"bed",Vector3(-3,0,-1.66))
  k.metropolis.prop(root,"wardrobe",Vector3(-3.91,0,2),PI*.5)
  k.metropolis.prop(root,"table",Vector3(1,0,-.88))
  k.metropolis.prop(root,"laptop",Vector3(1.29,1.04,-.95),-.19)
  k.metropolis.prop(root,"lamp",Vector3(1.96,1.04,-.96)).scale=Vector3.ONE*.78
  for x in [.62]:
   k.part(x,1.15,-.88,.19,.23,.19,k.EDGE,1)
   k.part(x,1.27,-.88,.16,.015,.16,k.BLACK,1)
  for i in 2:
   k.part(-.98,.34+i*.7,-2.8,.82,.68,.72,Color("946342"),3)
   k.part(-.98,.69+i*.7,-2.8,.09,.02,.69,k.EDGE)
 w.net.address.door(k,root,trim,"work" if work else "flat")
 k.finish(root,"shift_office" if work else "shift_home")
 return root

func sync(w):
 if step!=LOGIN:
  resident.get_node("Skeleton3D").reset_bone_poses()
  uniform.get_node("Skeleton3D").reset_bone_poses()
 case.sync(w,step)
 home.visible=at_home() or step in [WAKE,COFFEE,RENT,CHANGE,LEAVE]
 office.visible=!home.visible and step in [VEKTOR,WORK,LINK,LOGIN,REPORT,Case.LOG,Case.TRACE,Case.EXIT]
 resident.visible=home.visible
 uniform.visible=office.visible
 lyra.visible=step in [SCAN,ASK,ANSWER,HIDE]
 for i in nodes.size():nodes[i].visible=step>=PURGE and step<=FIX_A+i
 if indoors():interior(w,0.)
 elif lyra.visible and modal():close_up(w)
 if w.net.walker:w.net.sync(w)

func go(w,next):
 domestic=next==LOGIN and step==VISIT
 if next==LOGIN:login_yaw=resident.rotation.y if domestic else uniform.rotation.y
 step=next
 elapsed=0.
 selected=0
 w.screen("play")
 sync(w)

func start(w):
 pos=Vector2(-1.45,-.26)
 choice=0
 bills=false
 case.reset()
 w.net.restore({})
 go(w,WAKE)
 w.mixer.cue("cash",-19.,.75)

func snapshot(w):return [step,pos,choice,bills,case.snapshot(),w.net.snapshot()]
func restore(w,data):
 step=data[0]
 domestic=false
 pos=data[1]
 choice=data[2]
 bills=data[3]
 case.reset(data[4] if data.size()>4 else {})
 w.net.restore(data[5] if data.size()>5 else {})
 if step in [VEKTOR,LINK] and (data.size()<=5 or !data[5].has("street")):
  w.net.street=STREET
  pos=Addr.ENTRY
 if data.size()<6:
  if step in [Case.REACTION,Case.AFTER]:step=Case.TALK
  if step==LINK:
   w.actors[0].p=STOP
   w.slide(w.actors[0],Vector2.ZERO)
   w.follow(STOP,1.)
 if step==Case.LOG and data.size()==4:
  # Legacy completion could be saved mid-expedition. Resume after returning.
  if w.dungeon.index>=0:
   case.pending=true
   step=DONE
  else:pos=Vector2(1,0)
 elapsed=0.
 selected=0
 sync(w)

func interior(w,dt):
 var body=uniform if uniform.visible else resident
 var v=w.axis[0] if !modal() and step!=LOGIN else Vector2.ZERO
 for d in [Vector2(v.x,0),Vector2(0,v.y)]:
  var q=(pos+d*dt*3.7).clamp(Vector2(-3.87,-2.83),Vector2(3.67,3.05))
  if home.visible:
   if (q.x< -1.57 and q.y<.24) or (q.x< -3.21 and q.y>.72):continue
   if (q.x> -.42 and q.x<2.42 and q.y< -.22) or (q.x>2.6 and q.y< -1.64):continue
   if w.net.life.blocks(q,w.net.owned):continue
  elif q.y< -.58 or (q.x< -2.48 and q.y> -.52):continue
  pos=q
 var can_exit=step in [LEAVE,VISIT,WORK,LINK,Case.EXIT]
 w.net.address.animate_inside(pos,dt,can_exit)
 if can_exit and dt>0. and w.net.address.exiting(pos,v):
  w.net.exit_room(w)
  return
 var face=Vector2(1,-1.85)-pos

 body.rotation.x=0.
 body.position=BASE+w.xyz(pos)
 if v.length()>.05:body.rotation.y=-v.angle()
 elif home.visible:body.rotation.y=-face.angle()
 if step==WAKE:
  body.rotation=Vector3(-PI*.5,0,0)
  body.position=BASE+Vector3(-2.57,1.09,-.66)
 if office.visible:
  for i in staff.size():staff[i].console_pose(1.-i,w.clock+i*2.,true)
 var rig=body.get_node("Skeleton3D")
 var seat=BASE
 var yaw=0.
 if step==LOGIN:
  var chair=w.net.life.pieces[4] if domestic else null
  seat=chair.global_position if domestic else BASE+w.xyz(Addr.SEATS[w.net.seat])
  yaw=chair.rotation.y if domestic else 0.
  var forward=Vector3(sin(yaw),0,cos(yaw))
  var approach=1. if domestic else smoothstep(0.,.85,elapsed)
  var sit=smoothstep(.94,1.84,elapsed)
  body.position=body.position.lerp(seat+forward*.54,approach)-forward*(.24 if domestic else .32)*sit
  body.rotation.y=lerp_angle(login_yaw,yaw-PI*.5,smoothstep(.48,1.03,elapsed))
  if elapsed<.85 and !domestic:rig.stroll(.32*sin(elapsed*12.),elapsed*12.,1.-approach)
  else:rig.console_pose(sit,elapsed)
 else:
  stride+=dt*9.*v.length()
  rig.stroll(-.42*sin(stride)*v.length(),stride,v.length())
 var look=BASE+w.xyz(pos*.54,.68)
 if at_home() and modal():look=BASE+Vector3(1.33,.44,-.26)
 if step==WAKE:look=BASE+Vector3(-1.45,.5,-.8)
 if step==VEKTOR:look=BASE+Vector3(0,.62,-.47)
 if step in [WORK,LINK,VISIT]:look=BASE+w.xyz(pos*.27,1.04)
 var zoom=(8.6 if at_home() else 9.8) if modal() else 14.
 if step in [WORK,LINK,VISIT,VEKTOR]:zoom=16.5
 var offset=Vector3(.49,.72,.49)
 if step==LOGIN:
  var focus=1. if domestic else smoothstep(0.,1.45,elapsed)
  look=(BASE+w.xyz(pos*.27,1.04)).lerp(seat+Vector3(0,.81,.12),focus)
  zoom=lerpf(16.5,5.,focus)
  offset=offset.lerp(Vector3(.68,.44,.66).rotated(Vector3.UP,yaw),focus)
 w.cam.position=look+offset*(zoom+maxf(0.,2.-elapsed) if step==WAKE else zoom)
 w.cam.look_at(look)

func close_up(w):
 var look=lyra.position+Vector3.UP*1.05
 w.cam.position=look+Vector3(3.2,2.2,3.2)
 w.cam.look_at(look)
 lyra.rotation.y=-PI*.25

func tick(w,dt):
 elapsed+=dt
 if indoors():interior(w,dt)
 if lyra.visible:
  lyra.get_node("Skeleton3D").stroll(.05*sin(w.clock*2.),w.clock,0.)
  if step==SCAN:lyra.rotation.y=PI*.5
 if step==LOGIN and elapsed>=LINK_TIME:
  var side=w.net.running>=0
  w.dungeon.switch(w,w.net.running if side else 0)
  go(w,FREE if side else PURGE)
  return true
 if step==PURGE and w.loot.cleared:go(w,FIX_A)
 return indoors() or modal()

func near(w):
 if step in [VISIT,WORK,LEAVE,STREET,Case.EXIT,Case.RETURN_HOME]:return false
 if target()==null:return false
 var p=pos if indoors() else w.actors[0].p
 return p.distance_to(target())<1.85

func use(w,index=0):
 if !modal() and !near(w):return
 if step>=Case.LOG:
  case.interact(w,self,index)
  return
 match step:
  RENT:
   if !bills:
    bills=true
    w.mixer.cue("cash")
    return
  COFFEE:w.net.life.food=100
  VEKTOR:
   pos=Addr.ENTRY
  LINK:
   w.net.open(w,"port")
   return
  FIX_A,FIX_B,FIX_C,CORE:
   w.mixer.cue("reload")
   w.impacts.burst(w.xyz(POINTS[step],1.),Vector3.UP,12,w.impacts.BLUE)
  ASK:choice=index
  HIDE:w.mixer.cue("blast")
  SHOCK:
   w.dungeon.switch(w,-1)
   pos=Vector2(1,0)
  REPORT:
   w.gear.earn(160)
   w.mixer.cue("cash")
   w.focus=w.actors[0].p
   w.follow(w.focus,1.)
 go(w,step+1)

func button(w,i):
 var count=count_buttons()
 if count==1:return w.gear.shop(w)
 var center=w.size.x*.5+(i-(count-1)*.5)*220.
 return Rect2(center-106,w.size.y-100,212,62)

func handle(w,e):
 if w.state!="play" or !active():return false
 if step==LOGIN:return true
 if e is InputEventJoypadButton and e.pressed:
  if e.button_index==JOY_BUTTON_START:return false
  if count_buttons()>1 and e.button_index in [JOY_BUTTON_DPAD_LEFT,JOY_BUTTON_DPAD_RIGHT]:
   selected=posmod(selected+(1 if e.button_index==JOY_BUTTON_DPAD_RIGHT else -1),count_buttons())
   return true
  if e.button_index==JOY_BUTTON_A and (modal() or near(w)):
   use(w,selected)
   return true
  if indoors():return true
 if e is InputEventScreenTouch and e.pressed:
  if e.position.y<95 and e.position.x>w.size.x-185:
   w.screen("pause")
   return true
  if modal() or near(w):
   for i in count_buttons():
    if button(w,i).has_point(e.position):
     use(w,i)
     return true
  if indoors():
   if w.sticks[0]<0:
    w.sticks[0]=e.index
    w.origin[0]=e.position
   return true
  if w.gear.shop(w).has_point(e.position) and w.loot.cleared:return true
 return modal()

func paint(w):
 var mid=w.size.x*.5
 var en=int(w.lang.english)
 var hud=w.hud
 if indoors() or modal():
  w.label(Vector2(w.size.x-106,42),"II   PAUSA")
  var title="VEKTOR   /   8841" if office.visible else ("NEXUS   /   01" if !home.visible else ("PROLOGUE   /   07" if en else "PRÓLOGO   /   07"))
  if step==LOGIN:title="N E X U S"
  if step in [VISIT,WORK,LINK]:title="HAB   /   412" if step==VISIT else "VEKTOR   /   NEXUS"
  elif step>=Case.LOG:title="02  /  NO RECORD" if en else "02  /  SEM REGISTRO"
  hud.draw_rect(Rect2(mid-124,18,248,46),Color("051320de"))
  w.label(Vector2(mid,42),title,21,w.C)
 if step==LOGIN:
  hud.draw_rect(Rect2(Vector2.ZERO,w.size),Color(.01,.08,.12,smoothstep(2.18,LINK_TIME,elapsed)))
  for i in 14:
   var y=fposmod(i*53.+elapsed*380.,w.size.y)
   hud.draw_line(Vector2(0,y),Vector2(w.size.x,y),Color(.1,.9,1,.15),1.)
  w.label(w.size*Vector2(.5,.87),"N E X U S    /    %02d%%"%mini(100,int(elapsed*101./LINK_TIME)),31,w.C)
  return
 if step==WAKE and elapsed<1.5:hud.draw_rect(Rect2(Vector2.ZERO,w.size),Color(0,0,0,1.-elapsed/1.5))
 if step==SHOCK and elapsed<.45:hud.draw_rect(Rect2(Vector2.ZERO,w.size),Color(.2,.79,1.,.7-elapsed))
 if modal():
  var line=case.line(step,en) if step>=Case.LOG else SCRIPT.get(step,[])
  if step==ANSWER:line=["LYRA"]+REPLIES[choice]+["Continuar","Continue"]
  if step==RENT and bills:line=["HABITAT   /   350 CR","Aluguel em três dias. Turno às 08:00.","Minha jaqueta está no armário.","Rent due in three days. Shift starts at 08:00.","My jacket is in the locker.","Guardar celular","Put phone away"]
  var panel=Rect2(mid-343,w.size.y-251,686,229)
  hud.draw_rect(panel,Color("040e1aed"))
  w.glass.panel(hud,panel)
  var anchor=Vector2(mid,panel.position.y+29)
  w.label(anchor,line[0],18,w.Y if home.visible else w.C)
  for j in 2:w.label(anchor+Vector2(0,40+30*j),line[1+en*2+j],19)
  if step==Case.PLAYBACK:
   var ratio=clampf(elapsed/3.,0.,1.)
   for j in 80:
    var x=mid-200+j*5
    var h=2.+absf(sin(j*1.17)*cos(j*.31))*9.
    hud.draw_line(Vector2(x,panel.position.y+130-h),Vector2(x,panel.position.y+130+h),w.C if j<ratio*80 else Color("486282"),3.)
  for i in count_buttons():
   var rect=button(w,i)
   w.glass.panel(hud,rect)
   hud.draw_rect(rect,w.Y if selected==i else w.C,false,2.)
   w.label(rect.get_center(),options()[i][en] if !options().is_empty() else line[5+en],16)
  return
 if indoors():w.glass.stick(hud,w.origin[0] if w.sticks[0]>=0 else Vector2(176,w.size.y-150),w.axis[0].rotated(w.YAW)*70)
 if step in [VISIT,WORK,LINK]:
  w.net.indoor_hud(w)
  return
 var banner=Rect2(mid-198,82,396,45)
 hud.draw_rect(banner,Color("051320ec"))
 w.label(banner.get_center(),Case.TASKS.get(step,GOALS.get(step))[en],18,w.Y)
 if step==PURGE:
  if elapsed<8.:w.label(Vector2(mid,150),["Mova à esquerda  •  Arraste à direita para atirar","Move on the left  •  Drag on the right to fire"][en],16)
  return
 var anchor3=w.xyz(target(),1.65)
 if indoors():anchor3+=BASE
 var pt=w.cam.unproject_position(anchor3)
 var tip=pt.clamp(Vector2(42,142),w.size-Vector2(42,130))
 var dir=(pt-tip).normalized() if pt!=tip else Vector2.DOWN
 hud.draw_colored_polygon(PackedVector2Array([tip,tip-dir*20+dir.orthogonal()*10,tip-dir*20-dir.orthogonal()*10]),w.Y)
 if near(w) and w.net.place(w)=="":
  var rect=button(w,0)
  hud.draw_rect(rect,w.D)
  w.glass.panel(hud,rect)
  w.label(rect.get_center(),["INTERAGIR","INTERACT"][en],19,w.Y)
