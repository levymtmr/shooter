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
 assert(a.blocked(Vector2(6,0),Vector2(6,8),false))
 assert(!a.blocked(Vector2(6,0),Vector2(6,8),true))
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
 print("OK")
 quit()
