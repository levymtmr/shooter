extends RefCounted
var current=-1
var hazards=[]
var fired=[]
var rise=0.
const SITES=[Vector2(-5,0),Vector2(5,0),Vector2(0,3),Vector2(0,-3)]
const TITLES=["FUNDIÇÃO","NÚCLEO","FORJA DO TITÃ","CÂMARA ESPECTRAL","CISTERNA DA HIDRA"]

func height(p):
 return clampf((abs(p.x)-8.5)*.5,0.,2.)

func build(w,k,id,c):
 var boss=id>=2
 var built=k.models.has("room"+str(id))
 for s in [-1,1]:
  for t in [-1,1]:
   w.obstacle(Vector2(16.55*s,6.75*t),Vector2(.5,9.5),true)
   w.obstacle(Vector2(21.25*s,8.75*t),Vector2(9.,5.5),true)
  w.obstacle(Vector2(23.8*s,-3.6),Vector2(2.,2.),true)
  for t in [-1,1]:
   w.obstacle(Vector2(s*10.5,t*4.85),Vector2(4.,6.05),true)
   if boss:
    var point=Vector2(5*s,[5,3,4][id-2]*t)
    w.layout.cover(w,k,point,Vector2(1,3) if id==4 else Vector2(3,1),false,c,built)
   elif id==0:w.layout.cover(w,k,Vector2(5*s,4*t),Vector2(5,1),false,c,built)
   else:w.layout.cover(w,k,Vector2(4*s,3*t),Vector2(2,2),true,c,built)
  if id==1:w.layout.cover(w,k,Vector2(0,7*s),Vector2(5,1),false,c,built)
  if id==4:
   w.layout.cover(w,k,Vector2(s*3,7*s),Vector2(2,2),true,c,built)
  elif boss:w.layout.cover(w,k,Vector2(0,s*6) if id==3 else Vector2(0,s*7),Vector2(1,2) if id==3 else Vector2(2,2),true,c,built)
 if built:return
 for s in [-1,1]:
  # Three staircases feed each elevated perimeter walk.
  k.part(14.5*s,1.,0,4.,2.,23.,k.BLACK)
  for j in range(-11,12):
   k.part(14.5*s,2.,j,3.88,.04,.94,k.STEEL)
   if abs(j)>1:k.part(16.3*s,2.5,j,.12,1.,.12,k.EDGE)
   k.part(15.8*s,2.05,j,.12,.06,.7,c)
  # Side labs behind a split bulkhead. The only opening faces the middle staircase.
  for t in [-1,1]:
   k.part(16.55*s,2.87,6.75*t,.5,1.74,9.5,k.STEEL)
   k.part(16.55*s,3.78,6.75*t,.52,.09,9.5,c)
   k.part(21.15*s,2.68,6.14*t,9,.14+1.22,.35,k.BLACK)
   k.part(21.15*s,3.38,6.14*t,9,.09,.35,c)
   k.part(16.55*s,3.22,2*t,.62,2.44,.32,k.BLACK)
   k.part(16.55*s,3.22,1.81*t,.22,2.44,.11,c)
   for j in 5:
    k.part(s*(18+j*1.47),2.94,5.92*t,1.25,1.12,.34,k.STEEL)
    k.part(s*(18+j*1.47),3.08,5.71*t,.85,.33,.09,c if j%2 else k.BLACK)
  k.part(21.13*s,1.76,0,9.26,.48,12,k.BLACK)
  if boss:k.part(25.6*s,3.1,0,.4,2.2,12,k.STEEL)
  for j in range(-5,6):
   if boss:k.part(25.36*s,3.56,j,.12,.46,.68,c if j%3 else k.BLACK)
   k.part(21.12*s,2.,j,8.9,.035,.93,k.STEEL)
  for j in 15:
   var v=Vector2.from_angle(TAU*j/15)*1.8
   k.part(21*s+v.x,2.05,v.y,.48,.05,.23,c)
  for j in 4:
   k.part(23.8*s,2.3+.55*j,-3.6,1.96 if j%2==0 else 1.68,.55,1.96 if j%2==0 else 1.68,k.BLACK if j%2==0 else c,1)
  for z in [-9.7,0.,9.7]:
   for j in 10:
    var x=s*(8.7+j*.4)
    var h=(j+1)*.2
    k.part(x,h*.5,z,.4,h,3.65,k.STEEL)
    k.part(x-s*.17,h+.015,z,.05,.035,3.55,k.EDGE)
    k.part(x,h+.015,z,.22,.026,3.52,k.BLACK)
    for side in [-1,1]:k.part(x,h+.03,z+side*1.55,.27,.035,.18,c if j%3==0 else k.STEEL)
  for t in [-1,1]:
   var pos=Vector2(s*10.5,t*4.85)
   k.part(pos.x,1.43,pos.y,4.,2.86,6.05,k.BLACK)
   for j in 3:
    var z=pos.y+j*1.88-1.88
    k.part(pos.x,2.9,z,3.74,.12,1.75,k.STEEL)
    for l in 6:k.part(pos.x,3.,z+l*.24-.6,3.31,.09,.13,k.BLACK)
    k.part(s*8.48,1.62,z,.1,.13,1.64,c)
    k.part(s*12.5,2.62,z,.1,.13,1.64,c)
   if boss:
    for j in 3:
     var x=s*(9.2+j*1.28)
     k.part(x,3.2,pos.y,.77,.77,5.55,k.STEEL,1,2)
     for end in [-1,1]:k.part(x,3.2,pos.y+end*2.8,.59,.59,.1,c,1,2)
   else:
    k.part(pos.x,3.05,pos.y,2.2,.15,2.2,k.BLACK,1)
    k.part(pos.x,3.14,pos.y,1.65,.08,1.65,c,1)
    k.part(pos.x,3.22,pos.y,1.39,.11,1.39,k.STEEL,1)
 if boss:
  for j in 64:
   var v=Vector2.from_angle(TAU*j/64)
   var p=v*(6.5+1.45*cos(j*TAU*3/64) if id==4 else 7.6)/(maxf(abs(v.x),abs(v.y)) if id==2 else 1.)
   k.part(p.x,.035,p.y,.42,.05,.42,c,1)
  for j in range(-3,4):
   var h=4.8-abs(j)*.7
   k.part(j*1.5,h*.5,-11.85,1.26,h,1.3,k.STEEL)
   k.part(j*1.5,h*.5,-11.15,.74,h-.32,.14,k.BLACK)
   for side in [-1,1]:
    k.part(j*1.5+side*.21,h*.5,-11.06,.091,h-.52,.055,c)
   for row in 5:k.part(j*1.5,h*(row+1)/6.,-11.01,.74,.105,.14,k.STEEL)
 for p in SITES:
  k.part(p.x,.04,p.y,2.4,.08,2.4,k.BLACK,1)
  for j in 7:k.part(p.x+j*.26-.78,.1,p.y,.14,.06,1.58,k.STEEL)

