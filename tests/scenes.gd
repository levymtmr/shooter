extends SceneTree
# Exercise standalone F6 views without running the gameplay bootstrap.
func _initialize():run.call_deferred()

func run():
 var count=0
 for folder in ["cidade","interiores","tuneis","dungeons"]:
  var base="res://scenes/"+folder+"/"
  for file in DirAccess.get_files_at(base):
   if !file.ends_with(".tscn"):continue
   var scene=load(base+file).instantiate()
   root.add_child(scene)
   var camera=scene.get_node("Referencia/Camera")
   assert(camera.current)
   var meshes=scene.find_children("*","MeshInstance3D",true,false)
   assert(meshes.size()>=6)
   for mesh in meshes:assert(mesh.mesh!=null)
   if folder=="cidade":
    assert(scene.get_node("Quadras").get_child_count()>=32)
    assert(scene.get_node("Avenida").get_child_count()>70)
   if folder=="dungeons" and file!="Colonia09.tscn":assert(scene.get_node("Sala").get_child_count()>0)
   if DisplayServer.get_name()!="headless":
    for frame in 5:await process_frame
    var img=root.get_texture().get_image()
    assert(img.save_png("res://../.local/"+file.get_basename()+".png")==OK)
   print(file,"   ",meshes.size())
   scene.free()
   count+=1
 assert(count>=15)
 print("SCENES OK")
 quit()
