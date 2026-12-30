extends SceneTree
# Offline authoring only. Rebuild the bundled 4 m bays with the editor binary.
func _initialize():
 run.call_deferred()

func run():
 var world=Node3D.new()
 root.add_child(world)
 var env=preload("res://env_controller.gd").new()
 env.setup(world)
 var k=preload("res://kit.gd").new(env)
 var iron=Color("344154")
 var trim=Color("687c89")
 var rubber=Color("121c28")
 k.part(0,.46,0,4,.92,.54,iron,k.BEVEL)
 for j in 4:
  var x=j-1.5
  k.part(x,.48,.286,.92,.66,.12,rubber,k.BEVEL)
  for l in 4:k.part(x,.29+l*.124,.357,.79,.043,.077,trim)
 k.part(0,.95,0,4,.13,.68,trim,k.BEVEL)
 save_module(k,"wall")
 for j in 2:
  k.part(0,.18+j*.32,0,4,.29,.29,iron if j else Color("985738"),1,1)
  for x in [-1.74,0.,1.74]:k.part(x,.18+j*.32,0,.133,.35,.35,trim,1,1)
 save_module(k,"duct")
 k.part(0,.5,0,4,1.,.51,rubber,k.BEVEL)
 for j in 8:k.part(j*.5-1.75,.5,.266,.097,1.,.112,iron,k.BEVEL)
 for s in [-1,1]:k.part(0,.5+s*.44,.286,4,.11,.127,trim)
 save_module(k,"brace")
 for j in 3:
  var p=Vector3(-2.,.7+j*.13,0)
  for i in range(1,13):
   var t=float(i)/12.
   var q=Vector3(-2.+4.*t,.7+j*.13-(.64-j*.077)*sin(t*PI),.11*sin(t*PI))
   k.segment(p,q,.046,rubber if j else iron)
   p=q
 save_module(k,"cable")
 k.part(0,.22,0,.99,.44,.34,rubber,k.BEVEL)
 k.part(0,.22,.161,.86,.21,.077,k.GOLD,k.BEVEL)
 for s in [-1,1]:k.part(.39*s,.22,.198,.063,.32,.075,trim)
 save_module(k,"lamp")
 world.queue_free()
 quit()

func save_module(k,key):
 var scene=Node3D.new()
 scene.name="Bay"
 var node=k.finish(scene,key)
 node.name=key
 node.owner=scene
 var mat=StandardMaterial3D.new()
 mat.vertex_color_use_as_albedo=true
 mat.metallic=.56
 mat.roughness=.51
 node.mesh.surface_set_material(0,mat)
 var doc=GLTFDocument.new()
 var state=GLTFState.new()
 assert(doc.append_from_scene(scene,state)==OK)
 assert(doc.write_to_filesystem(state,"res://art/base/"+key+".glb")==OK)
 scene.free()