func setup(w,k):
 for p in SITES:
  if !k.models.has("pulse"):
   for j in 16:
    var v=Vector2.from_angle(j*TAU/16)*1.13
    k.part(v.x,.12,v.y,.23,.09,.23,k.GOLD)
   for j in 3:
    for side in [-1,1]:k.part((j-1)*.36,.095,side*.6,.22,.075,.085,k.GOLD)
  var n=k.finish(w,"pulse")
  n.position=w.xyz(p,.08)
  n.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
  n.hide()
  hazards.append(n)
  fired.append(false)

func title(w):
 if w.dungeon.index==2:return "NINHO DA MATRIARCA" if current==4 else "COLÔNIA 09"
 return w.sector.TITLES[w.sector.kind] if current in [0,1] else TITLES[current]

func select_room(w):
 var d=w.dungeon
 current=1 if d.index==2 else d.index
 if current>=0 and w.wave%5==0:
  current=2+posmod(current+int(w.wave/5)-1,3)
  if w.encounter.saved_room in [2,3,4]:current=w.encounter.saved_room
 if d.index==2 and w.wave%5==0:current=4
 w.encounter.saved_room=-1
 w.encounter.brood=d.index==2
 w.encounter.reset(current)
 for j in d.rooms.size():d.rooms[j].node.visible=j==current
 for n in hazards:n.hide()
 fired.fill(false)
 rise=0.
 w.wings.root.visible=current in [0,1]
 w.wings.spawns.clear()
 w.layout.perimeter.visible=current>=0
 w.sector.select_room(w,current)
 if current<0:
  w.hive.select_room(w)
  return
 w.limit=d.BOUNDS
 w.walls=d.rooms[current].walls
 w.streets=d.rooms[current].grid
 w.hive.select_room(w)
 if current<2:
  w.wings.build(w)
  w.sector.layout(w)
 w.lighting.floor_mat.set_shader_parameter("room",current%2)

func tick(w,p):
 w.sector.tick(w,p)
