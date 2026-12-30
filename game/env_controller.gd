extends RefCounted
var library=preload("res://material_library.gd").new()
# Ambient, fog, end distance, saturation, glow, warm shoulder of LUT.
const ZONES=[
 ["District 07",Color("8498bf"),Color("26384e"),57.,.83,.76,.054],
 ["Factory",Color("8794b2"),Color("343b48"),51.,.84,.74,.073],
 ["Lab",Color("7498ba"),Color("1d3c4c"),53.,.79,.68,.041],
 ["Sewer",Color("768d9d"),Color("20393a"),50.,.74,.66,.048]]
var curves=[]
var zone=-1
var sun=DirectionalLight3D.new()
var env=Environment.new()
var steam
var city_floor
var room_floor
var baked=LightmapGI.new()
var surface_map
var plates=preload("res://plates.png")
var floor_mat

func setup(world):
 var noise=FastNoiseLite.new()
 noise.frequency=.055
 noise.fractal_octaves=4
 var height=noise.get_seamless_image(512,512)
 height.convert(Image.FORMAT_RGB8)
 height.generate_mipmaps()
 surface_map=ImageTexture.create_from_image(height)
 world.add_child(sun)
 sun.rotation_degrees=Vector3(-39,64,0)
 sun.light_color=Color("c6e4ff")
 sun.light_energy=1.36
 sun.directional_shadow_mode=DirectionalLight3D.SHADOW_PARALLEL_2_SPLITS
 sun.directional_shadow_split_1=.55
 sun.directional_shadow_max_distance=54.
 sun.shadow_normal_bias=.65
 sun.shadow_bias=.045
 sun.shadow_opacity=.82
 sun.shadow_blur=1.45
 env.background_mode=Environment.BG_SKY
 env.sky=Sky.new()
 env.sky.radiance_size=Sky.RADIANCE_SIZE_128
 env.sky.sky_material=ShaderMaterial.new()
 env.sky.sky_material.shader=preload("res://sky.gdshader")
 env.reflected_light_source=Environment.REFLECTION_SOURCE_SKY
 env.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
 env.ambient_light_color=Color("7789bf")
 env.ambient_light_energy=.72
 env.fog_enabled=true
 env.fog_mode=Environment.FOG_MODE_DEPTH
 env.fog_depth_curve=1.65
 env.tonemap_mode=Environment.TONE_MAPPER_ACES
 env.adjustment_enabled=true
 env.adjustment_contrast=1.075
 for preset in ZONES:curves.append(grade(preset[6]))
 apply_zone(-1)
 env.glow_strength=.63
 env.glow_hdr_threshold=1.12
 env.glow_hdr_luminance_cap=2.25
 env.glow_hdr_scale=1.7
 for level in 7:env.set_glow_level(level,1. if level==2 else 0.)
 var atmosphere=WorldEnvironment.new()
 atmosphere.environment=env
 world.add_child(atmosphere)
 floor_mat=library.floor_surface(surface_map,plates)
 city_floor=preload("res://pavement.gd").new()
 city_floor.material_override=floor_mat
 world.add_child(city_floor)
 room_floor=MeshInstance3D.new()
 room_floor.mesh=city_floor.mesh
 room_floor.material_override=floor_mat
 room_floor.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
 world.add_child(room_floor)
 world.add_child(baked)
 baked.light_data=preload("res://avenue.res")
 switch_floor(false)
 quality(false)

func switch_floor(interior):
 city_floor.visible=!interior
 room_floor.visible=interior

func quality(eco):
 if steam:steam.visible=!eco
 sun.shadow_enabled=!eco
 env.glow_enabled=!eco

func apply_zone(kind):
 zone=kind+1
 var preset=ZONES[zone]
 env.ambient_light_color=preset[1]
 env.fog_light_color=preset[2]
 env.fog_depth_begin=25. if zone==0 else 26.
 env.fog_depth_end=preset[3]
 env.fog_density=.76 if zone==0 else .94
 env.adjustment_saturation=preset[4]
 env.glow_intensity=preset[5]
 env.adjustment_color_correction=curves[zone]
 env.tonemap_exposure=1.01 if zone==0 else 1.04

func grade(warmth):
 var lut=ImageTexture3D.new()
 var slices:Array[Image]=[]
 for z in 16:
  var img=Image.create(16,16,false,Image.FORMAT_RGB8)
  for y in 16:
   for x in 16:
    var rgb=Vector3(x,y,z)/15.
    var luma=rgb.dot(Vector3(.213,.715,.072))
    var tone=Vector3(-.019,.009,.024).lerp(Vector3(warmth,.022,-.039),luma)
    rgb+=tone*4.*luma*(1.-luma)
    img.set_pixel(x,y,Color(rgb.x,rgb.y,rgb.z))
  slices.append(img)
 lut.create(Image.FORMAT_RGB8,16,16,16,false,slices)
 return lut
