extends RefCounted
const COST=[65,140,260,120,55,45]
const ITEMS=[["Monitor","Display"],["Geladeira","Fridge"],["Servidor","Server"],["Interface neural","Neural interface"],["Poltrona","Armchair"],["Luminária","Lamp"]]
const FEES=[350,60,85]
const BILLS=[["Aluguel","Rent"],["Energia","Power"],["Internet","Network"]]
const SITES=[Vector2(.32,-2.72),Vector2(3.52,-2.72),Vector2(1.85,-2.72),Vector2(3.55,-1.1),Vector2(-2.42,2.57),Vector2(-.82,2.57),Vector2(.79,2.57),Vector2(3.55,.48)]
const PAGES=["home","bills","decor","place","rig","journal"]
var hour=6
var fraction=0.
var due=[4,7,7]
var food=90
var energy=95
var built=false
var spots=[0,1,2,3,4,5]
var turns=[0,0,0,0,0,0]
var item=0
var preview=0
var rotation=0
var pieces=[]
var sleep_time=0.
func blocks(q,owned):
 for i in spots.size():
  if owned & (1<<i) and q.distance_to(SITES[spots[i]])<(.93 if i in [1,2,4] else .61):return true
 return false
func setup(w,k):
 var room=w.shift.home
 for key in ["panel","vendor","cabinet","terminal"]:
  pieces.append(k.metropolis.prop(room,key,Vector3.ZERO))
 k.part(0,-.76,0,.13,1.42,.13,k.EDGE,1)
 k.part(0,-1.4,0,.74,.12,.55,k.BLACK,3)
 k.finish(pieces[0],"monitor_stand")
 k.part(0,.34,0,1.08,.59,.93,k.BLACK,3)
 k.part(0,.64,0,.96,.22,.84,Color("984736"),3)
 k.part(0,1.,-.46,1.12,.98,.23,Color("804336"),3)
 for s in [-1,1]:k.part(s*.52,.67,0,.18,.53,1.,k.STEEL,3)
 pieces.append(k.finish(room,"flat_chair"))
 k.part(0,.05,0,.56,.1,.56,k.STEEL,1)
 k.part(0,.88,0,.072,1.7,.072,k.EDGE,1)
 k.part(0,1.69,0,.55,.41,.55,k.GOLD,1)
 k.part(0,1.94,0,.58,.09,.58,k.BLACK,1)
 pieces.append(k.finish(room,"flat_light"))
func restore(d,owned):
 sleep_time=0.
 hour=d.get("hour",6)
 fraction=d.get("fraction",0.)
 due=d.get("due",[4,7,7]).duplicate()
 food=d.get("food",90)
 energy=d.get("energy",95)
 built=d.get("built",false)
 spots=d.get("spots",[0,1,2,3,4,5]).duplicate()
 turns=d.get("turns",[0,0,0,0,0,0]).duplicate()
 refresh(owned)
func snapshot():
 return {hour=hour,fraction=fraction,due=due,food=food,energy=energy,built=built,spots=spots,turns=turns}
func day():return 1+floori(hour/24.)
func tick(dt):
 fraction+=dt
 if fraction>=120.:
  fraction-=120.
  advance(1)
func advance(hours,sleep=false):
 hour+=hours
 food=maxi(0,food-hours*(2 if sleep else 4))
 energy=100 if sleep else maxi(0,energy-hours*5)
func pace():
 return (1. if food>0 else .87)*(1. if energy>0 else .83)
func pay(w,cost):
 if w.gear.credits<cost:
  w.net.note=["Créditos insuficientes","Not enough credits"][int(w.lang.english)]
  return false
 w.gear.credits-=cost
 w.gear.dirty=true
 w.mixer.cue("cash")
 return true
func locate(i,slot,angle):
 var p=SITES[slot]
 pieces[i].position=Vector3(p.x,1.45 if i==0 else 0.,p.y)
 pieces[i].rotation.y=angle*PI*.5
func refresh(mask):
 for i in pieces.size():
  pieces[i].visible=bool(mask & (1<<i))
  locate(i,spots[i],turns[i])
func available(slot,mask):
 for i in spots.size():
  if i!=item and mask & (1<<i) and spots[i]==slot:return false
 return true
