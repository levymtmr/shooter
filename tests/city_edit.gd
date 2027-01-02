extends SceneTree

func _initialize():run.call_deferred()

func run():
 var w=load("res://main.tscn").instantiate()
 var city=w.get_node("Distrito07")
 var home=city.get_node("RuaNorte/HAB412")
 var office=city.get_node("RuaNorte/Vektor")
 var shop=city.get_node("Quadras/RiftMed7")
 var tower=city.get_node("Horizonte/Torre01")
 assert(city._get_configuration_warnings().is_empty())
 home.position=office.position
 assert(!city._get_configuration_warnings().is_empty())
 home.position=Vector3(-24,0,-34)
 office.position=Vector3(25,0,-34)
 shop.position=Vector3(12,0,-12)
 tower.position.x=-101
 assert(city._get_configuration_warnings().is_empty())
 w.gear.path="user://edit-test%d.cfg"%Time.get_ticks_usec()
 root.add_child(w)
 w.set_physics_process(false)
 assert(w.find_child("Torre01",true,false).position.x==-101)
 var old=[w.net.Addr.FLAT,w.net.Addr.VEKTOR]
 for i in 2:
  var door=Vector2([-24,25][i],-33.05)
  assert(w.net.address.landings[i].is_equal_approx(door))
  assert(w.slot.city_spawn(w,old[i],old).is_equal_approx(door))
  assert(w.streets.is_point_solid(Vector2i(door)+Vector2i.UP*3))
  w.net.address.update(door,.05)
  assert(w.net.address.outside[i]>0.)
  assert(w.shift.destinations[[w.shift.Case.RETURN_HOME,w.shift.STREET][i]].is_equal_approx(door))
 var moved=Vector2(12,-12)
 var index=w.blocks.map(func(b):return b[1]).find(moved)
 assert(index>=0)
 assert(w.blocks[index][4].position==w.xyz(moved))
 assert(w.get_node("BasesLojas").multimesh.get_instance_transform(index).origin==w.xyz(moved) or DisplayServer.get_name()=="headless")
 w.actors[0].p=moved+Vector2(0,5.75)
 w.gear.tick(w,0.)
 assert(w.gear.nearby==w.gear.HEALTH)
 var wall=moved+Vector2(0,-3)
 assert(w.slot.city_spawn(w,wall,old)!=wall)
 print("CITY EDIT OK")
 w.queue_free()
 await process_frame
 quit()
