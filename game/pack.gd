extends RefCounted
const Relic=preload("res://relic.gd")
const BOUNDS=Rect2i(0,0,10,6)
const CELL=55
var layout={}
var selected=0
var moving=false
var cursor=Vector2i.ZERO
var tree=false
var from_menu=false
var drag=-1
var anchor=Vector2.ZERO
var ghost=Vector2.ZERO
var held=false

func dims(id):
 if Relic.valid(id):return [Vector2i(2,2),Vector2i(2,1),Vector2i(2,1),Vector2i(2,2),Vector2i.ONE,Vector2i.ONE][Relic.kind(id)]
 if id in [6,7,8]:return Vector2i.ONE
 if id in [3,4,5,10,12,14,16,18]:return Vector2i(2,2)
 if id in [15,20,21,22]:return Vector2i(4,2)
 return Vector2i(3,1)

func fits(id,pos,grid):
 var r=Rect2i(pos,dims(id))
 if !BOUNDS.encloses(r):return false
 for other in grid:
  if other!=id and r.intersects(Rect2i(grid[other],dims(other))):return false
 return true

func insert(id,grid):
 if grid.has(id):return true
 var d=dims(id)
 for y in range(7-d.y):
  for x in range(11-d.x):
   var pos=Vector2i(x,y)
   if fits(id,pos,grid):
    grid[id]=pos
    return true
 return false

func overflow(g):
 var extra=[]
 for id in g.owned:
  if id not in layout and (!g.wearing(id) or g.counts.get(id,1)>1):extra.append(id)
 return extra

func rebuild(g):
 for id in layout.keys():
  if id not in g.owned or (g.wearing(id) and g.counts.get(id,1)==1):layout.erase(id)
 for id in g.owned:
  if !g.wearing(id) or g.counts.get(id,1)>1:insert(id,layout)

func swap_in(g,id):
 var grid=layout.duplicate()
 var slot=g.slot_of(id)
 if slot==2:
  if !insert(id,grid):return false
 else:
  if g.counts.get(id,1)==1:grid.erase(id)
  if !insert(g.equipped[slot],grid):
   var ids=grid.keys()
   ids.append(g.equipped[slot])
   ids.sort_custom(func(a,b):return dims(a).x*dims(a).y>dims(b).x*dims(b).y)
   grid.clear()
   for item in ids:
    if !insert(item,grid):return false
 layout=grid
 return true

func organize(g):
 var grid={}
 var ids=g.owned.duplicate()
 ids.sort_custom(func(a,b):return dims(a).x*dims(a).y>dims(b).x*dims(b).y)
 for id in ids:
  if g.wearing(id) and g.counts.get(id,1)==1:continue
  if !insert(id,grid):
   g.notice="Sem espaço para organizar"
   return
 layout=grid
 g.dirty=true
 g.flush()
 g.notice="Mochila organizada"

func origin(m):
 return m+Vector2(-470,-143)
func item_rect(m,id):
 return Rect2(origin(m)+Vector2(layout[id])*CELL,Vector2(dims(id))*CELL).grow(-2)
func slot_rect(m,i):
 return Rect2(m+Vector2(102+124*(i%3),-187+int(i/3)*73),Vector2(117,67))
func button(m,i):
 return Rect2(m+Vector2([-465,-176,107,296][i],213),Vector2([270,255,176,167][i],54))
func tabs(m,i):
 return Rect2(m+Vector2(-466+206*i,-277),Vector2(198,59))
func cell_id(pos):
 for id in layout:
  if Rect2i(layout[id],dims(id)).has_point(pos):return id
 return -1

func activate(w):
 var g=w.gear
 if selected<0:return
 if Relic.valid(selected):
  g.wear(w,selected)
 elif g.wearing(selected):
  var base=g.slot_of(selected)*3
  if selected==base:
   g.notice="Equipamento básico"
   return
  g.select(w,base)
 else:g.select(w,selected)
 moving=false

func place(w,pos):
 var g=w.gear
 if selected not in layout:return
 if !fits(selected,pos,layout):
  g.notice="Espaço ocupado ou fora da grade"
  return
 layout[selected]=pos
 g.dirty=true
 g.flush()
 g.notice="Item movido"
 moving=false