func camera(w):
 var look=w.shift.BASE+Vector3(2.17,.54,-2.17)
 w.cam.position=look+Vector3(7.2,12.,7.2)
 w.cam.look_at(look)
func ready_net():return built and day()<=due[1] and day()<=due[2]
func page(w,key):
 w.net.mode=key
 w.net.note=""
 w.net.cursor=0
func back(w):
 var n=w.net
 if n.mode=="home":n.close(w)
 elif n.mode=="place":
  refresh(n.owned)
  page(w,"decor")
 else:page(w,"home")
func rows(w):
 var n=w.net
 var en=int(w.lang.english)
 var result=[]
 match n.mode:
  "home":
   var price=12 if n.owned & 2 else 20
   result=[["Comer  •  +50 saciedade","Eat  •  +50 fullness"][en]+"   −%d CR"%price,["Dormir 8 h  •  Energia completa","Sleep 8 h  •  Full energy"][en],["Contas e aluguel","Rent and bills"][en],["Comprar e mover móveis","Buy and move furniture"][en],"NEXUS   /   "+["Terminal doméstico","Home terminal"][en],["Lyra  /  Evidências","Lyra  /  Evidence"][en]]
  "bills":
   for i in 3:
    var status=["Vence dia ","Due day "][en] if day()<=due[i] else ["Atrasada • dia ","Overdue • day "][en]
    result.append(BILLS[i][en]+"   %d CR   /   "%FEES[i]+status+str(due[i]))
  "decor":
   for i in ITEMS.size():
    result.append(ITEMS[i][en]+("   /   "+["Mover","Move"][en] if n.owned & (1<<i) else "   •   %d CR"%COST[i]))
  "place":result=[["Posição anterior","Previous spot"][en],["Próxima posição","Next spot"][en],["Girar 90°","Rotate 90°"][en],["Confirmar posição","Confirm position"][en]]
  "rig":
   for i in [0,2,3]:result.append(ITEMS[i][en]+("   ✓" if n.owned & (1<<i) else "   •   %d CR"%COST[i]))
   result.append(["Conectar","Connect"][en] if built else ["Montar terminal","Assemble terminal"][en])
  "journal":
   for i in 3:result.append(w.net.trail.title(i,en)+("   ✓" if n.trail.found & (1<<i) else "   ?"))
   if w.shift.case.evidence:result.append("8841.wav   ▷")
 result.append(["Sair","Exit"][en] if n.mode=="home" else ["Voltar","Back"][en])
 return result
func choose(w,i):
 var n=w.net
 var en=int(w.lang.english)
 if i==rows(w).size()-1:
  back(w)
  return
 match n.mode:
  "home":
   if i==0:
    if food>=100:n.note=["Já está satisfeito","Already full"][en]
    elif pay(w,12 if n.owned & 2 else 20):food=mini(100,food+50)
   elif i==1:
    advance(8,true)
    sleep_time=1.45
    w.shift.resident.rotation=Vector3(-PI*.5,0,0)
    w.shift.resident.position=w.shift.BASE+Vector3(-2.57,1.09,-.66)
    n.note=["Você dormiu 8 horas","You slept 8 hours"][en]
   else:page(w,["bills","decor","rig","journal"][i-2])
  "bills":
   if due[i]-day()>6:n.note=["Já paga","Already paid"][en]
   elif pay(w,FEES[i]):
    due[i]+=7
    n.note=["Pagamento registrado","Payment received"][en]
  "rig","decor":
   if n.mode=="rig":
    if i>=3:
     if n.owned & 13 != 13:n.note=["Instale os três componentes","Install all three components"][en]
     elif !built:
      built=true
      n.note=["Terminal montado","Terminal assembled"][en]
     elif !ready_net():n.note=["Regularize energia e internet","Pay overdue power and network bills"][en]
     else:
      n.remote=true
      n.open(w,"port")
     return
    i=[0,2,3][i]
   item=i
   preview=spots[i]
   rotation=turns[i]
   while !available(preview,n.owned):preview=(preview+1)%SITES.size()
   page(w,"place")
   pieces[i].show()
   locate(i,preview,rotation)
  "place":
   if i<2:preview=posmod(preview+(-1 if i==0 else 1),SITES.size())
   if i==2:rotation=(rotation+1)%4
   locate(item,preview,rotation)
   if !available(preview,n.owned):
    n.note=["Posição ocupada","Spot occupied"][en]
    return
   n.note=""
   if i==3:
    if !(n.owned & (1<<item)):
     if day()>due[0]:
      n.note=["Pague o aluguel atrasado","Pay overdue rent"][en]
      return
     if !pay(w,COST[item]):return
     n.owned|=1<<item
    spots[item]=preview
    turns[item]=rotation
    page(w,"rig" if item in [0,2,3] else "decor")
  "journal":
   if i==3:w.shift.case.play(w)
   else:n.note=n.trail.clue(i,en)
