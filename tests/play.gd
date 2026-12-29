extends SceneTree
func _initialize():
 run.call_deferred()
func run():
 var a=load("res://main.tscn").instantiate()
 root.add_child(a)
 await process_frame
 var touch=InputEventScreenTouch.new()
 touch.pressed=true
 touch.position=a.tile(0).get_center()
 a._input(touch)
 assert(a.state=="play")
 assert(a.blocked(Vector2(6,0),Vector2(6,5.5),false))
 assert(!a.blocked(Vector2(6,0),Vector2(6,5.5),true))
 a.axis[1]=Vector2.RIGHT
 for i in 600:
  a.hp=100
  a._physics_process(1./60)
  if i%100==0:a.action(i/100%5)
 assert(a.ammo<30)
 for j in range(1,16):
  if a.actors[j].hp>0:a.hit(a.actors[j],100)
 a._physics_process(.016)
 assert(a.state=="upgrade")
 a._input(touch)
 assert(a.wave==2)
 assert(a.blocked(Vector2(11,0),Vector2(11,20),true))
 a.axis[1]=Vector2.ZERO
 a.axis[0]=Vector2.RIGHT
 for i in 300:
  a.hp=100
  a._physics_process(1./60)
 assert(a.actors[0].p.x>28 and a.focus.distance_to(a.actors[0].p)<1.)
 assert(abs(a.cam.position.x-a.focus.x)<.01)
 a.axis[0]=Vector2.ZERO
 a.actors[0].p=Vector2(35,-18)
 for i in 2400:
  a.hp=100
  a._physics_process(1./60)
 for enemy in a.actors:
  if enemy.hp>0:assert(enemy.p.distance_to(a.actors[0].p)<10.)
 a.follow(Vector2(11,-17),1.)
 for b in a.blocks:
  if b[1]==Vector2(11,-11):assert(b[0].scale.y<.1)
 var city=a.city
 city.reset()
 var damage=a.power
 var pace=a.speed
 a.hp=40
 for i in 3:
  city.tick(a,city.ROUTES[i][0],.016)
  assert(city.stage[i]==1)
  city.tick(a,city.ROUTES[i][1],.016)
  if i==2:
   assert(city.stage[i]==1)
   city.tick(a,Vector2.ZERO,.016)
   assert(city.progress==0.)
   for j in 130:city.tick(a,city.ROUTES[i][1],.016)
  assert(city.stage[i]==2)
 assert(a.power==damage+1 and a.hp==100 and a.speed>pace)
 a.spawn()
 assert(city.stage.count(2)==3)
 a.screen("dead")
 a._input(touch)
 assert(city.stage.count(0)==3 and a.power==1)
 print("OK")
 quit()
