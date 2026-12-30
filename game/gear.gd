extends RefCounted

const Relic=preload("res://relic.gd")
var worn=Relic.EMPTY.duplicate()
var bonus=[0,0,0,0,0,0]
func wearing(id):
 return id>=0 and (id in equipped or id in worn)
func slots():
 return equipped+worn
func wear(w,id,target=-1):
 if !Relic.valid(id) or !owned.has(id):return
 var index=Relic.kind(id)
 var taking_off=id in worn
 var grid=pack.layout.duplicate()
 if taking_off:
  index=worn.find(id)
  if !pack.insert(id,grid):
   notice="Sem espaço na mochila"
   return
 else:
  if index==4:
   if target==8 or (target<0 and worn[4]>=0 and worn[6]<0):index=6
  if target>=0 and target!=index+2:return
  grid.erase(id)
  if worn[index]>=0 and !pack.insert(worn[index],grid):
   notice="Sem espaço para a troca"
   return
 worn[index]=-1 if taking_off else id
 pack.layout=grid
 apply(w)
 w.hp=mini(w.hp,growth.life())
 pending=-1
 notice="Guardado" if taking_off else "Equipado"
 dirty=true
 flush()
 w.mixer.cue("reload",-16.,1.4)

const SPECIAL=[
 ["Escopeta • Brasa","7 fragmentos × 2  /  8 cartuchos",180,.65,2,8,1.55],
 ["Metralhadora • Turbina","2 dano  /  15 tiros/s  /  60 balas",260,.067,2,60,2.15],
 ["Precisão • Prisma","18 dano  /  perfura  /  5 balas",340,1.05,18,5,1.85],
 ["Lança-foguetes • Vulcão","26 dano radial  /  3 foguetes",450,1.32,26,3,2.4]
]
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
var growth=preload("res://growth.gd").new()
var pack=preload("res://pack.gd").new()
const ART=preload("res://items.svg")
func sprite(h,id,r):
 if Relic.valid(id):
  Relic.icon(h,id,r,color(id))
  return
 var gun=slot_of(id)==0
 var crop=Rect2((id%5)*240,int(id/5)*192,240,192)
 if gun:
  crop.position.y+=24
  crop.size.y=132
 var ratio=crop.size.x/crop.size.y
 var width=minf(r.size.x,r.size.y*ratio)
 var size=Vector2(width,width/ratio)
 h.draw_texture_rect_region(ART,Rect2(r.get_center()-size*.5,size),crop)
func color(id):
 if Relic.valid(id):return Loot.COLORS[Relic.tier(id)]
 return Loot.COLORS[Loot.tier_of(id)] if id>=9 and id<19 else (Color("ffbb53") if id>=19 else Color("60e4e3"))
func rarity(id):
 if Relic.valid(id):return Loot.TIERS[Relic.tier(id)]
 return Loot.TIERS[Loot.tier_of(id)] if id>=9 and id<19 else ("ESPECIAL" if id>=19 else "URBANO")
func description(id):
 if Relic.valid(id):return "  •  ".join(Relic.lines(id))
 if id>=19:return SPECIAL[id-19][1]
 if id<9:return ITEMS[id][1]
 var info=Loot.DATA[id-9]
 return "%d dano  /  %.1f tiros/s"%[info[2],1./info[3]] if slot_of(id)==0 else "%d dano recebido"%info[2]
func rating(id):
 if id>=19:return SPECIAL[id-19][4]
 if id>=9:return Loot.DATA[id-9][2]
 return [1,1,4,7,5,3][id]
func comparison(id):
 if id in equipped:return "EQUIPADO"
 if slot_of(id)==2:return "Melhoria permanente"
 var delta=rating(id)-rating(equipped[slot_of(id)])
 return "%+d dano por impacto"%delta if slot_of(id)==0 else "%+d defesa"%-delta
var world_seed=randi()
var found=[]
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
const Loot=preload("res://loot.gd")
var counts={}
var page=0
var pending=-1
var model=0
var interval=.105
var damage=1
var incoming=7

