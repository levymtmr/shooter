extends SceneTree
func _initialize():
 run.call_deferred()
func run():
 var a=load("res://main.tscn").instantiate()
 a.gear.path="user://test-gear-%d.cfg"%Time.get_ticks_usec()
 root.add_child(a)
 await process_frame
 assert(a.mixer.clips.size()==11)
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
 for i in 180:a._physics_process(1./60)
 assert(a.dungeon.index<0 and a.state=="play")
 for i in range(1,16):assert(!a.actors[i].n.visible and a.actors[i].hp==0)
 a.actors[0].p=a.dungeon.GATES[0]
 touch.position=a.gear.shop(a).get_center()
 a._input(touch)
 assert(a.dungeon.index==0 and a.actors[1].hp>0)
 touch.position=a.tile(0).get_center()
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
 assert(a.gear.credits==80)
 touch.position=a.tile(0).get_center()
 a._input(touch)
 assert(a.wave==2)
 a.screen("pause")
 touch.position=a.dungeon.back(a.size*.5).get_center()
 a._input(touch)
 assert(a.dungeon.index==-1 and a.actors[0].p==a.dungeon.GATES[0])
 a.actors[0].p=Vector2.ZERO
 touch.position=a.tile(0).get_center()
 a.axis[1]=Vector2.ZERO
 a.axis[0]=Vector2.RIGHT
 for i in 300:
  a.hp=100
  a._physics_process(1./60)
 assert(a.actors[0].p.x>28 and a.focus.distance_to(a.actors[0].p)<1.)
 assert(abs(a.cam.position.x-a.offset.x-a.focus.x)<.01)
 a.axis[0]=Vector2.ZERO
 var walker=a.actors[0]
 for span in a.skyline.SPANS:
  walker.p=span+Vector2(0,10.2)
  for j in 102:
   a.slide(walker,Vector2(0,-.1))
   a.skyline.update(a,walker.p,.016)
  assert(walker.n.position.y==3.)
  a.slide(walker,Vector2(1.2,0))
  assert(walker.p.x==span.x)
  for j in 102:
   a.slide(walker,Vector2(0,-.1))
   a.skyline.update(a,walker.p,.016)
  assert(a.skyline.active==-1 and walker.n.position.y==0.)
 for shop_block in a.blocks:
  walker.p=shop_block[1]+Vector2(0,5.9)
  for j in 50:a.slide(walker,Vector2(0,-.1))
  a.follow(walker.p,.1)
  a.gear.tick(a,.016)
  assert(shop_block[4].visible and a.gear.nearby==shop_block[3])
  for j in 50:a.slide(walker,Vector2(0,.1))
  assert(walker.p.y>shop_block[1].y+5.8)
 a.actors[0].p=Vector2(35,-18)
 for i in 2400:
  a.hp=100
  a._physics_process(1./60)
 for enemy in a.actors:
  if enemy.hp>0:assert(enemy.p.distance_to(a.actors[0].p)<10.)
 a.follow(Vector2(11,-17),1.)
 for b in a.blocks:
  if b[1]==Vector2(11,-11):assert(b[0].scale.y<.2)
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
 a.dungeon.switch(a,1)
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
 for room in 2:
  a.dungeon.switch(a,room)
  for wave in [4,5,6,10]:
   a.wave=wave
   a.spawn()
   assert((a.actors[15].hp>0)==(wave%5==0))
   var modes={}
   var fire_count=0
   for j in 390:
    a.hp=100
    a._physics_process(1./60)
    for b in a.actors:
     if b.hp>0 and b.role!="player":
      modes[b.mode]=true
      if b.motion.kick>.8:fire_count+=1
   print(room," ",wave," ",modes," ",fire_count)
   assert(modes.has("flank") and modes.has("hide") and modes.has("peek") and fire_count>0)
  a.dungeon.switch(a,-1)
  assert(a.actors[15].hp==0 and !a.actors[15].n.visible)
 # Exercise the real wave transition and both exits, not just direct spawns.
 for room in 2:
  a.actors[0].p=a.dungeon.GATES[room]
  touch.position=g.shop(a).get_center()
  a._input(touch)
  assert(a.dungeon.index==room)
  for level in range(1,11):
   assert(a.wave==level)
   assert((a.actors[15].hp>0)==(level%5==0))
   for j in range(1,16):
    if a.actors[j].hp>0:a.hit(a.actors[j],1000)
   for frame in 42:a._physics_process(1./60)
   assert(a.state=="upgrade")
   assert(a.loot.opened and a.loot.total>=1)
   if level%5==0:assert(a.loot.last.begins_with("LENDÁRIO"))
   touch.position=a.tile(0).get_center() if level<10 else a.dungeon.back(mid).get_center()
   a._input(touch)
  assert(a.dungeon.index==-1 and a.state=="play")
  assert(a.power==1 and a.actors[0].p==a.dungeon.GATES[room])
  for j in range(1,16):assert(!a.actors[j].n.visible)
 # Physical controller input, chest, exclusive drops, trade and reload.
 var fresh=load("res://gear.gd").new()
 fresh.path=g.path
 a.gear=fresh
 g=fresh
 g.apply(a)
 a.actors[0].p=a.dungeon.GATES[0]
 press(a,JOY_BUTTON_A)
 assert(a.dungeon.index==0 and a.pad.active)
 var stick=InputEventJoypadMotion.new()
 stick.axis=JOY_AXIS_LEFT_X
 stick.axis_value=.1
 a._input(stick)
 assert(a.axis[0]==Vector2.ZERO)
 stick.axis_value=1.
 a._input(stick)
 stick.axis=JOY_AXIS_RIGHT_X
 a._input(stick)
 a.fire=0.
 a._physics_process(1./60)
 assert(a.actors[0].p.x>0 and a.ammo==29)
 a._joy_connection(stick.device,false)
 assert(a.state=="pause" and !a.pad.active)
 press(a,JOY_BUTTON_START)
 var loot=a.loot
 loot.tick(a,loot.pos,.1)
 assert(!loot.opened)
 for i in range(1,4):a.hit(a.actors[i],1000)
 loot.tick(a,loot.pos,.1)
 assert(loot.opened and loot.total>=1)
 var count=loot.total
 loot.tick(a,loot.pos,.1)
 assert(loot.total==count)
 for n in 100:
  assert(loot.roll(a,true)<15 and loot.roll(a,false)<15)
 for wave in [5,10]:
  a.wave=wave
  a.spawn()
  a.hit(a.actors[15],1000)
  assert(loot.total==1 and loot.last.begins_with("LENDÁRIO"))
  assert(g.owned.has(15) or g.owned.has(16))
 assert(g.owned.has(17) or g.owned.has(18))
 press(a,JOY_BUTTON_START)
 press(a,JOY_BUTTON_X)
 assert(a.dungeon.index==-1 and !loot.chest.visible)
 if !g.owned.has(15):g.collect(15)
 if !g.owned.has(16):g.collect(16)
 g.collect(15)
 press(a,JOY_BUTTON_DPAD_UP)
 press(a,JOY_BUTTON_DPAD_LEFT)
 press(a,JOY_BUTTON_A)
 assert(g.equipped[0]==15 and g.damage==8)
 press(a,JOY_BUTTON_RIGHT_SHOULDER)
 press(a,JOY_BUTTON_DPAD_LEFT)
 press(a,JOY_BUTTON_A)
 assert(g.equipped[1]==16 and g.incoming==1)
 press(a,JOY_BUTTON_X)
 assert(g.counts[16]==1)
 press(a,JOY_BUTTON_B)
 a.actors[0].p=Vector2(-11,-5)
 g.tick(a,.016)
 press(a,JOY_BUTTON_A)
 assert(a.state=="shop")
 press(a,JOY_BUTTON_DPAD_LEFT)
 var prior=g.credits
 press(a,JOY_BUTTON_X)
 assert(g.credits==prior)
 press(a,JOY_BUTTON_X)
 assert(g.credits==prior+300 and g.counts[15]==1)
 press(a,JOY_BUTTON_X)
 press(a,JOY_BUTTON_X)
 assert(g.credits==prior+300)
 var restored=load("res://gear.gd").new()
 restored.path=g.path
 restored.restore()
 assert(restored.equipped==[15,16] and restored.counts[15]==1 and restored.credits==prior+300)
 # Fuse, bounce, damage falloff and blast occlusion in the foundry.
 a.dungeon.switch(a,0)
 a.actors[0].n.rotation.y=0.
 press(a,JOY_BUTTON_DPAD_DOWN)
 assert(a.ordnance.fuse>0 and a.ordnance.grenade.visible)
 var fuse=a.ordnance.fuse
 a.action(5)
 assert(a.ordnance.fuse==fuse and a.cd[5]==4.)
 var bounced=false
 for j in 62:
  a.ordnance.tick(a,1./60)
  if j>35 and a.ordnance.velocity.y>0.:bounced=true
 assert(bounced and a.ordnance.fuse>0.)
 a.ordnance.grenade.position=Vector3(7.5,.22,6)
 a.ordnance.velocity=Vector3.ZERO
 for j in [1,2,3]:a.actors[j].hp=40
 a.actors[1].p=Vector2(7,6)
 a.actors[2].p=Vector2(4,6)
 a.actors[3].p=Vector2(12.5,6)
 a.ordnance.tick(a,1./60)
 assert(a.actors[1].hp<a.actors[2].hp and a.actors[2].hp<40)
 assert(a.actors[3].hp==40 and !a.ordnance.grenade.visible)
 a.spawn()
 assert(a.ordnance.fuse==0 and !a.ordnance.puffs[0].node.visible)
 touch.position=a.center(5)
 a._input(touch)
 assert(a.ordnance.fuse>0)
 a.ordnance.grenade.position=Vector3(8.24,1.,6)
 a.ordnance.velocity=Vector3(10,0,0)
 a.ordnance.tick(a,1./60)
 assert(a.ordnance.velocity.x<0.)
 a.action(3)
 assert(a.ordnance.puffs[0].node.visible)
 a.dungeon.switch(a,-1)
 a.screen("shop")
 g.nearby="ION TECH"
 g.credits=2000
 for id in range(19,23):
  g.select(a,id)
  assert(g.model==id-16 and g.equipped[0]==id)
  assert(a.ammo==g.capacity())
  assert(a.arsenal.weapons[id-19].visible)
 assert(g.credits==770)
 var loaded=load("res://gear.gd").new()
 loaded.path=g.path
 loaded.restore()
 assert(loaded.equipped[0]==22)
 a.dungeon.switch(a,0)
 for id in range(19,23):
  g.select(a,id)
  a.spawn()
  for j in range(1,16):
   a.actors[j].hp=100 if j<=2 else 0
   a.actors[j].p=Vector2(4+j*2,0)
  var me=a.actors[0]
  a.arsenal.fire(a,me,Vector2.RIGHT)
  assert(me.motion.kick>0.)
  if id==22:
   assert(a.arsenal.rockets[0].life>0)
   for step in 30:a.arsenal.tick(a,1./60)
   assert(a.arsenal.rockets[0].life<=0)
  assert(a.actors[1].hp<100)
  if id>=21:assert(a.actors[2].hp<100)
  else:assert(a.actors[2].hp==100)
 a.dungeon.switch(a,-1)
 assert(a.arsenal.tanks[0].hp==0)
 a.dungeon.switch(a,1)
 var tank=a.arsenal.tanks[0]
 a.actors[1].p=tank.p+Vector2.RIGHT
 a.actors[1].hp=20
 a.arsenal.damage_tank(a,tank,4)
 assert(!tank.n.visible and a.actors[1].hp==8)
 var projected=a.cam.unproject_position(a.xyz(a.focus+a.to_world(Vector2.RIGHT)))-a.cam.unproject_position(a.xyz(a.focus))
 assert(projected.x>0 and absf(projected.y)<.1)
 a.dungeon.switch(a,-1)
 for zone in 2:
  a.dungeon.switch(a,zone)
  for side in [-1,1]:
   for lane in [-9.7,0.,9.7]:
    a.actors[0].p=Vector2(8*side,lane)
    for step in 60:a.slide(a.actors[0],Vector2(.1*side,0))
    assert(a.actors[0].n.position.y==2.)
   for step in 97:a.slide(a.actors[0],Vector2(0,-.1))
   for step in 70:a.slide(a.actors[0],Vector2(.1*side,0))
   assert(absf(a.actors[0].p.x)>20.9)
  a.dungeon.elapsed=4.3
  a.levels.tick(a,a.levels.SITES[0])
  var hurt=a.hp
  a.levels.tick(a,a.levels.SITES[0])
  assert(hurt<100 and a.hp==hurt)
  a.dungeon.switch(a,-1)
 a.dungeon.switch(a,0)
 a.wave=5
 a.spawn()
 a.actors[0].p=Vector2(14,0)
 a.hp=54
 a.actors[15].hp=17
 a.loot.opened=true
 a.city.stage=[1,2,0]
 var money=g.credits
 a.screen("pause")
 touch.position=a.tile(5).get_center()
 a._input(touch)
 assert(FileAccess.file_exists(a.slot.path(a)))
 touch.position=a.tile(3).get_center()
 a._input(touch)
 a._input(touch)
 assert(a.gear.credits==0 and a.dungeon.index<0)
 a.screen("menu")
 touch.position=a.tile(4).get_center()
 a._input(touch)
 assert(a.state=="play" and a.wave==5 and a.actors[15].hp==17)
 assert(a.gear.credits==money and a.loot.opened and a.hp==54)
 assert(a.actors[0].n.position.y==2. and a.city.stage==[1,2,0])
 assert(a.levels.current==2)
 touch.position=a.map_center
 a._input(touch)
 assert(a.state=="map" and a.map_scale()>15.)
 a._input(touch)
 assert(a.state=="play")
 DirAccess.remove_absolute(ProjectSettings.globalize_path(a.slot.path(a)))
 DirAccess.remove_absolute(ProjectSettings.globalize_path(g.path))
 a.screen("pause")
 a.mixer.music.stop()
 a.mixer.rain.stop()
 await create_timer(.4).timeout
 a.queue_free()
 await create_timer(.2).timeout
 print("OK")
 quit()

func press(a,button):
 var e=InputEventJoypadButton.new()
 e.button_index=button
 e.pressed=true
 a._input(e)
