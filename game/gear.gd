extends RefCounted

const PERIOD=[.105,1./15.,.2]
const TABS=["ARMAS","ARMADURAS","MELHORIAS"]
const ITEMS=[
 ["Vetor 07","1 dano  •  9,5 tiros/s",0],
 ["Pulso VX","1 dano  •  15 tiros/s",120],
 ["Órbita M3","4 danos  •  5 tiros/s",300],
 ["Macacão","7 de dano recebido por tiro",0],
 ["Malha de carbono","5 de dano recebido por tiro",140],
 ["Titânio","3 de dano recebido por tiro",340],
 ["Pente estendido","+15 balas por pente",90],
 ["Servo de recarga","Recarga em 0,75 s",150],
 ["Propulsor","Esquiva a cada 1,4 s",180]
]
const FILE="user://equipamento.cfg"
const BG=Color("0b1428")
const TILE=Color("192945")
const INK=Color("091222ef")
const FAINT=Color("a5bbd5")
var credits=0
var owned=[0,3]
var equipped=[0,3]
var tab=0
var nearby=""
var notice=""
var dirty=false
var delay=0.
var reward=0
var flash=0.
var path=FILE

func restore():
 var cfg=ConfigFile.new()
 if cfg.load(path)!=OK:return
 credits=maxi(0,cfg.get_value("gear","credits",0))
 for id in cfg.get_value("gear","owned",[]):
  if id in range(9) and !owned.has(id):owned.append(id)
 for slot in 2:
  var id=cfg.get_value("gear",str(slot),slot*3)
  if owned.has(id) and int(id/3)==slot:equipped[slot]=id

func flush():
 if !dirty:return
 var cfg=ConfigFile.new()
 cfg.set_value("gear","credits",credits)
 cfg.set_value("gear","owned",owned)
 for slot in 2:cfg.set_value("gear",str(slot),equipped[slot])
 dirty=cfg.save(path)!=OK
 delay=1.
 if dirty:notice="Falha ao salvar. Tentando novamente."

func earn(amount):
 credits+=amount
 reward=amount+(reward if flash>0 else 0)
 flash=1.
 if !dirty:delay=.8
 dirty=true

func tick(w,dt):
 flash=maxf(0.,flash-dt)
 if dirty:
  delay-=dt
  if delay<=0:flush()
 nearby=""
 if w.dungeon.index>=0:return
 var p=w.actors[0].p
 for block in w.blocks:
  if p.distance_squared_to(block[1]+Vector2(0,6.25))<6.25:
   nearby=block[3]
   break

func capacity():
 return 45 if owned.has(6) else 30

func apply(w):
 for i in 4:w.attachments[i].visible=equipped.has([1,2,4,5][i])
 w.times[4]=.75 if owned.has(7) else 1.2
 w.times[1]=1.4 if owned.has(8) else 2.

func bag(w):
 return Rect2(w.size.x-435,10,234,55)
func shop(w):
 return Rect2(w.size.x*.5-126,w.size.y-92,252,65)
func close_rect(mid):
 return Rect2(mid+Vector2(302,-260),Vector2(136,56))
func category(mid,i):
 return Rect2(mid+Vector2(-438+i*296,-178),Vector2(284,58))
func row(mid,i):
 return Rect2(mid+Vector2(-438,-103+i*104),Vector2(876,92))

func touch(w,p):
 if w.state=="play":
  if !nearby.is_empty() and shop(w).has_point(p):
   w.screen("shop")
  elif bag(w).has_point(p):
   w.screen("bag")
  else:return false
  tab=0
  notice=""
  return true
 if w.state not in ["shop","bag"]:return false
 var mid=w.size*.5
 if close_rect(mid).has_point(p):
  w.screen("play")
  return true
 for i in 3:
  if category(mid,i).has_point(p):
   tab=i
   notice=""
   break
  if row(mid,i).has_point(p):
   select(w,tab*3+i)
   break
 return true

func select(w,id):
 var cost=ITEMS[id][2]
 if !owned.has(id):
  if w.state!="shop" or nearby.is_empty():
   notice="Visite uma loja para comprar este item."
   return
  if credits<cost:
   notice="Faltam %d CR para esta compra."%(cost-credits)
   return
  credits-=cost
  w.mixer.cue("cash",-12.)
  owned.append(id)
  notice="Compra concluída  •  "+ITEMS[id][0]
 elif id>=6 or equipped.has(id):return
 else:notice="Equipado  •  "+ITEMS[id][0]
 if id<6:equipped[int(id/3)]=id
 apply(w)
 dirty=true
 flush()

func overlay(w):
 var hud=w.hud
 var button=bag(w)
 hud.draw_rect(button,INK)
 w.label(button.get_center(),"MOCHILA   •   %d CR"%credits,18,w.Y)
 if flash>0:w.label(button.get_center()+Vector2(0,47),"+%d CR"%reward,19,w.Y)
 if !nearby.is_empty():
  hud.draw_rect(shop(w),w.Y)
  w.label(shop(w).get_center(),"LOJA   /   "+nearby,18,BG)

func paint(w):
 var hud=w.hud
 var mid=w.size*.5
 var buying=w.state=="shop"
 hud.draw_rect(Rect2(Vector2.ZERO,w.size),Color("030819bb"))
 hud.draw_rect(Rect2(mid-Vector2(464,284),Vector2(928,568)),BG)
 hud.draw_line(mid-Vector2(464,284),mid+Vector2(464,-284),w.C,3)
 w.label(mid+Vector2(-252,-232),nearby if buying else "INVENTÁRIO",31)
 w.label(mid+Vector2(132,-232),"%d CR"%credits,25,w.Y)
 hud.draw_rect(close_rect(mid),TILE)
 w.label(close_rect(mid).get_center(),"VOLTAR",18)
 for i in 3:
  var button=category(mid,i)
  hud.draw_rect(button,w.C if tab==i else TILE)
  w.label(button.get_center(),TABS[i],18,BG if tab==i else w.C)
  var id=tab*3+i
  var item=ITEMS[id]
  var line=row(mid,i)
  var y=line.get_center().y
  var active=equipped.has(id) or (id>=6 and owned.has(id))
  hud.draw_rect(line,TILE)
  hud.draw_rect(Rect2(line.position,Vector2(5,92)),w.C if active else FAINT)
  w.label(Vector2(mid.x-216,y-14),item[0],23)
  w.label(Vector2(mid.x-216,y+16),item[1],17,FAINT)
  var action="COMPRAR   %d CR"%item[2] if buying else "NA LOJA   •   %d CR"%item[2]
  if owned.has(id):action="EQUIPAR"
  if active:action="ATIVO" if id>=6 else "EQUIPADO"
  var color=w.C if owned.has(id) else (w.Y if buying else FAINT)
  w.label(Vector2(mid.x+268,y),action,19,color)
 var hint="Toque no item para comprar e ativar." if buying else "Aproxime-se da entrada de uma loja para comprar."
 w.label(mid+Vector2(0,241),notice if notice else hint,18,w.Y if notice else FAINT)
