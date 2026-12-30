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
var from_slot=false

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
 return m+Vector2(-573,-143)
func item_rect(m,id):
 return Rect2(origin(m)+Vector2(layout[id])*CELL,Vector2(dims(id))*CELL).grow(-2)
func slot_rect(m,i):
 var row=[2,1,0,1,4,3,2,0,3,4][i]
 return Rect2(m+Vector2(22 if i in [0,1,2,4,5] else 476,-192+row*76),Vector2(100,69))
func stage(m):return Rect2(m+Vector2(135,-192),Vector2(328,372))
func can_try(g):return selected in layout and selected not in [6,7,8] and !g.wearing(selected)
func try_item(w):
 if can_try(w.gear):w.fitting.trial=-1 if w.fitting.trial==selected else selected
func compatible(g,i):
 if selected in [6,7,8]:return false
 var slot=g.slot_of(selected)
 return i==slot or (i==8 and slot==6)

func button(m,i):
 if i in [0,1,4]:return Rect2(m+Vector2(-573+186*(2 if i==4 else i),199),Vector2(178,50))
 return Rect2(m+Vector2(-573+280*(i%2),199+58*int(i/2)),Vector2(270,50))
func tabs(m,i):
 return Rect2(m+Vector2(-466+206*i,-277),Vector2(198,59))
func cell_id(pos):
 for id in layout:
  if Rect2i(layout[id],dims(id)).has_point(pos):return id
 return -1

func activate(w):
 w.fitting.trial=-1
 var g=w.gear
 g.pending=-1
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
 if w.fitting.pointer==e.index:
  if e is InputEventScreenDrag:w.fitting.rotate(-e.relative.x*.013)
  elif !e.pressed:w.fitting.pointer=-1
  return
 if e is InputEventScreenDrag:
  if drag==e.index:
   ghost=p
   held=held or anchor.distance_to(p)>10.
  return
 if !e.pressed:
  if drag==e.index:
   if held and !e.canceled:
    var grid=Rect2(origin(m),Vector2(BOUNDS.size)*CELL)
    if from_slot:
     if grid.has_point(p):
      activate(w)
      if selected in layout and !g.wearing(selected):
       var drop=Vector2i(((p-origin(m))/CELL-Vector2(dims(selected))*.5).round())
       if fits(selected,drop,layout):place(w,drop)
    elif grid.has_point(p):
     place(w,Vector2i(((p-origin(m))/CELL-Vector2(dims(selected))*.5).round()))
    elif stage(m).has_point(p) and can_try(g):activate(w)
    else:
     for i in 9:
      if slot_rect(m,i).has_point(p) and compatible(g,i) and can_try(g):
       if Relic.valid(selected):g.wear(w,selected,i)
       else:g.select(w,selected)
       break
   drag=-1
   held=false
  return
 if drag!=-1 and drag==e.index:drag=-1
 if drag!=-1 or w.fitting.pointer!=-1:return
 if g.close_rect(m).has_point(p):
  w.screen("menu" if from_menu else "play")
  return
 for i in 2:
  if tabs(m,i).has_point(p):
   w.fitting.trial=-1
   tree=i==1
   w.pad.cursor=0
   return
 if tree:
  for i in 12:
   if g.growth.rect(m,i).has_point(p):g.growth.spend(w,i)
  return
 if stage(m).has_point(p):
  w.fitting.pointer=e.index
  return
 if slot_rect(m,9).has_point(p):
  try_item(w)
  return
 for i in 9:
  if slot_rect(m,i).has_point(p):
   if g.slots()[i]<0:
    if can_try(g) and compatible(g,i):g.wear(w,selected,i)
    return
   selected=g.slots()[i]
   g.pending=-1
   drag=e.index
   from_slot=true
   anchor=p
   held=false
   g.notice=""
   moving=false
   return
 for i in 5:
  if button(m,i).has_point(p):
   match i:
    0:organize(g)
    1:
     if selected in layout:moving=!moving
     else:g.notice="Escolha uma peça na mochila"
    2:activate(w)
    3:discard(w)
    4:toss(w)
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
 from_slot=false
 drag=e.index
 anchor=p
 held=false