func slot_of(id):
 if Relic.valid(id):return 2+Relic.kind(id)
 if id>=19:return 0
 return int(id/3) if id<9 else (id-9)%2

func collect(id):
 if !pack.insert(id,pack.layout):return false
 if !owned.has(id):owned.append(id)
 counts[id]=counts.get(id,0)+1
 if !dirty:delay=.8
 dirty=true
 return true

func item_at(i):
 if page==0:return tab*3+i
 if page>=3:return 19+(page-3)*2+i if i<2 else -1
 var id=9+tab+((page-1)*3+i)*2
 return id if id<19 else -1

func price(id):
 if Relic.valid(id):return [25,70,145,310][Relic.tier(id)]
 if id>=19:return int(SPECIAL[id-19][2]/2)
 return Loot.DATA[id-9][1] if id>=9 else int(ITEMS[id][2]/2)

func sell(w,id):
 if w.state!="shop" or nearby.is_empty() or !owned.has(id) or id in [0,3,6,7,8]:return
 var amount=counts.get(id,1)
 if wearing(id) and amount==1:
  notice="Equipe outra peça antes de vender."
  return
 if pending!=id:
  pending=id
  notice="Confirme a venda de %s por %d CR."%[title(id),price(id)]
  return
 pending=-1
 remove_one(id)
 credits+=price(id)
 dirty=true
 notice="Venda concluída  •  +%d CR"%price(id)
 w.mixer.cue("cash",-12.)
 flush()

func remove_one(id):
 var amount=counts.get(id,1)
 if amount==1:
  owned.erase(id)
  counts.erase(id)
 else:counts[id]=amount-1
 pack.rebuild(self)
 dirty=true
func title(id):
 if Relic.valid(id):return Relic.NAMES[Relic.kind(id)]+" "+Relic.SERIES[Relic.tier(id)]
 if id>=19:return SPECIAL[id-19][0]
 return ITEMS[id][0] if id<9 else Loot.DATA[id-9][0]

func change_page(direction):
 if tab==2:return
 pending=-1
 notice=""
 var order=[0,3,4,1,2] if tab==0 else [0,1,2]
 page=order[posmod(order.find(page)+direction,order.size())]

func arrow(mid,side):
 return Rect2(mid+Vector2(348*side-78,213),Vector2(156,55))


func restore():
 var cfg=ConfigFile.new()
 if cfg.load(path)!=OK:return
 world_seed=cfg.get_value("gear","seed",world_seed)
 found=cfg.get_value("gear","found",[])
 growth.restore(cfg.get_value("gear","growth",[]))
 credits=maxi(0,cfg.get_value("gear","credits",0))
 for id in cfg.get_value("gear","owned",[]):
  if (id in range(23) or Relic.valid(id)) and !owned.has(id):owned.append(id)
 var saved=cfg.get_value("gear","counts",{})
 for id in owned:
  if id>=9 and id<19:counts[id]=maxi(1,saved.get(id,1))
 for slot in 2:
  var id=cfg.get_value("gear",str(slot),slot*3)
  if owned.has(id) and slot_of(id)==slot:equipped[slot]=id

 worn=cfg.get_value("gear","worn",Relic.EMPTY.duplicate())
 pack.layout=cfg.get_value("gear","layout",{})
 pack.rebuild(self)

func flush():
 if !dirty:return
 var cfg=ConfigFile.new()
 cfg.set_value("gear","seed",world_seed)
 cfg.set_value("gear","found",found)
 cfg.set_value("gear","growth",growth.snapshot())
 cfg.set_value("gear","worn",worn)
 cfg.set_value("gear","layout",pack.layout)
 cfg.set_value("gear","credits",credits)
 cfg.set_value("gear","owned",owned)
 cfg.set_value("gear","counts",counts)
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
  var local=p-block[1]
  if (abs(local.x)<4. and local.y> -1.5 and local.y<5.) or local.distance_squared_to(Vector2(0,6.25))<6.25:
   nearby=block[3]
   break

