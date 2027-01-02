extends SceneTree
func _initialize():
 run.call_deferred()
func run():
 seed(1616)
 var a=load("res://main.tscn").instantiate()
 a.gear.path="user://test-gear-%d.cfg"%Time.get_ticks_usec()
 root.add_child(a)
 await process_frame
 var lib=a.lighting.library
 assert(lib.assets.loaded_count==67)
 var modules39=a.sector.metropolis.meshes
 assert(modules39.size()==31)
 for model39 in modules39.values():
  for channel39 in ["paint","grain","finish_map"]:
   assert(model39.surface_get_material(0).get_shader_parameter(channel39)!=null)
 assert(a.city.avenue.cars[1].mesh==modules39.car1)
 for surface34 in ["district","floor","factory","lab","sewer"]:
  for channel34 in ["albedo","normal","orm"]:
   assert(lib.assets.texture(surface34,channel34)!=null)
 assert(lib.cache.alloy.get_shader_parameter("has_skin"))
 assert(a.layout.batches.size()==5 and !a.layout.perimeter.visible)
 for slot in lib.assets.SLOTS:
  assert(a.layout.anchors[slot][0] is Marker3D)
  assert(lib.assets.module(slot)==a.layout.batches[slot].multimesh.mesh)
  assert(lib.module(slot)==lib.module(slot))
 var other=load("res://asset_registry.gd").new()
 other.module_root="res://art/base"
 assert(other.module("wall")!=null and !other.bundled.has("wall"))
 assert(other.module("missing")==null)
 var custom=load("res://material_library.gd").new()
 custom.assets=other
 for name in ["orm","albedo","normal","roughness","emission"]:
  other.cache[other.texture_root.path_join("lamp/"+name+".png")]=a.lighting.plates
 var lamp33=custom.module("lamp")
 assert(lamp33 is StandardMaterial3D and lamp33.normal_enabled and lamp33.ao_enabled)
 assert(lamp33.roughness_texture_channel==BaseMaterial3D.TEXTURE_CHANNEL_RED)
 assert(lamp33.metallic_texture_channel==BaseMaterial3D.TEXTURE_CHANNEL_BLUE)
 assert(lamp33.emission_energy_multiplier<=1.05)
 assert(a.lighting.zone==0)
 for unit35 in a.actors:
  assert(unit35.bones.get_bone_count()==15)
  for j35 in [0]:
   var part35=unit35.parts[j35]
   assert(part35.skin==unit35.bones.binding and part35.get_node(part35.skeleton)==unit35.bones)
   assert(part35.mesh.surface_get_format(0)&Mesh.ARRAY_FORMAT_WEIGHTS)
   assert(part35.mesh.surface_get_material(0).albedo_texture!=null)
   assert(part35.material_override==null)
  for j38 in [1,2]:assert(unit35.parts[j38].mesh==null)
 for npc35 in a.city.people+a.city.vendors:
  assert(npc35.get_node(npc35.skeleton) is Skeleton3D)
  assert(npc35.skin.get_bind_count()==15)
 for armor35 in a.encounter.armor:assert(armor35.skin==a.actors[15].bones.binding)
 var lod=a.detail
 assert(lod.pairs.size()==4 and lod.units.size()==15 and lod.works.size()==5)
 for base in lod.pairs:
  var detailed=lod.pairs[base]
  assert(detailed.get_surface_count()==1)
  assert(detailed.surface_get_array_index_len(0)>base.surface_get_array_index_len(0))
 var citizen=lod.streets[0]
 var pos_lod=Vector2(citizen[0].position.x,citizen[0].position.z)
 lod.update(a,pos_lod,1.)
 assert(citizen[0].mesh==citizen[1] and citizen[0].lod_bias>=.55)
 lod.update(a,pos_lod+Vector2(9.5,0),1.)
 assert(citizen[0].mesh==citizen[1] and citizen[0].lod_bias>=.55)
 lod.update(a,pos_lod+Vector2(12,0),1.)
 assert(citizen[0].mesh==citizen[1] and citizen[0].lod_bias<.6)
 a.eco=true
 lod.update(a,pos_lod,1.)
 assert(citizen[0].mesh==citizen[1] and citizen[0].lod_bias<.6)
 a.eco=false
 var road=a.city.avenue
 var player_car_test=a.actors[0]
 var parked=road.distances[0]
 road.distances[0]=road.HALF_LENGTH
 road.drive(0.,Vector2.ZERO,false)
 player_car_test.p=Vector2.ZERO
 a.slide(player_car_test,Vector2(0.,3.4))
 assert(player_car_test.p==Vector2.ZERO)
 road.distances[0]=parked
 road.drive(0.,Vector2.ZERO,false)
 var lang=preload("res://language.gd").new()
 assert(lang.localize("ATUALIZAR")=="ATUALIZAR")
 lang.english=true
 assert(lang.localize("ATUALIZAR")=="UPDATE")
 assert(lang.localize("ONDA  03  /  17 ABATES")=="WAVE  03  /  17 KILLS")
 assert(lang.localize("LENDÁRIO  •  Luvas")== "LEGENDARY  •  Gloves")
 assert(road.cars.size()==7)
 for car in road.cars:
  var center=Vector2(car.position.x,car.position.z)
  var lateral=Vector2.DOWN.rotated(-car.rotation.y)*2.
  assert(road.blocks(center-lateral,center+lateral))
  assert(road.blocks(center+lateral,center))
 for i in a.skyline.SPANS.size():
  a.skyline.update(a,a.skyline.SPANS[i],.25)
  var deck=a.skyline.decks[i]
  assert(deck.visible and deck.get_meta("fade")>.9)
 a.skyline.update(a,Vector2.ZERO,.25)
 for j in ceili(road.LENGTH*4):
  var d=j*.25
  var pos=road.point(d)
  var forward=pos.direction_to(road.point(d+.15))
  assert(pos.distance_to(road.point(d+.25))<.27)
  var ext=forward.abs()*1.91+forward.orthogonal().abs()*.94
  var box=Rect2(pos-ext,ext*2.)
  for wall in a.walls:
   assert(!box.intersects(wall[0]),str(pos," hits ",wall[0]))
 for route in a.frontier.routes:assert(route.size()>20)
 for signum in [-1,1]:
  var runner=a.actors[0]
  runner.p=Vector2.ZERO
  for step in 665:a.slide(runner,Vector2(.1*signum,0))
  assert(a.dungeon.gate(runner.p)>=0 and runner.n.position.y< -1.)
 a.spawn()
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
 assert(a.lighting.baked.light_data.get_user_count()==1)
 assert(a.lighting.city_floor.visible and !a.lighting.room_floor.visible)
 assert(a.pools.mark[0].n is Decal)
 assert(a.lighting.sun.directional_shadow_mode==DirectionalLight3D.SHADOW_PARALLEL_2_SPLITS)
 a.lighting.quality(true)
 assert(!a.lighting.sun.shadow_enabled and !a.lighting.env.glow_enabled)
 a.lighting.quality(false)
 var testpack=preload("res://pack.gd").new()
 var trial={}
 for item in [20,21,15,22]:assert(testpack.insert(item,trial))
 assert(!testpack.fits(19,Vector2i(9,5),trial))
 assert(!testpack.fits(1,Vector2i.ZERO,trial))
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
 a.actors[0].p=a.net.PORT
 touch.position=a.gear.shop(a).get_center()
 walk_in(a)
 assert(a.shift.step==a.shift.WORK and a.shift.office.visible)
 a.shift.pos=Vector2(1,0)
 a._input(touch)
 assert(a.state=="services" and a.net.list_ids(a)==[0,1,2])
 a.net.close(a)
 a.net.exit_room(a)
 a.dungeon.switch(a,0)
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
 assert(a.loot.cleared and a.gear.growth.level>=2)
 touch.position=a.gear.shop(a).get_center()
 a._input(touch)
 if a.state=="play":a._input(touch)
 assert(a.state=="upgrade")
 assert(a.gear.credits==80)
 touch.position=a.tile(0).get_center()
 a._input(touch)
 assert(a.wave==2)
 a.screen("pause")
 touch.position=a.city_exit().get_center()
 a._input(touch)
 assert(a.dungeon.index==-1 and a.actors[0].p==a.net.PORT)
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
 a.fitting.refresh(a)
 assert(a.fitting.last[0]==1 and g.equipped[0]==0)
 assert(a.fitting.copies[a.actors[0].parts[3]].mesh==a.forge.guns[1])
 touch.position=g.compare_rect(mid).get_center()
 a._input(touch)
 a.fitting.refresh(a)
 assert(a.fitting.last[0]==0 and g.credits==0)
 a._input(touch)
 a.fitting.refresh(a)
 assert(a.fitting.last[0]==1 and g.credits==0)
 var shapes={}
 for id in range(23):
  var mesh
  if id>=19:mesh=a.arsenal.weapons[id-19].mesh
  elif id in [6,7,8]:mesh=a.forge.modules[id].mesh
  elif g.slot_of(id)==1:mesh=a.forge.armor[id].mesh
  else:mesh=a.forge.guns[id]
  assert(mesh!=null and mesh.get_surface_count()==1 and !shapes.has(mesh))
  shapes[mesh]=true
 for variants in a.outfit.pieces:
  var sizes=[]
  for variant in variants:
   var amount=variant[0].mesh.surface_get_array_index_len(0)
   assert(amount>0 and amount not in sizes)
   sizes.append(amount)
 touch.position=g.buy_rect(mid).get_center()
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
  assert(g.item_at(a.pad.cursor) not in g.owned)
  touch.position=g.buy_rect(mid).get_center()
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
 var source=g.pack.item_rect(mid,0).get_center()
 touch.position=source
 a._input(touch)
 var drag=InputEventScreenDrag.new()
 drag.position=g.pack.origin(mid)+Vector2(8.5,5.5)*55.
 a._input(drag)
 touch.position=drag.position
 touch.pressed=false
 a._input(touch)
 assert(g.pack.layout[0]==Vector2i(7,5))
 touch.pressed=true
 touch.position=g.pack.slot_rect(mid,0).get_center()
 a._input(touch)
 touch.position=g.pack.button(mid,2).get_center()
 a._input(touch)
 assert(g.equipped[0]==0 and 1 in g.pack.layout)
 var old_grid=g.pack.layout.duplicate()
 var old_slots=g.slots()
 var old_pose=a.actors[0].n.transform
 g.pack.selected=1
 g.pack.try_item(a)
 a.fitting.refresh(a)
 assert(a.fitting.copies[a.attachments[0]].visible and !a.attachments[0].visible)
 assert(g.pack.layout==old_grid and old_slots==g.slots())
 g.pack.try_item(a)
 a.fitting.refresh(a)
 assert(!a.fitting.copies[a.attachments[0]].visible)
 touch.position=g.pack.stage(mid).get_center()
 a._input(touch)
 drag.relative=Vector2(100,0)
 drag.position=touch.position+drag.relative
 a._input(drag)
 touch.pressed=false
 a._input(touch)
 a.fitting.refresh(a)
 assert(absf(a.fitting.angle+1.03)>.5 and a.actors[0].n.transform==old_pose)
 for equip in [true,false]:
  touch.pressed=true
  touch.position=g.pack.item_rect(mid,1).get_center() if equip else g.pack.slot_rect(mid,0).get_center()
  a._input(touch)
  drag.position=g.pack.stage(mid).get_center() if equip else g.pack.origin(mid)+Vector2(1.5,.5)*55.
  a._input(drag)
  touch.pressed=false
  touch.position=drag.position
  a._input(touch)
  a.fitting.refresh(a)
  assert(g.wearing(1)==equip and a.fitting.copies[a.attachments[0]].visible==equip)
 assert(old_slots==g.slots())
 touch.pressed=true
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
 var ammo_fx=a.impacts.ammo_fx
 assert(ammo_fx.brass.visible_instance_count>0 and a.impacts.lamp.visible)
 assert(a.impacts.jet.visible and a.impacts.sparks.amount==64)
 for i in 10:a.ordnance.scar(a,Vector2(i,0))
 assert(a.pools.mark.filter(func(m):return m.n.visible).size()==a.impacts.MAX_MARKS)
 assert(a.pools.mark.size()+a.impacts.damp.size()+1==a.impacts.MAX_DECALS)
 a.impacts.tick(.09)
 assert(!a.impacts.jet.visible)
 for i in 28:ammo_fx.fire(Vector3.UP,Vector3.RIGHT,true)
 ammo_fx.tick(.01)
 assert(ammo_fx.brass.visible_instance_count==18 and ammo_fx.clouds.size()==5)
 for i in 95:ammo_fx.tick(1./60.)
 assert(ammo_fx.brass.visible_instance_count==0)
 for puff in ammo_fx.clouds:assert(!puff.node.visible)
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
  assert(a.layout.perimeter.visible and a.lighting.zone==a.sector.kind+1)
  assert(a.lighting.room_floor.visible and !a.lighting.city_floor.visible)
  for wave in [4,5,6,10]:
   a.wave=wave
   a.spawn()
   assert((a.actors[15].hp>0)==(wave%5==0))
   if wave%5==0:
    assert(a.encounter.kind==a.levels.current-2)
    for variant in 3:assert(a.encounter.armor[variant].visible==(a.encounter.kind==variant))
   else:
    assert(a.wings.centers.size() in range(12,19))
    for center25 in a.wings.centers:
     assert(!a.streets.get_id_path(Vector2i.ZERO,Vector2i(center25)).is_empty())
   assert(lod.works[a.levels.current].mesh==lod.pairs[lod.works_base])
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
 g.pack.organize(g)
 # Exercise the real wave transition and both exits, not just direct spawns.
 for room in 2:
  a.actors[0].p=a.net.PORT
  touch.position=g.shop(a).get_center()
  walk_in(a)
  assert(a.shift.office.visible)
  a.net.exit_room(a)
  a.dungeon.switch(a,room)
  assert(a.dungeon.index==room)
  for level in range(1,11):
   # Free space for independent randomized drops before the next arena.
   for owned_id in g.owned.duplicate():
    if owned_id in [0,3,6,7,8] or g.wearing(owned_id):continue
    while owned_id in g.owned:g.remove_one(owned_id)
   g.pack.organize(g)
   assert(a.wave==level)
   assert((a.actors[15].hp>0)==(level%5==0))
   for j in range(1,16):
    if a.actors[j].hp>0:a.hit(a.actors[j],1000)
   for frame in 42:a._physics_process(1./60)
   assert(a.loot.cleared)
   a.loot.tick(a,a.loot.pos,.8)
   for drop in a.loot.drops:
    if drop.id>=0:a.loot.tick(a,drop.p,.8)
   for d in a.loot.drops:
    if d.id>=0:
     g.pack.organize(g)
     a.loot.tick(a,d.p,.8)
   for remaining25 in a.loot.drops:
    if remaining25.id>=0:print("Unexpected drop ",remaining25.id," at ",remaining25.p," ",a.loot.notice)
   a.loot.advance(a)
   assert(a.state=="upgrade")
   assert(a.loot.opened and a.loot.total>=1)
   if level%5==0:assert(a.loot.last.begins_with("LENDÁRIO"))
   touch.position=a.tile(0).get_center() if level<10 else a.dungeon.back(mid).get_center()
   a._input(touch)
  assert(a.dungeon.index==-1 and a.state=="play")
  assert(a.power==1 and a.actors[0].p==a.net.PORT)
  for j in range(1,16):assert(!a.actors[j].n.visible)
 # Physical controller input, chest, exclusive drops, trade and reload.
 var fresh=load("res://gear.gd").new()
 fresh.path=g.path
 fresh.world_seed=g.world_seed
 a.gear=fresh
 g=fresh
 g.apply(a)
 a.actors[0].p=a.net.PORT
 walk_in(a)
 assert(a.shift.office.visible)
 a.shift.pos=Vector2(-1.7,0)
 press(a,JOY_BUTTON_A)
 assert(a.state=="services" and a.net.seat==1)
 press(a,JOY_BUTTON_B)
 a.net.exit_room(a)
 a.dungeon.switch(a,0)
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
 var regular={elite=false,role="sniper",p=Vector2.ZERO}
 var elite={elite=true,role="smelter",p=Vector2.ZERO}
 loot.enemy_drop(a,regular,.04)
 loot.enemy_drop(a,elite,.18)
 assert(loot.drop_mask==0)
 for roll47 in 15:
  loot.enemy_drop(a,regular,.01)
  loot.enemy_drop(a,elite,.1)
 assert(loot.drop_mask==3 and loot.drops[0].id==9 and loot.drops[1].id==12 and loot.drops[2].id==-1)
 loot.reset(a)
 loot.tick(a,loot.pos,.1)
 assert(!loot.opened)
 for i in range(1,4):a.hit(a.actors[i],1000)
 loot.tick(a,loot.pos,.1)
 assert(loot.opened and loot.total==0)
 loot.tick(a,loot.pos,.8)
 assert(loot.total>=1)
 var count=loot.total
 loot.tick(a,loot.pos,.1)
 assert(loot.total==count)
 for n in 100:
  for cache in [true,false]:
   var rolled=loot.roll(a,cache)
   assert(rolled in range(9,15) or (g.Relic.valid(rolled) and g.Relic.tier(rolled)<3))
 for wave in [5,10]:
  a.wave=wave
  a.spawn()
  a.hit(a.actors[15],1000)
  assert(loot.total==0 and loot.drops[0].id>=15)
  loot.tick(a,a.actors[15].p,.8)
  assert(loot.total==2 and loot.last.begins_with("LENDÁRIO"))
  assert(g.owned.has(15) or g.owned.has(16))
 assert(g.owned.has(17) or g.owned.has(18))
 press(a,JOY_BUTTON_START)
 press(a,JOY_BUTTON_X)
 assert(a.dungeon.index==-1 and !loot.chest.visible)
 if !g.owned.has(15):g.collect(15)
 if !g.owned.has(16):g.collect(16)
 g.collect(15)
 press(a,JOY_BUTTON_DPAD_UP)
 assert(a.state=="bag")
 for id in [15,16]:
  var target=g.pack.layout[id]
  while g.pack.cursor.x<target.x:press(a,JOY_BUTTON_DPAD_RIGHT)
  while g.pack.cursor.x>target.x:press(a,JOY_BUTTON_DPAD_LEFT)
  while g.pack.cursor.y<target.y:press(a,JOY_BUTTON_DPAD_DOWN)
  while g.pack.cursor.y>target.y:press(a,JOY_BUTTON_DPAD_UP)
  if g.pack.selected!=id:
   press(a,JOY_BUTTON_DPAD_LEFT)
   press(a,JOY_BUTTON_DPAD_RIGHT)
  press(a,JOY_BUTTON_A)
 assert(g.equipped[0]==15 and g.damage==8)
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
  assert(g.equipped[0]==id)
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
 # Free some space from the weapon purchase fixture before testing pickups.
 for item in g.owned.duplicate():
  if item not in [0,3] and !g.wearing(item):g.remove_one(item)
 g.pack.organize(g)
 var backup_grid=g.pack.layout
 var full={}
 for id in [15,20,21,22,19,0,1,2,9,11,13,17,4,5,6,7,8]:g.pack.insert(id,full)
 g.pack.layout=full
 var before=g.counts.get(16,0)
 a.loot.drop(a,16,Vector2.ZERO)
 a.loot.tick(a,Vector2.ZERO,.75)
 assert(a.loot.drops[0].id==16 and g.counts.get(16,0)==before)
 g.pack.layout=backup_grid
 a.loot.tick(a,Vector2.ZERO,.4)
 assert(a.loot.drops[0].id==-1 and g.counts.get(16,0)==before+1)
 # Equipment rolls, two rings, visuals, removal and persistence.
 for id in g.owned.duplicate():
  if g.Relic.valid(id):g.remove_one(id)
 g.pack.organize(g)
 for kind in 6:
  for tier in 4:
   var roll_id=g.Relic.roll(kind,tier)
   assert(g.Relic.kind(roll_id)==kind and g.Relic.tier(roll_id)==tier)
   assert(g.Relic.lines(roll_id).size()==tier+1)
   for value in g.Relic.bonuses(roll_id):
    assert(value==0 or value>=tier*2+1)
 var old_life=g.growth.life()
 var old_interval=g.interval
 var previous_dash=a.times[1]
 var old_hp=a.hp
 for kind in [0,1,2,3,4,5,4]:
  var gear_id=g.Relic.roll(kind,3)
  assert(g.collect(gear_id))
  g.select(a,gear_id)
  assert(g.wearing(gear_id) and gear_id not in g.pack.layout)
 assert(g.worn[4]!=g.worn[6] and g.worn[6]>0)
 assert(g.growth.life()>old_life and g.interval<old_interval and a.times[1]<previous_dash)
 for variants in a.outfit.pieces:assert(variants[3][0].visible and !variants[0][0].visible)
 a.fitting.refresh(a)
 for variants in a.outfit.pieces:
  assert(a.fitting.copies[variants[3][0]].visible)
 var kit=g.worn.duplicate()
 var effects=g.bonus.duplicate()
 for gear_id in kit:
  g.select(a,gear_id)
  assert(!g.wearing(gear_id) and gear_id in g.pack.layout)
 assert(g.growth.life()==old_life and a.hp==old_hp and g.interval==old_interval)
 for gear_id in kit:g.select(a,gear_id)
 assert(g.worn==kit and effects==g.bonus)
 var saved_hp=a.hp
 var ground_id=g.Relic.roll(5,2)
 a.loot.drop(a,ground_id,Vector2(2,0))
 var money=g.credits
 g.growth.gain(a,600)
 var tokens=g.growth.tokens
 g.growth.spend(a,9)
 assert(g.growth.tokens==tokens)
 g.growth.spend(a,3)
 g.growth.spend(a,6)
 g.growth.spend(a,1)
 assert(g.growth.stats[1]==1 and g.growth.tokens==tokens-2)
 var profile=g.growth.snapshot().duplicate(true)
 var grid=g.pack.layout.duplicate()
 var terrain=a.frontier.clusters[0][0].position
 var check=load("res://gear.gd").new()
 check.path=g.path
 check.restore()
 assert(check.worn==kit)
 assert(check.growth.snapshot()==profile and check.pack.layout==grid)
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
 assert(a.gear.credits==money and a.loot.opened and a.hp==saved_hp)
 assert(a.actors[0].n.position.y==2. and a.city.stage==[1,2,0])
 assert(a.gear.worn==kit and a.gear.bonus==effects)
 assert(a.loot.drops[0].id==ground_id and a.loot.drops[0].n.visible)
 assert(a.levels.current==2)
 assert(a.gear.growth.snapshot()==profile and a.gear.pack.layout==grid)
 assert(a.frontier.clusters[0][0].position.is_equal_approx(terrain))
 touch.position=a.map_center
 a._input(touch)
 assert(a.state=="map" and a.map_scale()>15.)
 a._input(touch)
 assert(a.state=="play")
 # Exercise full reload windows in the virtual world.
 a.dungeon.switch(a,0)
 for foe in a.actors.slice(1):foe.stun=999.
 a.hp=9999
 a.axis.fill(Vector2.ZERO)
 a.high=false
 var player24=a.actors[0]
 var poses=[]
 for gun_id in [0,1,2,19,20,21,22]:
  a.gear.equipped[0]=gun_id
  a.gear.apply(a)
  a.spawn()
  a.ammo=1
  a.action(4)
  var reload_time=a.times[4]
  for frame24 in ceili(reload_time*60.)+2:
   a._physics_process(1./60.)
   assert(player24.parts[3].transform.is_finite())
   if frame24==int(reload_time*30.):
    assert(a.ammo==1 and player24.motion.reload_progress>.45)
    var palm35=player24.bones.get_bone_global_pose(5)
    assert(palm35.is_finite() and palm35.origin.distance_to(player24.bones.rest[5])>.015)
    if gun_id==20:assert(a.arsenal.drum.position.length()>.2)
    else:assert(a.arsenal.loads[a.gear.model].visible)
    var cant=player24.parts[3].rotation.x
    for angle in poses:assert(absf(cant-angle)>.01)
    poses.append(cant)
  assert(a.ammo==a.gear.capacity() and player24.motion.reload_progress==0.)
  for piece in a.arsenal.loads:
   if piece:assert(!piece.visible)
  assert(a.arsenal.drum.position==Vector3.ZERO)
 a.high=true
 for tick24 in 20:a._physics_process(1./60.)
 assert(player24.n.scale==Vector3.ONE and player24.motion.raised>.9)
 assert(player24.motion.layers[0].size()==3)
 # The fitting view and in-world rig must keep the same proportions on respawn.
 for part36 in player24.parts.slice(0,3):
  assert(part36.scale.is_equal_approx(a.fitting.copies[part36].scale))
 for npc36 in a.city.people:
  assert(npc36.mesh.surface_get_material(0).albedo_texture!=null)
  assert(npc36.get_node(npc36.skeleton).get_bone_rest(9).origin.y>.7)
  assert(npc36.scale.z<.8)
 a.dungeon.switch(a,0)
 g=a.gear
 for theme28 in 3:
  a.wave=5*(theme28+1)
  a.spawn()
  var duel=a.encounter
  var chief=a.actors[15]
  assert(duel.kind==theme28 and a.levels.current==theme28+2)
  for phase28 in [1,2,3]:
   chief.hp=[a.dungeon.boss_hp,int(a.dungeon.boss_hp/2),1][phase28-1]
   assert(duel.phase(a)==phase28)
   duel.cast(a,Vector2.ZERO)
   var rig29=duel.rig
   for frame29 in 30:
    rig29.prepare(a,chief,1./60.)
    a.move(chief,Vector2.ZERO,1./60.)
    rig29.animate(a,chief)
   assert(rig29.stage==phase28 and is_equal_approx(rig29.progress,float(phase28)))
   for layer29 in 2:assert(rig29.stages[theme28][layer29].visible==(phase28>layer29+1))
   assert(duel.power==phase28 and duel.inside(a,Vector2.ZERO) and !duel.inside(a,Vector2(14,0)))
   a.hp=100
   duel.tick(a,Vector2.ZERO,.3)
   assert(a.hp==100 and duel.warning>0.)
   if phase28==3:
    var timer28=duel.warning
    a.slot.save_run(a)
    a.slot.load_run(a)
    assert(is_equal_approx(duel.warning,timer28) and duel.marks[0].visible)
   duel.tick(a,Vector2.ZERO,duel.warning-.24)
   rig29.prepare(a,chief,1./60.)
   a.move(chief,Vector2.ZERO,1./60.)
   rig29.animate(a,chief)
   assert(rig29.bolts[theme28].visible and rig29.bolts[theme28].transform.is_finite())
   if theme28!=1:
    for side29 in 2:assert(rig29.auxiliary[theme28][side29].visible==(phase28>side29+1))
   duel.tick(a,Vector2.ZERO,1.6)
   assert(a.hp<100 and duel.active>0.)
   duel.tick(a,Vector2(14,0),3.)
   assert(!duel.marks[0].visible)
  a.hit(chief,1000)
  for frame29 in 96:
   duel.rig.death(a,chief,1./60.)
   assert(chief.parts[0].transform.is_finite())
   if frame29==55:assert(duel.rig.rims[theme28].visible)
  assert(!chief.n.visible and !duel.rig.rims[theme28].visible)
  var prize28=a.loot.drops[1].id
  assert(prize28&g.Relic.SIGNATURE and g.Relic.tier(prize28)==3)
  assert(g.title(prize28)==g.Relic.TROPHIES[[1,5,2][theme28]])
  assert(g.Relic.bonuses(prize28)[[4,3,2][theme28]]==13)
  a.slot.save_run(a)
  a.slot.load_run(a)
  assert(a.loot.drops[1].id==prize28 and !duel.marks[0].visible)
 for theme in 3:
  a.wave=theme+1
  a.spawn()
  assert(a.sector.kind==theme and a.sector.active>=6)
  assert(a.actors[5].role==a.sector.ROLES[theme])
  assert(a.wings.batches.rim.mesh==a.sector.walls[theme])
  var site=a.levels.SITES[0]
  a.dungeon.elapsed=3.05
  a.levels.tick(a,site)
  assert(a.levels.hazards[0].visible and !a.sector.extra[0].visible)
  var prior27=a.hp
  a.dungeon.elapsed=4.4
  a.levels.tick(a,site+Vector2(0,2.1))
  assert(a.hp==prior27 and a.sector.extra[0].visible)
  a.levels.tick(a,site+Vector2([1.,2.2,1.6][theme],0))
  var after=a.hp
  a.levels.tick(a,site)
  assert(after<prior27 and a.hp==after)
 a.wave=5
 a.spawn()
 assert(a.sector.kind==0 and a.sector.props[0].visible and !a.sector.extra[0].visible)
 a.wave=1
 a.spawn()
 var rooms25=a.wings.centers.duplicate()
 var walls25=a.walls.duplicate(true)
 assert(a.wings.seen.is_empty() and !a.wings.known(a.loot.pos))
 var vault26=a.wings.vaults[1]
 var before26=g.credits
 assert(!a.streets.get_id_path(Vector2i.ZERO,Vector2i(vault26.target)).is_empty())
 a.wings.explore(a,vault26.panel)
 assert(vault26.open and !vault26.taken)
 a.wings.explore(a,vault26.target)
 assert(vault26.taken and g.credits==before26+100)
 var seen26=a.wings.seen.duplicate()
 a.wings.explore(a,Vector2.ZERO)
 var money25=g.credits
 var item25=g.Relic.roll(0,2)
 g.pack.organize(g)
 assert(g.collect(item25))
 a.screen("bag")
 g.pack.selected=item25
 touch.position=g.pack.button(mid,4).get_center()
 touch.pressed=true
 a._input(touch)
 assert(g.owned.has(item25))
 a._input(touch)
 assert(!g.owned.has(item25) and a.loot.drops[17].id==item25)
 a.screen("play")
 a.slot.save_run(a)
 a.dungeon.switch(a,1)
 assert(rooms25!=a.wings.centers)
 a.slot.load_run(a)
 assert(rooms25==a.wings.centers and walls25==a.walls)
 assert(seen26==a.wings.seen and a.wings.vaults[1].taken and !a.wings.vaults[-1].open)
 a.wings.explore(a,vault26.target)
 assert(g.credits==money25)
 a.loot.tick(a,Vector2.ZERO,1.)
 assert(!g.owned.has(item25))
 a.loot.tick(a,Vector2(3,0),1.)
 a.loot.tick(a,Vector2.ZERO,1.)
 assert(g.owned.has(item25) and g.credits==money25 and a.loot.total==0)
 # Stairwells open physical evidence sites, never combat.
 for entry30 in 2:
  a.dungeon.switch(a,-1)
  var side30=entry30*2-1
  a.actors[0].p=Vector2(side30*60.,.78)
  a.axis[0]=Vector2(side30,0.)
  for frame30 in 160:
   a._physics_process(1./60.)
   if a.net.trail.zone>=0:break
  assert(a.net.trail.zone==entry30 and a.dungeon.index<0)
  a.net.trail.leave(a)
  a.actors[0].p=a.dungeon.GATES[entry30]
  a.axis[0]=Vector2(-side30,0.)
  for frame30 in 85:a._physics_process(1./60.)
  assert(abs(a.actors[0].p.x)<61. and a.dungeon.index<0)
 a.dungeon.switch(a,0)
 for env30 in 3:
  a.wave=env30+1
  a.spawn()
  assert(a.sector.kind==env30)
  for rank30 in [1,5]:
   var unit30=a.actors[rank30]
   assert(unit30.elite==(rank30==5))
   assert(unit30.shell.mesh==a.squad.shells[env30*2+int(rank30==5)])
   unit30.p=Vector2(2.,0.)
   unit30.hp=1
   unit30.wait=0.
   a.squad.prepare(a,unit30,Vector2.ZERO)
   assert(unit30.flare==unit30.elite)
   a.dungeon.decide(a,unit30,rank30,Vector2.ZERO)
   assert(a.pools["shot"].back().n.mesh==a.squad.bolts[env30])
   a.hit(unit30,1000)
   for death30 in 100:a.squad.collapse(a,unit30,1./60.)
   assert(!unit30.n.visible and unit30.parts[0].transform.is_finite())
 a.dungeon.switch(a,-1)
 var gate37=a.hive.GATE
 assert(a.dungeon.gate(gate37)==2)
 assert(a.streets.get_point_path(Vector2i.ZERO,Vector2i(gate37)).size()>1)
 a.actors[0].p=gate37
 assert(a.net.place(a)=="" and a.net.trail.zone<0)
 a.dungeon.switch(a,2)
 assert(a.dungeon.index==2 and a.levels.title(a)=="COLÔNIA 09")
 assert(a.actors[1].role=="stalker" and a.actors[3].role=="warden")
 assert(a.hive.swarm[0].visible and !a.actors[1].parts[0].visible)
 assert(a.hive.swarm[0].mesh==a.hive.meshes.razor)
 assert(a.hive.swarm[2].mesh==a.hive.meshes.spitter)
 assert(a.streets.get_point_path(Vector2i.ZERO,Vector2i(a.wings.cache_point)).size()>0)
 for wave37 in [1,5]:
  a.wave=wave37
  a.spawn()
  for tick37 in 180:
   a.hp=100
   a._physics_process(1./60.)
  a.slot.save_run(a)
  a.slot.load_run(a)
  assert(a.dungeon.index==2 and a.wave==wave37)
 assert(a.dungeon.boss_name=="MATRIARCA" and a.hive.swarm[14].mesh==a.hive.meshes.matriarch)
 a.actors[15].hp=1
 a.encounter.cast(a,Vector2.ZERO)
 assert(a.encounter.count()==3 and a.encounter.center(1)!=a.encounter.center(2))
 a.hit(a.actors[15],99999)
 for death37 in 74:a._physics_process(1./60.)
 assert(!a.actors[15].n.visible)
 a.dungeon.switch(a,-1)
 assert(!a.hive.swarm[0].visible and !a.hive.ramparts[0].visible)
 a.dungeon.switch(a,0)
 assert(a.actors[1].parts[0].visible and !a.hive.swarm[0].visible)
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

func walk_in(a):
 a.axis[0]=Vector2.UP
 for frame in 40:
  a._physics_process(1./60.)
  if a.shift.indoors():break
 a.axis.fill(Vector2.ZERO)

func press(a,button):
 var e=InputEventJoypadButton.new()
 e.button_index=button
 e.pressed=true
 a._input(e)