func toss(w):
 var g=w.gear
 if from_menu or w.skyline.active>=0:
  g.notice="Largue no solo durante a partida"
  return
 if selected not in layout or selected in [0,3,6,7,8]:
  g.notice="Só itens guardados e negociáveis"
  return
 if g.pending!=-2-selected:
  w.fitting.trial=-1
  g.pending=-2-selected
  g.notice="Largar? Some ao trocar de área ou onda"
  return
 if !w.loot.drop(w,selected,w.actors[0].p,true):
  g.notice="Sem espaço no chão"
  return
 g.pending=-1
 g.remove_one(selected)
 selected=g.equipped[0]
 moving=false
 w.fitting.trial=-1
 g.notice="Afaste-se e volte para recolher"
 g.flush()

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
  w.fitting.trial=-1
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
 elif b==JOY_BUTTON_X:
  if selected in layout:moving=!moving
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
 h.draw_rect(Rect2(m-Vector2(599,329),Vector2(1198,658)),Color("081424fa"))
 h.draw_rect(Rect2(m-Vector2(599,329),Vector2(1198,658)),Color("29627c"),false,2.)
 h.draw_line(m+Vector2(-580,-301),m+Vector2(-580,-222),w.C,4.)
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
 w.label(m+Vector2(-298,-173),space,17,g.FAINT)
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
 var stage_box=stage(m)
 var pivot=stage_box.get_center()
 h.draw_rect(stage_box,Color("0b1c30"))
 for i in 11:
  h.draw_line(stage_box.position+Vector2(0,16+i*33),stage_box.position+Vector2(328,16+i*33),Color("183249"))
 for i in 9:
  h.draw_line(stage_box.position+Vector2(32+i*33,0),stage_box.position+Vector2(32+i*33,372),Color("183249"))
 for radius in [139,148]:
  h.draw_arc(pivot,radius,.18,TAU-.18,80,Color("256080"),1.5,true)
 for side in [-1,1]:
  for y in [-1,1]:
   var corner=pivot+stage_box.size*Vector2(side,y)*.5
   h.draw_line(corner,corner-Vector2(side*22,0),w.C,2.)
   h.draw_line(corner,corner-Vector2(0,y*22),w.C,2.)
 for i in 9:
  var r=slot_rect(m,i)
  var id=slots[i]
  var active=id>=0 and id==selected
  var target=compatible(g,i) and can_try(g)
  var col=g.color(id) if id>=0 else Color("37536c")
  h.draw_rect(r,Color("1b3449") if target else Color("040d1a"))
  if id>=0:g.sprite(h,id,Rect2(r.position+Vector2(2,1),r.size-Vector2(4,20)))
  h.draw_rect(r,w.Y if active or target else col,false,3. if active else 1.5)
  w.label(r.get_center()+Vector2(0,23 if id>=0 else 0),Relic.SLOTS[i],13,g.FAINT if id<0 else Color.WHITE)
 if w.fitting.view!=null:h.draw_texture_rect(w.fitting.view.get_texture(),stage_box,false)
 var trial=w.fitting.trial==selected
 var toggle=slot_rect(m,9)
 h.draw_rect(toggle,w.Y if trial else g.TILE)
 w.label(toggle.get_center(),"REVERTER" if trial else "PROVAR",15,g.BG if trial else (w.C if can_try(g) else Color("647a91")))
 w.label(pivot+Vector2(0,169),"‹    PRÉVIA    ›" if trial else "‹    GIRAR    ›",15,w.Y if trial else w.C)
 var center=m+Vector2(299,205)
 h.draw_rect(Rect2(m+Vector2(22,189),Vector2(554,122)),Color("101f32"))
 w.label(center+Vector2(-83,5),g.title(selected),19,g.color(selected))
 w.label(center+Vector2(167,5),"%s  •  %d×%d"%[g.rarity(selected),dims(selected).x,dims(selected).y],14,g.color(selected))
 if Relic.valid(selected):
  var lines=Relic.lines(selected)
  for j in lines.size():
   w.label(center+Vector2(-129+258*(j%2),34+22*int(j/2)),lines[j],16,w.C)
 else:
  w.label(center+Vector2(0,34),g.description(selected),16,g.FAINT)
  w.label(center+Vector2(0,56),g.comparison(selected),16,w.C)
 var info="Dano %d    •    Vida %d    •    Crítico %d%%"%[g.damage,growth.life(),g.bonus[1]]
 if trial:
  if Relic.valid(selected):
   var before=g.bonus
   var after=[0,0,0,0,0,0]
   for id in w.fitting.last.slice(2):
    if id<0:continue
    var stats=Relic.bonuses(id)
    for j in 6:after[j]+=stats[j]
   var changes=[]
   var labels=["Vida","Crítico","movimento","recarga","cadência","dash"]
   for j in 6:
    if after[j]!=before[j]:changes.append("%s %+d%s"%[labels[j],(after[j]-before[j])*(-1 if j in [3,5] else 1),"" if j==0 else "%"])
   info="   ".join(changes) if changes.size() else "Sem alteração"
  else:info="PRÉVIA  •  "+g.title(g.equipped[g.slot_of(selected)])+"  →  "+g.title(selected)
 elif g.notice:info=g.notice
 w.label(center+Vector2(0,85),info,13 if info.length()>54 else 16,w.Y)
 for i in 5:
  var r=button(m,i)
  var locked=(i in [3,4] and (selected not in layout or selected in [0,3,6,7,8])) or (i==2 and (selected in [6,7,8] or (selected in [0,3] and g.wearing(selected))))
  h.draw_rect(r,w.C if i==2 and !locked else g.TILE)
  var action="DESEQUIPAR" if g.wearing(selected) else "EQUIPAR"
  if selected in [0,3] and g.wearing(selected):action="EQUIPAMENTO BASE"
  if selected in [6,7,8]:action="INSTALADO"
  var sale="VENDER" if !g.nearby.is_empty() else "DESMONTAR"
  w.label(r.get_center(),["ORGANIZAR","TOQUE NO DESTINO" if moving else "MOVER",action,"CONFIRMAR" if g.pending==selected else sale,"CONFIRMAR" if g.pending==-2-selected else "LARGAR"][i],15 if i==1 else 17,Color("8293a9") if locked else (g.BG if i==2 else w.C))
 if held:g.sprite(h,selected,Rect2(ghost-Vector2(80,60),Vector2(160,120)))
 if w.pad.active:w.label(m+Vector2(0,342),"LB/RB abas   A equipar   LT LARGAR   RT PROVAR   X mover   Y slots   L3 desmontar   R3 organizar   B sair",15)