func input(w,e):
 var g=w.gear
 var m=w.size*.5
 var p=e.position
 if e is InputEventScreenDrag:
  if drag==e.index:
   ghost=p
   held=held or anchor.distance_to(p)>10.
  return
 if !e.pressed:
  if drag==e.index:
   if held:
    var slot=g.slot_of(selected)
    if Relic.valid(selected) and (slot_rect(m,slot).has_point(p) or (slot==6 and slot_rect(m,8).has_point(p))):
     g.wear(w,selected,8 if slot_rect(m,8).has_point(p) else slot)
    elif slot<2 and slot_rect(m,slot).has_point(p):g.select(w,selected)
    else:place(w,Vector2i(((p-origin(m))/CELL-Vector2(dims(selected))*.5).round()))
   drag=-1
   held=false
  return
 if drag!=-1:return
 if g.close_rect(m).has_point(p):
  w.screen("menu" if from_menu else "play")
  return
 for i in 2:
  if tabs(m,i).has_point(p):
   tree=i==1
   w.pad.cursor=0
   return
 if tree:
  for i in 12:
   if g.growth.rect(m,i).has_point(p):g.growth.spend(w,i)
  return
 for i in 9:
  if slot_rect(m,i).has_point(p):
   if g.slots()[i]<0:
    if selected in layout and Relic.valid(selected):g.wear(w,selected,i)
    return
   selected=g.slots()[i]
   g.notice=""
   moving=false
   return
 for i in 4:
  if button(m,i).has_point(p):
   match i:
    0:organize(g)
    1:
     if selected in layout:moving=!moving
     else:g.notice="Escolha uma peça na mochila"
    2:activate(w)
    3:discard(w)
   return
 var pos=Vector2i(((p-origin(m))/CELL).floor())
 if !BOUNDS.has_point(pos):return
 if moving:
  place(w,pos)
  return
 var id=cell_id(pos)
 if id<0:return
 g.notice=""
 g.pending=-1
 selected=id
 drag=e.index
 anchor=p
 held=false

func discard(w):
 var g=w.gear
 if selected not in layout or selected in [0,3,6,7,8]:
  g.notice="Só itens guardados e negociáveis"
  return
 if g.pending!=selected:
  g.pending=selected
  g.notice="Confirme a venda por %d CR"%g.price(selected) if !g.nearby.is_empty() else "Confirme para desmontar por %d CR"%int(g.price(selected)/3)
  return
 g.pending=-1
 g.credits+=g.price(selected) if !g.nearby.is_empty() else int(g.price(selected)/3)
 g.remove_one(selected)
 selected=g.equipped[0]
 moving=false
 g.notice="Peça vendida" if !g.nearby.is_empty() else "Peça desmontada"
 g.flush()

func pad(w,b):
 var g=w.gear
 var delta={JOY_BUTTON_DPAD_RIGHT:Vector2i.RIGHT,JOY_BUTTON_DPAD_LEFT:Vector2i.LEFT,JOY_BUTTON_DPAD_UP:Vector2i.UP,JOY_BUTTON_DPAD_DOWN:Vector2i.DOWN}.get(b,Vector2i.ZERO)
 if b in [JOY_BUTTON_B,JOY_BUTTON_START,JOY_BUTTON_BACK]:
  if moving:moving=false
  else:w.screen("menu" if from_menu else "play")
 elif b in [JOY_BUTTON_LEFT_SHOULDER,JOY_BUTTON_RIGHT_SHOULDER]:
  tree=!tree
  w.pad.cursor=0
 elif tree:
  w.pad.cursor=posmod(w.pad.cursor+delta.x+3*delta.y,12)
  if b==JOY_BUTTON_A:g.growth.spend(w,w.pad.cursor)
 elif delta!=Vector2i.ZERO:
  cursor=(cursor+delta).clamp(Vector2i.ZERO,Vector2i(9,5))
  if !moving and cell_id(cursor)>=0:
   selected=cell_id(cursor)
   g.notice=""
 elif b==JOY_BUTTON_A:
  if moving:place(w,cursor)
  else:activate(w)
 elif b==JOY_BUTTON_X and selected in layout:moving=!moving
 elif b==JOY_BUTTON_Y:
  var items=g.slots().filter(func(id):return id>=0)
  selected=items[(items.find(selected)+1)%items.size()]
  moving=false
  g.notice=""
 elif b==JOY_BUTTON_RIGHT_STICK:organize(g)
 elif b==JOY_BUTTON_LEFT_STICK:discard(w)

