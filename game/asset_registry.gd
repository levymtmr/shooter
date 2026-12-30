extends RefCounted
# Only imported resources are used. No runtime filesystem scan or scene scripts.
const SLOTS=["wall","duct","brace","cable","lamp"]
var module_root=ProjectSettings.get_setting("visual/modules","res://art/modules")
var texture_root=ProjectSettings.get_setting("visual/textures","res://art/pbr")
var cache={}
var bundled={}

func scene_mesh(path):
 if !ResourceLoader.exists(path,"PackedScene"):return null
 var scene=load(path) as PackedScene
 if !scene:return null
 var state=scene.get_state()
 var mesh=null
 for i in state.get_node_count():
  for j in state.get_node_property_count(i):
   var key=state.get_node_property_name(i,j)
   if key=="transform" and !state.get_node_property_value(i,j).is_equal_approx(Transform3D.IDENTITY):return null
   if key=="mesh" and state.get_node_type(i)==&"MeshInstance3D":
    if mesh!=null:return null
    mesh=state.get_node_property_value(i,j)
 if mesh is ArrayMesh and mesh.get_surface_count()>0 and mesh.get_aabb().size.length()>0.:return mesh
 return null

func module(slot):
 if !slot in SLOTS:return null
 if cache.has(slot):return cache[slot]
 for ext in [".glb",".gltf"]:
  var mesh=scene_mesh(module_root.path_join(slot+ext))
  if mesh:
   cache[slot]=mesh.duplicate()
   return cache[slot]
 bundled[slot]=true
 cache[slot]=scene_mesh("res://art/base/"+slot+".glb")
 return cache[slot]

func texture(slot,key):
 var path=texture_root.path_join(slot).path_join(key+".png")
 if !cache.has(path):
  cache[path]=load(path) as Texture2D if ResourceLoader.exists(path,"Texture2D") else null
 return cache[path]
