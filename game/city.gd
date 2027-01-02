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
var avenue=preload("res://avenue.gd").new()
var terminal
var people=[]
var shelters=[]
var vendors=[]
var elapsed=0.
var note=""
var message_time=0.
var progress=0.

func setup(world,kit):
 avenue.setup(world,kit)
 for i in 24:
  people.append(kit.citizen(world,i%3))
  people.back().set_instance_shader_parameter("dye",[Vector3.ONE,Vector3(.34,.73,1.5),Vector3(1.25,.36,.54),Vector3(.62,1.3,.51)][i%4])
 for i in 3:
  vendors.append(kit.citizen(world,2))
 if !kit.models.has("terminal"):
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

func animate(dt,player,raised=false):
 elapsed+=dt
 avenue.drive(dt,player,raised)
 for shelter in shelters:
  var rel=Vector2(shelter.position.x,shelter.position.z)-player
  var hide_roof=absf(rel.x-rel.y)<2.7 and rel.y>-.6 and rel.y<3.4
  shelter.scale.y=move_toward(shelter.scale.y,.22 if hide_roof else 1.,dt*4.)
 for i in people.size():
  var person=people[i]
  var speed=1.23+.127*(i%5)
  var t=elapsed*speed+int(i/4)*16.+i%4*3.
  # The last eight walkers patrol both sides of the freight approach.
  var outer=i>=16
  var length=36. if outer else 96.
  var x=pingpong(t,length)+((57. if i%4<2 else -93.) if outer else -48.)
  var phase=t*(5.52+.18*(i%3))
  var step=sin(phase)
  var turn=fposmod(t,length)
  var weight=smoothstep(0.,.65,minf(turn,length-turn))
  var facing=0. if fposmod(t,2.*length)<length else PI
  var roll=.046*step*weight
  var lane=[-17.45,18.4,-5.32,5.32][i%4]
  if outer:lane=7.1 if i%2 else -7.1
  elif i%4>=2:
   var stairs=minf(abs(abs(x)-19.),abs(abs(x)-35.))
   if lane<0:stairs=minf(stairs,abs(x))
   lane-=signf(lane)*1.16*clampf(2.6-stairs,0.,1.)
  person.position=Vector3(x,.021*step*step*weight,lane)
  person.rotation=Vector3(roll,lerp_angle(person.rotation.y,facing,1.-exp(-dt*8.) if dt else 1.)+roll*.17,-.045*weight)
  if absf(player.x-x)>18. or absf(player.y-lane)>16.:continue
  var bones=person.get_node_or_null("Skeleton3D")
  if bones:bones.stroll(-.446*step*weight,phase,weight)
  if bones:continue
  person.set_instance_shader_parameter(&"limb_a",Vector4(-.446*step*weight,0,0,0))
  for j in 2:
   var leg=person.get_child(j)
   var side=1 if j else -1
   var lift=maxf(0.,-cos(phase)*side)*weight
   leg.rotation.z=-.392*step*side*weight+.133*lift
   leg.set_instance_shader_parameter(&"limb_a",Vector4(-.155*lift,.097*lift,0,0))
 for i in vendors.size():
  var vendor=vendors[i]
  var offset=player-Vector2(vendor.position.x,vendor.position.z)
  var target=-offset.angle() if offset.length_squared()<12. else -PI*.5
  vendor.rotation.y=lerp_angle(vendor.rotation.y,target,1.-exp(-dt*4.))
  var bones=vendor.get_node_or_null("Skeleton3D")
  if bones:bones.stroll(.076*sin(elapsed*2.+i),elapsed,0.)
  if !bones:vendor.set_instance_shader_parameter(&"limb_a",Vector4(.076*sin(elapsed*2.+i),0,0,0))

func tick(world,p,dt):
 animate(dt,p,world.actors[0].n.position.y>1.3)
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
  hud.draw_polyline(Transform2D(0.,Vector2.ONE*scale,0.,center)*avenue.chart,Color("62899d"),2.)
  var en=int(world.lang.english)
  for j in 3:
   var at=center+Vector2((j-1)*196,-world.size.y*.5+76)
   hud.draw_circle(at-Vector2(75,0),5.,[world.C,Color("ff295b"),world.Y][j])
   world.label(at,[["Refeições","Meals"],["Clínica","Clinic"],["Equipamento","Equipment"]][j][en],15)
  for car in avenue.cars:hud.draw_circle(center+Vector2(car.position.x,car.position.z)*scale,2.,Color.WHITE)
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
  hud.draw_circle(center+(block[1]+Vector2(0,5))*scale,4.8 if world.state=="map" else 2.,block[0].get_child(0).modulate)
 for i in range(1,world.actors.size()):
  var enemy=world.actors[i]
  if enemy.hp>0:hud.draw_circle(center+enemy.p*scale,3.,world.R)
 if !world.shift.active() or world.shift.on_street():
  for door in [world.net.PORT,world.net.FLAT]:
   var pin=center+door*scale
   hud.draw_circle(pin,4.,MINT if door==world.net.PORT else GOLD)
   if world.state=="map":world.label(pin+Vector2(0,-32 if door==world.net.PORT else 24),"VEKTOR" if door==world.net.PORT else "412",16)
 if world.shift.on_street():
  var stop=center+world.shift.target()*scale
  hud.draw_circle(stop,6.,GOLD)
  world.label(stop-Vector2(0,16),world.shift.Case.MARKERS.get(world.shift.step,"NEXUS" if world.shift.step==world.shift.LINK else "VEKTOR"),14,GOLD)
  return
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
