extends RefCounted
# Export one skin per module. Shared joint indices must survive Godot's glTF import.
static func write(mesh,path,rig=null):
 var scene=Node3D.new()
 scene.name="Rift"
 var node=MeshInstance3D.new()
 node.name=path.get_file()
 if rig:
  scene.add_child(rig)
  rig.owner=scene
  rig.add_child(node)
  rig.attach(node)
 else:scene.add_child(node)
 node.owner=scene
 node.mesh=mesh
 var mat=StandardMaterial3D.new()
 mat.vertex_color_use_as_albedo=true
 mat.roughness=.73
 mat.metallic=.25
 mesh.surface_set_material(0,mat)
 var doc=GLTFDocument.new()
 var state=GLTFState.new()
 assert(doc.append_from_scene(scene,state)==OK)
 assert(doc.write_to_filesystem(state,path+".glb")==OK)
 scene.free()
