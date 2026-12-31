extends SceneTree
func _initialize():
 run.call_deferred()
func run():
 var w=load("res://main.tscn").instantiate()
 w.gear.path="user://demo%d.cfg"%Time.get_ticks_usec()
 root.add_child(w)
 w.set_physics_process(false)
 w.mixer.set_mode(2)
 w.screen("play")
 var car=w.city.avenue.cars[1]
 w.city.avenue.distances[1]=95.
 w.city.animate(0.,Vector2.ZERO)
 for p in [Vector2.ZERO,Vector2(-15,-3),Vector2(-11,-10),Vector2(11,-10),Vector2(-27,-10),Vector2(-4,-5)]:
  w.actors[0].p=p
  w.slide(w.actors[0],Vector2.ZERO)
  w.focus=p
  w.follow(p,1.)
  await snap(w,"city"+str(int(p.x)))
 w.hud.hide()
 w.cam.position=car.position+Vector3(4.5,2.9,5.2)
 w.cam.look_at(car.position+Vector3.UP*.6)
 await snap(w,"auto")
 var n=w.city.people[2]
 w.cam.position=n.position+Vector3(3.4,2.2,3.7)
 w.cam.look_at(n.position+Vector3.UP)
 await snap(w,"walker")
 var pos=Vector2(-11,-4)
 w.actors[0].p=pos
 w.slide(w.actors[0],Vector2.ZERO)
 w.focus=pos
 w.follow(pos,1.)
 var start=w.at(pos+Vector2.RIGHT*1.6,1.24)
 w.impacts.muzzle(start,Vector3.RIGHT,true)
 w.ordnance.scar(w,pos+Vector2.RIGHT*4.)
 w.ordnance.trace(w,start,start+Vector3.RIGHT*5.)
 w.cam.position=w.at(pos+Vector2(5,8),7)
 w.cam.look_at(start)
 await snap(w,"flash")
 w.impacts.tick(.11)
 await snap(w,"smoke")
 w.dungeon.switch(w,0)
 w.follow(w.actors[0].p,1.)
 await snap(w,"dungeon")
 w.impacts.debug=true
 w.loot.drop(w,9,Vector2(2,0))
 w.loot.tick(w,Vector2.ZERO,1.)
 w.impacts.contacts(w,3.)
 await snap(w,"drop")
 for i in 3:
  w.wave=5
  w.encounter.saved_room=2+i
  w.spawn()
  w.focus=Vector2(-3,-9)
  w.follow(w.focus,1.)
  await snap(w,"edge"+str(i))
 w.impacts.debug=false
 for f in 60:await process_frame
 var timer=Time.get_ticks_usec()
 for f in 120:await process_frame
 print("Static arena render, 120 frames: ",120000000./(Time.get_ticks_usec()-timer))
 w.wave=10
 w.spawn()
 w.hud.show()
 w.screen("play")
 var peak=0
 var samples=[]
 var max_units=0
 for f in 360:
  w.hp=100
  w.axis[0]=Vector2.from_angle(f*.041)*.52
  w.axis[1]=Vector2.from_angle(f*.027)
  w._physics_process(1./60.)
  await process_frame
  if f==59:timer=Time.get_ticks_usec()
  if f>=60:
   var now=Time.get_ticks_usec()
   samples.append(now-timer)
   timer=now
   peak=maxi(peak,RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME))
   max_units=maxi(max_units,w.actors.filter(func(a):return a.n.visible and a.role!="player").size())
 samples.sort()
 print("Combat 300 frames fps=",300000000./samples.reduce(func(a,b):return a+b)," p95_ms=",samples[284]/1000.," draws_peak=",peak," enemies=",max_units," scale=",root.scaling_3d_scale)
 await snap(w,"combat")
 w.mixer.music.stop()
 w.mixer.rain.stop()
 await create_timer(.4).timeout
 w.queue_free()
 await create_timer(.2).timeout
 quit()
func snap(w,key):
 w.hud.queue_redraw()
 for f in 6:await process_frame
 root.get_texture().get_image().save_png("res://../.local/visual-"+key+".png")
 print(key," draws ",RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME))
