extends SceneTree
var w
var s
func _initialize():run.call_deferred()
func tap(i=0):
 var e=InputEventScreenTouch.new()
 e.position=s.button(w,i).get_center()
 e.pressed=true
 w._input(e)
func walk(point):
 for i in 250:
  var p=s.pos if s.indoors() else w.actors[0].p
  if p.distance_to(point)<.15 or s.near(w):break
  w.axis[0]=(point-p).normalized()
  w._physics_process(1./60.)
 w.axis.fill(Vector2.ZERO)
func snap(key):
 print(key," ",s.step)
 if DisplayServer.get_name()=="headless":return
 w.hud.queue_redraw()
 for i in 5:await process_frame
 root.get_texture().get_image().save_png("res://../.local/shift-"+key+".png")
func run():
 w=load("res://main.tscn").instantiate()
 w.gear.path="user://shift-test%d.cfg"%Time.get_ticks_usec()
 root.add_child(w)
 w.set_physics_process(false)
 w.mixer.set_mode(2)
 s=w.shift
 w.slot.new_game(w)
 for i in 120:w._physics_process(1./60.)
 await snap("home")
 tap()
 walk(s.POINTS[s.COFFEE])
 assert(s.near(w))
 tap()
 tap()
 assert(s.bills)
 tap()
 walk(s.POINTS[s.CHANGE])
 assert(s.near(w))
 tap()
 walk(s.POINTS[s.LEAVE])
 tap()
 assert(s.step==s.STREET)
 walk(s.STOP)
 await snap("street")
 assert(s.near(w))
 tap()
 await snap("office")
 tap()
 walk(s.POINTS[s.LINK])
 tap()
 for i in 98:w._physics_process(1./60.)
 assert(s.step==s.PURGE and w.dungeon.index==0)
 for a in w.actors.slice(1):
  if a.hp>0:w.hit(a,10000)
 for i in 5:w._physics_process(1./60.)
 assert(s.step==s.FIX_A)
 await snap("server")
 for step in range(s.FIX_A,s.SCAN+1):
  w.actors[0].p=Vector2.ZERO
  walk(s.POINTS[step])
  assert(s.near(w))
  tap()
 assert(s.step==s.ASK)
 w.screen("pause")
 w.slot.save_run(w)
 w.slot.new_game(w)
 w.slot.load_run(w)
 assert(s.step==s.ASK and s.lyra.visible)
 await snap("lyra")
 tap(1)
 assert(s.choice==1 and s.step==s.ANSWER)
 tap()
 tap()
 tap()
 assert(s.step==s.REPORT and w.dungeon.index==-1)
 var money=w.gear.credits
 tap()
 assert(s.step==s.DONE and w.gear.credits==money+160 and !s.lyra.visible)
 print("SHIFT OK")
 w.queue_free()
 await process_frame
 quit()
