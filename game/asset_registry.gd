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

# Explicit manifest works with remapped Android resources too.
const BUILT={
 "district":["air0","air1","biome0","biome1","car0","car0_near","car1","car1_near","car2","car2_near","descent0","descent1","grate","holo0","holo1","holo2","lane_marks","salvage","shutter0_-1","shutter0_1","shutter1_-1","shutter1_1","skywalk","spire0","spire1","spire2","store0","store1","store2","terminal","tower0","tower0_near","tower1","tower1_near","tower2","tower2_near","trail0","trail1","trail2","trail3","world"],
 "dungeon":["bulkhead0","bulkhead1","bulkhead2","cache","cache_lid","cargo0","cargo1","cargo2","cell","courier","pulse","pulse_sector0","pulse_sector1","pulse_sector2","room0","room1","room2","room3","room4","service_deck","vault_panel","warning0","warning1","warning2","wing_14","wing_5","wing_bridge","wing_case","wing_deck","wing_rim","wing_slab","wing_tower","works","works0","works1","works2","works_near"],
}
var loaded_count=0
func assemblies(models,material):
 for folder in BUILT:
  for key in BUILT[folder]:
   var path="res://art/"+folder+"/"+key+".glb"
   var imported=scene_mesh(path)
   if !imported:
    push_warning("Missing assembly "+path)
    continue
   # Keep the imported asset independent of per-world uniforms.
   var mesh=imported.duplicate()
   mesh.surface_set_material(0,material)
   models[key]=mesh
   loaded_count+=1

# One full-body skinned GLB per source. Godot imports index LODs on each mesh.
const CAST={
 "sci-fi-soldier-character":["body0"],
 "special-forces-soldier":["body1","body3"],
 "military-paratrooper":["body2"],
 "soldier-in-snow-camouflage":["body4"],
 "robot-soldier":["body5"],
 "man-in-denim-jacket":["walker0"],
 "realistic-female-character":["walker1"],
 "man-in-trench-coat":["walker2"]
}
func cast_meshes(models):
 var meshes={}
 for source in CAST:
  var body=scene_mesh("res://art/cast/"+source+".glb")
  if !body or !(body.surface_get_format(0)&Mesh.ARRAY_FORMAT_WEIGHTS):return
  # The mobile environment has no full-resolution sky reflection.
  # Preserve the painted PBR maps while restoring indirect light on dark suits.
  var mat=body.surface_get_material(0)
  mat.metallic=.42
  mat.roughness_texture_channel=BaseMaterial3D.TEXTURE_CHANNEL_GREEN
  mat.emission_enabled=true
  mat.emission_operator=BaseMaterial3D.EMISSION_OP_MULTIPLY
  mat.emission_texture=mat.albedo_texture
  mat.emission=Color("d0e3ff")
  mat.emission_energy_multiplier=.23 if source=="sci-fi-soldier-character" else .085
  for key in CAST[source]:meshes[key]=body
 for key in [
  "link0_-1",
  "link0_1",
  "link1_-1",
  "link1_1",
  "link2_-1",
  "link2_0",
  "link2_1",
  "regalia0",
  "regalia1",
  "regalia2",
  "troop0false",
  "troop0true",
  "troop1false",
  "troop1true",
  "troop2false",
  "troop2true",
 ]:
  var path="res://art/actors/"+key+".glb"
  if !ResourceLoader.exists(path):return
  var mesh=scene_mesh(path)
  if !mesh or !(mesh.surface_get_format(0)&Mesh.ARRAY_FORMAT_WEIGHTS):return
  meshes[key]=mesh
 models.merge(meshes)
 models.full_body=true