func capacity():
 if equipped[0]>=19:
  var size=SPECIAL[equipped[0]-19][5]
  return size+ceili(size*.5) if owned.has(6) else size
 return 45 if owned.has(6) else 30

func weapon_model(id):
 if id>=19:return id-16
 return id if id<9 else (2 if Loot.DATA[id-9][3]>=.14 else 1)

func armor_model(id):
 return id if id<9 else (4 if Loot.DATA[id-9][2]>3 else 5)

func apply(w):
 bonus.fill(0)
 for id in worn:
  if id<0:continue
  var values=Relic.bonuses(id)
  for i in 6:bonus[i]+=values[i]
 growth.extra_life=bonus[0]
 w.outfit.refresh(worn)
 var gun=equipped[0]
 var armor=equipped[1]
 incoming=[7,5,3][armor-3] if armor<9 else Loot.DATA[armor-9][2]
 if gun>=19:
  var info=SPECIAL[gun-19]
  interval=info[3]
  damage=info[4]
 else:
  interval=PERIOD[gun] if gun<9 else Loot.DATA[gun-9][3]
  damage=[1,1,4][gun] if gun<9 else Loot.DATA[gun-9][2]
 model=weapon_model(gun)
 damage+=int(0 in growth.skills)+2*int(6 in growth.skills)
 if 3 in growth.skills:interval*=.9
 interval/=1.+bonus[4]*.01
 w.arsenal.equip(model)
 var suit=armor_model(armor)
 for i in 4:w.attachments[i].visible=(model==i+1 if i<2 else suit==i+2)
 w.times[4]=(SPECIAL[gun-19][6] if gun>=19 else 1.2)*(.625 if owned.has(7) else 1.)
 w.times[4]*=1.-growth.stats[2]*.02
 w.times[1]=(1.4 if owned.has(8) else 2.)*(.8 if 5 in growth.skills else 1.)

 w.times[4]*=1.-bonus[3]*.01
 w.times[1]*=1.-bonus[5]*.01
 for i in [1,4]:w.cd[i]=minf(w.cd[i],w.times[i])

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
  page=0
  pending=-1
  tab=0
  notice=""
  return true
 if w.state not in ["shop","bag"]:return false
 var mid=w.size*.5
 if close_rect(mid).has_point(p):
  w.screen("play")
  return true
 for side in [-1,1]:
  if tab!=2 and arrow(mid,side).has_point(p):
   change_page(side)
   return true
 for i in 3:
  if category(mid,i).has_point(p):
   tab=i
   page=0
   pending=-1
   notice=""
   break
  if row(mid,i).has_point(p):
   var id=item_at(i)
   if id<0:break
   if w.state=="shop" and p.x>mid.x+244 and owned.has(id):sell(w,id)
   else:select(w,id)
   break
 return true

func select(w,id):
 if Relic.valid(id):
  wear(w,id)
  return
 pending=-1
 if id<0:return
 if id>=9 and id<19 and !owned.has(id):
  notice="Item encontrado apenas nas dungeons."
  return
 var previous=equipped[0]
 var cost=ITEMS[id][2] if id<9 else (SPECIAL[id-19][2] if id>=19 else 0)
 if !owned.has(id):
  if w.state!="shop" or nearby.is_empty():
   notice="Visite uma loja para comprar este item."
   return
  if credits<cost:
   notice="Faltam %d CR para esta compra."%(cost-credits)
   return
  if !pack.swap_in(self,id):
   notice="Sem espaço na mochila"
   return
  credits-=cost
  w.mixer.cue("cash",-12.)
  owned.append(id)
  notice="Comprado  •  "+title(id)
 elif id in [6,7,8] or equipped.has(id):return
 elif !pack.swap_in(self,id):
  notice="Sem espaço para a troca"
  return
 else:notice="Equipado  •  "+title(id)
 if slot_of(id)<2:equipped[slot_of(id)]=id
 apply(w)
 if equipped[0]!=previous:
  w.ammo=capacity()
  w.cd[4]=0.
  w.fire=.2
 dirty=true
 flush()