func paint(w):
 var g=w.gear
 var m=w.size*.5
 var h=w.hud
 var growth=g.growth
 h.draw_rect(Rect2(Vector2.ZERO,w.size),Color("030713dd"))
 h.draw_rect(Rect2(m-Vector2(495,305),Vector2(990,610)),g.BG)
 for i in 2:
  var r=tabs(m,i)
  h.draw_rect(r,w.C if tree==bool(i) else g.TILE)
  w.label(r.get_center(),["MOCHILA","PERSONAGEM"][i],19,g.BG if tree==bool(i) else w.C)
 h.draw_rect(g.close_rect(m),g.TILE)
 w.label(g.close_rect(m).get_center(),"VOLTAR",18)
 w.label(m+Vector2(120,-249),"NV %d    %d / %d XP    •    %d CR"%[growth.level,growth.xp,growth.threshold(),g.credits],18,w.Y)
 h.draw_rect(Rect2(m+Vector2(-465,-205),Vector2(930,4)),g.TILE)
 h.draw_rect(Rect2(m+Vector2(-465,-205),Vector2(930.*growth.xp/growth.threshold(),4)),w.C)
 if tree:
  growth.paint(w)
  return
 var free=60
 for id in layout:free-=dims(id).x*dims(id).y
 var extra=overflow(g)
 var space="%d / 60 LIVRES    •    Arraste para mover ou equipar"%free
 if extra.size()>0:space="%d na reserva do save anterior • libere espaço"%extra.size()
 w.label(m+Vector2(-194,-173),space,17,g.FAINT)
 for i in 60:
  h.draw_rect(Rect2(origin(m)+Vector2(i%10,int(i/10))*CELL,Vector2.ONE*(CELL-2)),Color("182b42"))
 for id in layout:
  var r=item_rect(m,id)
  var col=g.color(id)
  h.draw_rect(r,Color("060d19"))
  g.sprite(h,id,r.grow(-2))
  h.draw_rect(r,w.Y if id==selected else col,false,3 if id==selected else 1.)
  var count=g.counts.get(id,1)-int(g.wearing(id))
  if count>1:w.label(r.end-Vector2(18,14),"×%d"%count,16)
 if w.pad.active:h.draw_rect(Rect2(origin(m)+Vector2(cursor)*CELL,Vector2.ONE*CELL),Color.WHITE,false,3)
 var slots=g.slots()
 for i in 9:
  var r=slot_rect(m,i)
  var id=slots[i]
  h.draw_rect(r,Color("040913") if id>=0 else g.TILE)
  if id>=0:g.sprite(h,id,Rect2(r.position+Vector2(2,1),r.size-Vector2(4,18)))
  h.draw_rect(r,w.Y if id==selected else (g.color(id) if id>=0 else Color("344965")),false,2.)
  w.label(r.get_center()+Vector2(0,21 if id>=0 else 0),Relic.SLOTS[i],13,g.FAINT if id<0 else Color.WHITE)
 var center=m+Vector2(285,49)
 w.label(center,g.title(selected),20,g.color(selected))
 if Relic.valid(selected):
  var lines=Relic.lines(selected)
  for j in lines.size():
   w.label(center+Vector2(-90+180*(j%2),54+24*int(j/2)),lines[j],15,w.C)
 else:
  w.label(center+Vector2(0,54),g.description(selected),16,g.FAINT)
  w.label(center+Vector2(0,78),g.comparison(selected),16,w.C)
 w.label(center+Vector2(0,25),"%d × %d   •   %s"%[dims(selected).x,dims(selected).y,g.rarity(selected)],15,g.color(selected))
 w.label(center+Vector2(0,122),g.notice if g.notice else "Dano %d    •    Vida %d    •    Crítico %d%%"%[g.damage,growth.life(),g.bonus[1]],15,w.Y)
 for i in 4:
  var r=button(m,i)
  h.draw_rect(r,w.C if i==2 else g.TILE)
  var action="DESEQUIPAR" if g.wearing(selected) else "EQUIPAR"
  if selected in [6,7,8]:action="INSTALADO"
  w.label(r.get_center(),["ORGANIZAR","TOQUE NO DESTINO" if moving else "MOVER",action,"VENDER" if !g.nearby.is_empty() else "DESMONTAR"][i],17,g.BG if i==2 else w.C)
 if held:g.sprite(h,selected,Rect2(ghost-Vector2(80,60),Vector2(160,120)))
 if w.pad.active:w.label(m+Vector2(0,286),"LB/RB abas   A equipar   X mover   Y slots   L3 desmontar   R3 organizar   B sair",16)
