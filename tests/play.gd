extends SceneTree
func _initialize():
 run.call_deferred()
func run():
 var a=load("res://main.tscn").instantiate()
 a.gear.path="user://test-gear-%d.cfg"%Time.get_ticks_usec()
 root.add_child(a)
 await process_frame
 assert(a.mixer.clips.size()==7)
 assert(a.mixer.music.stream.loop and a.mixer.rain.stream.loop)
 assert(a.mixer.music.stream.get_length()>47.9)
 a.mixer.set_mode(1)
 assert(a.mixer.music.stream_paused and !a.mixer.rain.stream_paused)
 a.mixer.set_mode(2)
 assert(a.mixer.rain.stream_paused)
 a.mixer.set_mode(0)
 a.mixer.cue("shot")
 assert(a.mixer.voices[0].playing)
 a.mixer.set_mode(2)
 assert(a.lighting.sun.shadow_enabled and a.lighting.env.glow_enabled)
 assert(a.lighting.env.adjustment_color_correction!=null)
 a.lighting.quality(true)
 assert(!a.lighting.sun.shadow_enabled and !a.lighting.lamps[0].visible)
 a.lighting.quality(false)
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
 for k in 42:a._physics_process(1./60)
 assert(a.state=="upgrade")
 assert(a.gear.credits==120)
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
 var balance=a.gear.credits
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
 assert(a.gear.credits==balance+300)
 assert(a.power==damage+1 and a.hp==100 and a.speed>pace)
 a.spawn()
 assert(city.stage.count(2)==3)
 a.screen("dead")
 a._input(touch)
 assert(city.stage.count(0)==3 and a.power==1)
 var g=a.gear
 var mid=a.size*.5
 a.actors[0].p=Vector2(-11,-5)
 g.tick(a,.016)
 assert(g.nearby!="")
 touch.position=g.shop(a).get_center()
 a._input(touch)
 assert(a.state=="shop")
 g.credits=0
 touch.position=g.row(mid,1).get_center()
 a._input(touch)
 assert(!g.owned.has(1))
 g.earn(1000)
 a._input(touch)
 a._input(touch)
 assert(g.credits==880 and g.equipped[0]==1)
 for i in [1,2]:
  touch.position=g.category(mid,i).get_center()
  a._input(touch)
  touch.position=g.row(mid,1).get_center()
  a._input(touch)
 assert(g.credits==590 and g.equipped[1]==4 and a.times[4]==.75)
 assert(a.attachments[0].visible and a.attachments[2].visible)
 g.select(a,6)
 g.select(a,8)
 a.spawn()
 assert(a.ammo==45 and a.times[1]==1.4)
 a.hp=100
 a.fx("shot",Vector2.ZERO,Vector2.ZERO,1.,Vector3.ONE,.8)
 a.screen("play")
 a._physics_process(1./60)
 assert(a.hp==95)
 a.screen("shop")
 touch.position=g.close_rect(mid).get_center()
 a._input(touch)
 touch.position=g.bag(a).get_center()
 a._input(touch)
 assert(a.state=="bag")
 g.select(a,2)
 assert(!g.owned.has(2))
 g.select(a,0)
 var saved=load("res://gear.gd").new()
 saved.path=g.path
 saved.restore()
 assert(saved.credits==320 and saved.equipped==[0,4] and saved.owned.has(7))
 a.screen("play")
 a.spawn()
 a.axis[0]=Vector2.RIGHT
 a.axis[1]=Vector2.RIGHT
 a.fire=0.
 a._physics_process(1./60)
 assert(a.actors[0].motion.kick>0.)
 a._physics_process(1./60)
 assert(a.actors[0].parts[3].rotation.z>0.)
 assert(a.actors[0].parts[1].position.x!=a.actors[0].parts[2].position.x)
 for i in 6:a.impacts.blast(Vector3.ZERO,false)
 a.impacts.tick(.016)
 assert(a.impacts.mesh.visible_instance_count==256)
 a.hp=1
 a.fx("shot",a.actors[0].p,Vector2.ZERO,1.,Vector3.ONE,.8)
 a._physics_process(1./60)
 assert(a.ending=="dead")
 for i in 60:a._physics_process(1./60)
 assert(a.state=="dead" and a.actors[0].parts[0].rotation.z>1.)
 touch.position=a.tile(0).get_center()
 a._input(touch)
 assert(a.actors[0].motion.fall<0 and a.impacts.mesh.visible_instance_count==0)
 DirAccess.remove_absolute(ProjectSettings.globalize_path(g.path))
 a.screen("pause")
 a.mixer.music.stop()
 a.mixer.rain.stop()
 await create_timer(.4).timeout
 a.queue_free()
 await create_timer(.2).timeout
 print("OK")
 quit()
