extends RefCounted
var assets=preload("res://asset_registry.gd").new()
var cache={}

func shader(key,source,params):
 if !cache.has(key):
  var m=ShaderMaterial.new()
  m.shader=source
  for param in params:m.set_shader_parameter(param,params[param])
  cache[key]=m
 return cache[key]

func floor_surface(grain,plates):
 var params={"grain":grain,"plates":plates,"service":preload("res://service.png")}
 add_floor_maps(params)
 return shader("floor",preload("res://wet.gdshader"),params)

func add_floor_maps(params):
 for key in ["albedo","normal","orm","roughness"]:
  var tex=assets.texture("floor",key)
  if tex:
   params["floor_"+key]=tex
   params["has_"+key]=true

func module(slot):
 if cache.has(slot):return cache[slot]
 var mesh=assets.module(slot)
 if !mesh:return null
 var albedo=assets.texture(slot,"albedo")
 var normal=assets.texture(slot,"normal")
 var orm=assets.texture(slot,"orm")
 var rough=assets.texture(slot,"roughness")
 var emission=assets.texture(slot,"emission")
 if !albedo and !normal and !orm and !rough and !emission:
  if assets.bundled.has(slot):
   cache[slot]=cache.get("alloy")
   return cache[slot]
  # Preserve embedded textures, but limit imported HDR emission.
  for i in mesh.get_surface_count():
   var src=mesh.surface_get_material(i)
   if src is BaseMaterial3D and src.emission_enabled and src.emission_energy_multiplier>1.05:
    var safe=src.duplicate()
    safe.emission_energy_multiplier=minf(1.05,safe.emission_energy_multiplier)
    mesh.surface_set_material(i,safe)
  cache[slot]=null
  return null
 var m=StandardMaterial3D.new()
 m.vertex_color_use_as_albedo=assets.bundled.has(slot) and !albedo
 m.albedo_texture=albedo
 m.metallic=.55
 m.roughness=.56
 if normal:
  m.normal_enabled=true
  m.normal_texture=normal
 if orm:
  m.ao_enabled=true
  m.ao_texture=orm
  m.ao_texture_channel=BaseMaterial3D.TEXTURE_CHANNEL_RED
  m.metallic_texture=orm
  m.metallic_texture_channel=BaseMaterial3D.TEXTURE_CHANNEL_BLUE
  m.metallic=1.
 if rough or orm:
  m.roughness_texture=rough if rough else orm
  m.roughness_texture_channel=BaseMaterial3D.TEXTURE_CHANNEL_RED if rough else BaseMaterial3D.TEXTURE_CHANNEL_GREEN
  m.roughness=1.
 if emission:
  m.emission_enabled=true
  m.emission_texture=emission
  m.emission_energy_multiplier=.88
 elif slot=="lamp":
  m.emission_enabled=true
  m.emission_operator=BaseMaterial3D.EMISSION_OP_MULTIPLY
  m.emission=Color("ffb864")
  m.emission_energy_multiplier=.9
 cache[slot]=m
 return m

# A complete pack replaces three procedural lookups. Partial packs fall back
# together so the tangent relief always matches the painted panel seams.
func finish_maps(params,zone):
 var pack={}
 for key in ["albedo","normal","orm"]:
  var tex=assets.texture(zone,key)
  if !tex:return
  pack["skin_"+key]=tex
 params.merge(pack,true)
 params["has_skin"]=true

func apply_finish(material,zone):
 var params={"has_skin":false}
 finish_maps(params,zone)
 for key in params:material.set_shader_parameter(key,params[key])
