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
 for i in 800:
  var p=s.pos if s.indoors() else w.actors[0].p
  if p.distance_to(point)<.15 or s.near(w):break
  w.axis[0]=(point-p).normalized()
  w._physics_process(1./60.)
 w.axis.fill(Vector2.ZERO)
func enter_door(door):
 walk(door)
 assert(!s.indoors() and w.net.place(w)=="")
 w.axis[0]=Vector2.UP
 for frame in 60:
  w._physics_process(1./60.)
  if s.indoors():break
 w.axis.fill(Vector2.ZERO)
 assert(s.indoors() and w.net.address.inside>.9)
 for frame in 22:w._physics_process(1./60.)
 assert(w.net.address.inside==0.)

func exit_door():
 walk(Vector2(3.11,2))
 assert(s.indoors())
 w.axis[0]=Vector2.RIGHT
 for frame in 60:
  w._physics_process(1./60.)
  if !s.indoors():break
 w.axis.fill(Vector2.ZERO)
 assert(!s.indoors())
 var i=int(w.actors[0].p.x>10.)
 assert(w.net.address.outside[i]>.9)
 for frame in 22:w._physics_process(1./60.)
 assert(w.net.address.outside[i]==0.)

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
 await snap("menu")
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
 exit_door()
 assert(s.step==s.STREET)
 assert(w.actors[0].p==w.net.FLAT)
 assert(w.net.FLAT.distance_to(w.net.PORT)>45.)
 for door in [w.net.FLAT,w.net.PORT]:
  for shop in w.blocks:assert(door.distance_to(shop[1])>12.)
  for stairs in w.skyline.SPANS:assert(door.distance_to(stairs)>16.)
  assert(!w.streets.get_point_path(Vector2i.ZERO,Vector2i(door)).is_empty())
 for i in 2:
  assert(w.net.address.relocate(s.Addr.OLD[i],s.Addr.OLD)==[w.net.FLAT,w.net.PORT][i])
  assert(w.net.address.relocate([w.net.FLAT,w.net.PORT][i]-Vector2(0,3),s.Addr.OLD)==[w.net.FLAT,w.net.PORT][i])
 await snap("north_home")
 walk(w.net.PORT)
 assert(w.actors[0].p.distance_to(w.net.PORT)<.18)
 await snap("street")
 enter_door(w.net.PORT)
 await snap("office")
 for frame in 180:w._physics_process(1./60.)
 assert(s.office.visible and s.step==s.LINK)
 await snap("stations")
 walk(s.POINTS[s.LINK])
 tap()
 assert(w.state=="services" and w.net.list_ids(w)==[3,0,1,2])
 await snap("lobby")
 w.net.activate(w,0)
 for i in 120:w._physics_process(1./60.)
 assert(s.staff.size()==2 and s.uniform.get_node("Skeleton3D").get_bone_pose_position(0).y<-.19)
 await snap("seat")
 for i in 52:w._physics_process(1./60.)
 assert(s.uniform.get_node("Skeleton3D").get_bone_pose_position(0)==Vector3.ZERO)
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
 var c=s.Case
 assert(s.step==c.LOG and w.gear.credits==money+160 and !s.lyra.visible)
 s.restore(w,[21,Vector2(1,0),1,true])
 assert(s.step==c.LOG and w.gear.credits==money+160)
 tap()
 tap()
 exit_door()
 walk(Vector2(4,s.Addr.NORTH))
 walk(Vector2(4,-5.25))
 for key in [c.COWORKER,c.REGISTRY,c.SHOP]:
  assert(s.step==key)
  walk(s.target())
  assert(s.near(w))
  tap()
  if key!=c.SHOP:tap()
 assert(s.step==c.FILES)
 tap(2)
 assert(s.step==c.WRONG and !s.case.evidence)
 tap()
 w.mixer.set_mode(1)
 tap(1)
 assert(s.step==c.PLAYBACK and s.case.evidence and s.case.voice.playing)
 assert(is_equal_approx(s.case.voice.stream.get_length(),3.))
 await snap("audio")
 tap(0)
 assert(s.step==c.PLAYBACK)
 tap(1)
 assert(s.step==c.RETURN_HOME and s.target()==w.net.FLAT)
 walk(Vector2(4,-5.25))
 walk(Vector2(4,s.Addr.NORTH))
 enter_door(w.net.FLAT)
 walk(s.target())
 tap()
 assert(s.step==c.TALK)
 await snap("desk")
 w.slot.selected=1
 w.slot.save_run(w)
 for i in 3:
  w.slot.load_run(w)
  tap(i)
  assert(s.step==c.REACTION and s.case.lead==i)
  tap()
  tap()
  assert(s.step==s.VISIT and s.home.visible)
 assert(w.net.place(w)=="home")
 tap()
 assert(w.state=="services" and w.net.mode=="home")
 var cash=w.gear.credits
 var life=w.net.life
 life.choose(w,3)
 life.choose(w,0)
 await snap("placement")
 life.choose(w,3)
 life.choose(w,0)
 life.choose(w,2)
 life.choose(w,3)
 assert(w.gear.credits==cash-65 and life.pieces[0].visible and life.turns[0]==1)
 life.back(w)
 await snap("flat")
 w.net.close(w)
 w.slot.selected=2
 exit_door()
 assert(!s.indoors() and w.net.walker.visible and s.step==s.DONE)
 await snap("door")
 enter_door(w.net.PORT)
 assert(s.office.visible)
 for i in [2,1,0]:
  walk(s.Addr.SEATS[i%2])
  tap()
  assert(w.state=="services" and w.net.seat==i%2)
  w.net.activate(w,i)
  for tick in 172:w._physics_process(1./60.)
  assert(w.dungeon.index==i and w.net.running==i and !w.net.walker.visible and w.actors[0].n.visible)
  w.slot.save_run(w)
  w.slot.new_game(w)
  w.slot.load_run(w)
  assert(w.net.running==i and w.net.owned==1 and s.case.lead==2)
  if i>0:w.net.leave(w)
  else:
   var balance=w.gear.credits
   assert(!w.net.complete(w))
   w.loot.cleared=true
   w.loot.advance(w)
   assert(w.state=="upgrade" and w.gear.credits==balance+120)
   assert(!w.net.complete(w) and w.net.accepted==6)
   w.net.leave(w)
 assert(s.step==s.WORK and life.pieces[0].visible)
 w.slot.save_run(w)
 w.slot.new_game(w)
 w.slot.load_run(w)
 assert(s.office.visible and w.net.place(w)=="port")
 exit_door()
 assert(!s.indoors() and w.net.walker.visible)
 w.gear.credits=3000
 enter_door(w.net.FLAT)
 assert(s.home.visible and w.state=="play")
 await snap("inside")
 walk(Vector2(.85,.1))
 tap()
 assert(w.net.mode=="home")
 life.choose(w,4)
 for row in [1,2]:
  life.choose(w,row)
  life.choose(w,3)
 life.choose(w,3)
 assert(life.ready_net())
 await snap("rig")
 life.back(w)
 life.choose(w,1)
 life.tick_home(w,2.)
 assert(life.energy==100 and life.food<100)
 life.choose(w,0)
 assert(life.food>0)
 life.advance(168)
 assert(!life.ready_net() and life.pace()<1.)
 life.choose(w,2)
 await snap("bills")
 for j in 3:life.choose(w,j)
 assert(life.ready_net())
 life.back(w)
 life.choose(w,4)
 life.choose(w,3)
 assert(w.net.mode=="port" and w.net.remote)
 w.net.activate(w,1)
 assert(w.dungeon.index==1)
 w.net.leave(w)
 assert(s.home.visible)
 w.net.owned|=1<<4
 life.pieces[4].show()
 w.net.remote=true
 w.net.activate(w,0)
 for tick in 120:w._physics_process(1./60.)
 assert(s.step==s.LOGIN and s.home.visible and !s.office.visible)
 await snap("recliner")
 for tick in 52:w._physics_process(1./60.)
 assert(w.dungeon.index==0)
 w.net.leave(w)
 exit_door()
 assert(!s.indoors())
 for site in [Vector2(-27,-5.25),Vector2(11,-5.25)]:
  w.actors[0].p=site
  w.follow(site,1.)
  w.gear.tick(w,0.)
  tap()
  var food=site.x<0.
  assert(w.state=="services" and w.net.mode==("food" if food else "clinic"))
  var field="food" if food else "energy"
  var funds=w.gear.credits
  life.set(field,95)
  w.net.activate(w,0)
  assert(life.get(field)==100 and w.gear.credits==funds-(10 if food else 14))
  var balance=w.gear.credits
  w.net.activate(w,0)
  assert(balance==w.gear.credits)
  await snap(w.net.mode)
  w.net.close(w)
 for spot in [Vector2(28,27),Vector2(-71,8),Vector2(70,8),Vector2(-10,-3)]:
  w.actors[0].p=spot
  w.slide(w.actors[0],Vector2.ZERO)
  w.net.sync(w)
  w.city.animate(.01,spot)
  w.gear.tick(w,0.)
  w.follow(spot,1.)
  await snap("street"+str(int(spot.x)))
 w.screen("map")
 await snap("district")
 w.screen("play")
 var t=w.net.trail
 for zone in 3:
  var gate=w.dungeon.GATES[zone]
  var inward=gate.normalized()
  w.actors[0].p=gate-inward*1.5
  w.axis[0]=inward.orthogonal()
  for j in 4:w._physics_process(1./60.)
  assert(t.zone<0 and w.net.place(w)=="")
  w.axis[0]=inward
  for j in 60:
   w._physics_process(1./60.)
   if t.zone>=0:break
  assert(t.zone==zone and w.dungeon.index<0)
  w.axis[0]=Vector2.UP
  for j in 230:w._physics_process(1./60.)
  w.axis[0]=Vector2(signf(t.TARGETS[zone].x),0.)
  for j in 30:w._physics_process(1./60.)
  assert(t.near())
  tap()
  assert(t.reading)
  await snap("tunnel"+str(zone))
  tap()
  for j in 55:
   if absf(t.pos.x)<.1:break
   w.axis[0]=Vector2(-signf(t.pos.x),0.)
   w._physics_process(1./60.)
  w.axis[0]=Vector2.DOWN
  for j in 300:
   w._physics_process(1./60.)
   if t.zone<0:break
  assert(t.zone<0 and w.dungeon.gate(w.actors[0].p)<0)
  for j in 5:w._physics_process(1./60.)
  assert(t.zone<0)
 assert(t.found==7)
 w.slot.save_run(w)
 w.slot.new_game(w)
 w.slot.load_run(w)
 assert(t.found==7 and life.built and life.turns[0]==1 and life.due[0]==11)
 w.slot.selected=0
 w.slot.load_run(w)
 assert(s.step==s.ASK and w.net.owned==0)
 print("SHIFT OK")
 for frame in 6:await process_frame
 w.queue_free()
 s=null
 await process_frame
 quit()
