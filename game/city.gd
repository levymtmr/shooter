extends RefCounted

const GOLD=Color("ffcb53")
const MINT=Color("4dffd4")
const INK=Color("071123ed")
const ROUTES=[
 [Vector2(-11,-5),Vector2(27,-18)],
 [Vector2(11,-5),Vector2(43,17)],
 [Vector2(-27,17),Vector2(-43,-18)]
]
const TASKS=[
 ["Retire o pacote","Entregue a carga"],
 ["Colete o soro","Socorra o ferido"],
 ["Pegue a chave","Hackeie a antena"]
]
var stage=[0,0,0]
var traffic=[]
var positions=[]
var terminal
var people=[]
var vendors=[]
var elapsed=0.
var note=""
var message_time=0.
var progress=0.

func setup(world,kit):
 for i in 8:
  traffic.append(kit.vehicle(world,i%3))
  positions.append(float(int(i/2)*28.+(8 if i%2==0 else 0.)-56.))
 for i in 24:
  people.append(kit.citizen(world,i%3))
 for i in 3:
  vendors.append(kit.citizen(world,2))
 kit.part(0,.74,0,.79,1.48,.64,kit.STEEL)
 kit.part(0,1.04,.34,.68,.61,.09,kit.ICE)
 kit.part(.26,1.88,0,.08,1.02,.08,kit.BLACK)
 kit.part(.26,2.4,0,.17,.17,.17,kit.PINK)
 terminal=kit.finish(world,"terminal")
 terminal.position=world.xyz(ROUTES[2][1])
 reset()
 animate(0.,Vector2.ZERO)

func reset():
 stage.fill(0)
 message_time=0.
 progress=0.
 for i in 3:
  vendors[i].show()
  vendors[i].position=Vector3(ROUTES[i][0].x,0,ROUTES[i][0].y)
  vendors[i].rotation.y=-PI*.5

func animate(dt,player):
 elapsed+=dt
 for i in traffic.size():
  var car=traffic[i]
  var s=1 if i%2 else -1
  var x=positions[i]
  var gap=fposmod(positions[(i+2)%8]-x,112.)
  var ahead=player.x*s-x
  if abs(player.y-2.35*s)<1.28 and ahead>0.:
   gap=minf(gap,ahead+1.6)
  x+=minf(7.,maxf(0.,(gap-4.45)*4.))*dt
  positions[i]=wrapf(x,-56.,56.)
  x=positions[i]
  car.position=Vector3(x*s,0,2.35*s)
  car.rotation.y=0. if s>0 else PI
 for i in people.size():
  var person=people[i]
  var t=elapsed*1.42+int(i/4)*16.+i%4*3.
  var x=pingpong(t,96.)-48.
  var step=sin(t*5.2)
  person.get_child(0).rotation.z=.47*step
  person.get_child(1).rotation.z=-.47*step
  person.rotation.x=.04*step
  var lane=[-17.45,18.4,-5.32,5.32][i%4]
  if i%4>=2:
   var stairs=minf(abs(abs(x)-19.),abs(abs(x)-35.))
   if lane<0:stairs=minf(stairs,abs(x))
   lane-=signf(lane)*1.16*clampf(2.6-stairs,0.,1.)
  person.position=Vector3(x,.032*abs(step),lane)
  person.rotation.y=0. if fposmod(t,192.)<96. else PI

func tick(world,p,dt):
 animate(dt,p)
 message_time=maxf(0.,message_time-dt)
 for i in 3:
  if stage[i]==2:continue
  if ROUTES[i][stage[i]].distance_to(p)>1.65:continue
  if stage[i]==0:
   stage[i]=1
   vendors[i].position=world.xyz(ROUTES[i][1])
   if i==2:vendors[i].hide()
   note=TASKS[i][1]+"  •  siga o marcador verde"
  else:
   if i==2:
    progress+=dt
    if progress<2.:return
   stage[i]=2
   vendors[i].hide()
   match i:
    0:
     world.power+=1
     note="Carga entregue  /  +1 dano"
    1:
     world.hp=world.gear.growth.life()
     note="Resgate concluído  /  vida restaurada"
    2:
     world.speed*=1.15
     note="Rede invadida  /  +15% velocidade"
   world.gear.growth.gain(world,75)
   world.gear.earn(100)
   world.mixer.cue("cash",-11.,1.15)
   note+="  •  +100 CR  +75 XP"
  message_time=3.
  break
 if p.distance_to(ROUTES[2][1])>1.65:progress=0.

func paint(world):
 var hud=world.hud
 var player=world.actors[0].p
 var center=world.map_center
 var scale=world.map_scale()
 var panel=Rect2(52,94,300,200)
 world.map_frame()
 if world.state=="map":
  for path in world.frontier.routes:
   var points=PackedVector2Array()
   for point in path:points.append(center+point*scale)
   if points.size()>1:hud.draw_polyline(points,Color("6088ac"),2.)
  for i in 2:world.label(center+Vector2((i*2-1)*68*scale,-39*scale),world.frontier.NAMES[i],17,MINT)
 for wall in world.walls:
  hud.draw_rect(Rect2(center+wall[0].position*scale,wall[0].size*scale),Color("48617a") if wall[1] else Color("768eaa"))
 for i in 4:
  if i not in world.gear.found:hud.draw_circle(center+world.frontier.POINTS[i]*scale,4.,GOLD)
 for span in world.skyline.SPANS:
  var mid=center+span*scale
  hud.draw_line(mid-Vector2(0,10*scale),mid+Vector2(0,10*scale),Color("468ca9"),3.)
  for end in [-1,1]:hud.draw_circle(mid+Vector2(0,10*scale*end),2.6,MINT)
 for block in world.blocks:
  hud.draw_circle(center+(block[1]+Vector2(0,5))*scale,2.,block[0].get_child(0).modulate)
 for i in range(1,world.actors.size()):
  var enemy=world.actors[i]
  if enemy.hp>0:hud.draw_circle(center+enemy.p*scale,3.,world.R)
 var nearest=INF
 var hint="Distrito concluído"
 for i in 3:
  if stage[i]==2:continue
  var spot=ROUTES[i][stage[i]]
  var tint=MINT if stage[i] else GOLD
  var point=center+spot*scale
  hud.draw_circle(point,6.,tint)
  hud.draw_circle(point,2.5,INK)
  var dist=player.distance_to(spot)
  var score=dist-150.*stage[i]
  if score<nearest:
   nearest=score
   hint=TASKS[i][stage[i]]+"  %dm"%ceili(dist)
  if world.state=="map":continue
  if dist<19.:
   var pos=world.cam.unproject_position(world.xyz(spot,2.2))
   if panel.grow(16).has_point(pos):continue
   hud.draw_circle(pos,13.,INK)
   hud.draw_arc(pos,13.,0,TAU,20,tint,2.)
   world.label(pos,"!" if !stage[i] else "◆",17,tint)
 if world.state=="map":return
 hud.draw_rect(Rect2(52,294,300,47),INK)
 world.label(Vector2(202,306),"MISSÕES   %d / 3"%stage.count(2),14,GOLD)
 world.label(Vector2(202,327),hint,16,Color.WHITE)
 if progress>0 and stage[2]==1 or message_time>0:
  var pos=Vector2(world.size.x*.5,96)
  hud.draw_rect(Rect2(pos-Vector2(222,18),Vector2(444,36)),INK)
  world.label(pos,"Invadindo  %d%%"%int(progress*50) if progress>0 and stage[2]==1 else note,17,MINT)