func overlay(w):
 var hud=w.hud
 var button=bag(w)
 w.glass.panel(hud,button)
 w.label(button.get_center(),"NV %d  •  MOCHILA  %s"%[growth.level,"+" if growth.points+growth.tokens>0 else ""],18,w.Y)
 hud.draw_rect(Rect2(button.position+Vector2(10,44),Vector2(214.*growth.xp/growth.threshold(),4)),w.C)
 if growth.alert>0:w.label(Vector2(w.size.x*.5,128),"NÍVEL %d   •   Pontos disponíveis"%growth.level,20,w.Y)
 if flash>0:w.label(button.get_center()+Vector2(0,47),"+%d CR"%reward,19,w.Y)
 if !nearby.is_empty():
  w.glass.panel(hud,shop(w))
  w.label(shop(w).get_center(),"LOJA   /   "+nearby,18,w.Y)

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
  var id=item_at(i)
  if id<0:continue
  var line=row(mid,i)
  var y=line.get_center().y
  var active=equipped.has(id) or (id in [6,7,8] and owned.has(id))
  var tint=w.C if active else FAINT
  var name=title(id)
  var stats=""
  var action=""
  if id>=19:
   stats=SPECIAL[id-19][1]
   action="COMPRAR   %d CR"%SPECIAL[id-19][2] if buying else "NA LOJA   •   %d CR"%SPECIAL[id-19][2]
   tint=w.Y
  elif id>=9:
   var info=Loot.DATA[id-9]
   var tier=Loot.tier_of(id)
   tint=Loot.COLORS[tier]
   name+="  ×%d"%counts.get(id,0)
   stats=Loot.TIERS[tier]+"  •  "
   stats+=("%d dano  /  %.1f tiros/s"%[info[2],1./info[3]]) if tab==0 else ("%d dano recebido"%info[2])
   action="DUNGEON" if tier<3 else ("TITÃ" if id<17 else "ESPECTRO")
  else:
   stats=ITEMS[id][1]
   action="COMPRAR   %d CR"%ITEMS[id][2] if buying else "NA LOJA   •   %d CR"%ITEMS[id][2]
  if owned.has(id):action="EQUIPAR"
  if active:action="ATIVO" if tab==2 else "EQUIPADO"
  hud.draw_rect(line,TILE)
  hud.draw_rect(Rect2(line.position,Vector2(5,92)),tint)
  sprite(hud,id,Rect2(mid.x-430,y-41,106,82))
  w.label(Vector2(mid.x-168,y-14),name,19,tint)
  w.label(Vector2(mid.x-168,y+16),stats,17,FAINT)
  var can_sell=buying and owned.has(id) and id not in [0,3,6,7,8]
  w.label(Vector2(mid.x+(148 if can_sell else 268),y),action,18,w.C if owned.has(id) else FAINT)
  if can_sell:
   hud.draw_rect(Rect2(mid.x+244,y-34,184,68),BG)
   w.label(Vector2(mid.x+336,y),"CONFIRMAR" if pending==id else "VENDER %d CR"%price(id),16,w.Y)
  if w.pad.active and w.pad.cursor==i:hud.draw_rect(line,w.Y,false,3.)
 if tab!=2:
  for side in [-1,1]:
   hud.draw_rect(arrow(mid,side),TILE)
   w.label(arrow(mid,side).get_center(),"‹ ANTERIOR" if side<0 else "PRÓXIMA ›",17,w.C)
 var hint=["CATÁLOGO   1/3","DUNGEON   2/3","CHEFES   3/3"][mini(page,2)] if tab!=2 else "Melhorias permanentes"
 if tab==0:hint=["ARMAS   1/5","DUNGEON   4/5","CHEFES   5/5","ARSENAL   2/5","ARSENAL   3/5"][page]
 w.label(mid+Vector2(0,241),notice if notice else hint,16,w.Y if notice else FAINT)
 if w.pad.active:w.label(mid+Vector2(0,308),"LB/RB abas    ← → páginas    ↑ ↓ item    A selecionar    X vender    B voltar",17)