func rect(w,i):
 return Rect2(w.size.x-467,w.size.y*.5-183+58*i,423,50)
func tick_home(w,dt):
 if sleep_time<=0.:return
 sleep_time=maxf(0.,sleep_time-dt)
 if sleep_time<=0.:
  w.shift.interior(w,0.)
  camera(w)
func handle(w,e):
 if sleep_time>0.:return
 var n=w.net
 var total=rows(w).size()
 if e is InputEventScreenTouch and e.pressed:
  for i in total:
   if rect(w,i).has_point(e.position):
    choose(w,i)
    return
  if n.mode=="place":
   for j in SITES.size():
    if point(w,j).distance_to(e.position)<34:
     preview=j
     locate(item,j,rotation)
     n.note="" if available(j,n.owned) else ["Posição ocupada","Spot occupied"][int(w.lang.english)]
     return
 if e is InputEventJoypadButton and e.pressed:
  match e.button_index:
   JOY_BUTTON_DPAD_UP:n.cursor=posmod(n.cursor-1,total)
   JOY_BUTTON_DPAD_DOWN:n.cursor=(n.cursor+1)%total
   JOY_BUTTON_A:choose(w,n.cursor)
   JOY_BUTTON_B,JOY_BUTTON_START:back(w)
func point(w,j):return w.cam.unproject_position(w.shift.BASE+w.xyz(SITES[j],.13))
func status(en):
 return ("D%d   %02d:00   "%[day(),hour%24])+["Saciedade","Food"][en]+" %d    "%food+["Energia","Energy"][en]+" %d"%energy
func paint(w):
 var en=int(w.lang.english)
 var n=w.net
 var data=rows(w)
 var c=rect(w,0).get_center()
 var frame=Rect2(c-Vector2(228,151),Vector2(456,653))
 w.hud.draw_rect(frame,Color("061222f7"))
 w.hud.draw_rect(frame,w.C,false,2.)
 w.label(c-Vector2(0,113),"412    /    %d CR"%w.gear.credits,24,w.Y)
 w.label(c-Vector2(0,78),status(en),16)
 var hint=["Aluguel • dia ","Rent • day "][en]+str(due[0])
 if day()>due.min():hint=["Contas em atraso","Bills overdue"][en]
 if n.mode=="place":
  hint=ITEMS[item][en]+"   •   %d / 8"%(preview+1)
  for j in SITES.size():
   var p=point(w,j)
   var col=w.Y if j==preview else (w.C if available(j,n.owned) else w.R)
   w.hud.draw_circle(p,20.,w.D)
   w.hud.draw_arc(p,20.,0,TAU,24,col,2.)
   w.label(p,str(j+1),16,col)
 if n.mode=="decor":hint=["Geladeira reduz refeição para 12 CR","Fridge reduces meals to 12 CR"][en]
 if n.mode=="rig":hint=["Conjunto de três peças","Three required components"][en]
 w.label(c-Vector2(0,46),hint,16,w.Y)
 for i in data.size():
  var r=rect(w,i)
  w.hud.draw_rect(r,Color("14314c"))
  if i==n.cursor:w.hud.draw_rect(r,w.C,false,2.)
  w.label(r.get_center(),data[i],17)
 w.label(c+Vector2(0,428),n.note,15,w.Y)
 if sleep_time>0.:
  w.hud.draw_rect(Rect2(Vector2.ZERO,w.size),Color(.02,.04,.12,.8*sin(sleep_time*PI/1.45)))
  w.label(w.size*.5,["8 horas depois","8 hours later"][en],27)
