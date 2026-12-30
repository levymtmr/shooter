extends RefCounted
var sun=DirectionalLight3D.new()
var env=Environment.new()
var lamps=[]
var surface_map
var plates=preload("res://plates.png")
var floor_mat=ShaderMaterial.new()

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
 sun.directional_shadow_mode=DirectionalLight3D.SHADOW_ORTHOGONAL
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
 env.ambient_light_color=Color("88a7b6")
 env.ambient_light_energy=.67
 env.fog_enabled=true
 env.fog_mode=Environment.FOG_MODE_DEPTH
 env.fog_depth_begin=25.
 env.fog_depth_end=69.
 env.fog_density=.68
 env.fog_light_color=Color("29445a")
 env.fog_depth_curve=1.65
 env.tonemap_mode=Environment.TONE_MAPPER_ACES
 env.adjustment_enabled=true
 env.adjustment_saturation=.88
 env.adjustment_contrast=1.015
 env.adjustment_color_correction=grade()
 env.glow_intensity=.72
 env.glow_strength=.76
 env.glow_hdr_threshold=1.15
 for level in 7:env.set_glow_level(level,1. if level==2 else 0.)
 world.cam.environment=env
 var ground=MeshInstance3D.new()
 ground.mesh=PlaneMesh.new()
 ground.mesh.size=Vector2(248,112)
 ground.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
 floor_mat.shader=preload("res://wet.gdshader")
 floor_mat.set_shader_parameter("grain",surface_map)
 floor_mat.set_shader_parameter("plates",plates)
 ground.material_override=floor_mat
 world.add_child(ground)
 for i in 2:
  var lamp=OmniLight3D.new()
  lamp.omni_range=8.
  lamp.light_energy=5.
  lamp.shadow_enabled=false
  world.add_child(lamp)
  lamps.append(lamp)
 quality(false)

func quality(eco):
 sun.shadow_enabled=!eco
 env.glow_enabled=!eco
 for lamp in lamps:lamp.visible=!eco

func update(world,p):
 if world.eco:return
 for i in 2:
  var nearest=INF
  var lamp=lamps[i]
  if absf(p.x)>55. and absf(p.y)<9. and absf(p.x)<78.:
   var s=signf(p.x)
   lamp.position=Vector3(s*(63.4+5.45*i),1.76 if !i else .78,1.58 if !i else -1.58)
   lamp.light_color=Color("ff922f") if s<0 else Color("36deff")
   lamp.light_energy=4.2 if !i else 6.
   continue
  for b in world.blocks:
   var offset=p-b[1]
   if absf(offset.x)<5.5 and absf(offset.y)<5.:
    lamp.position=world.xyz(b[1]+Vector2(-2.6 if i else 2.6,-.9),2.83)
    lamp.light_color=Color("ffc483") if i else b[0].get_child(0).modulate
    nearest=0.
    break
   if (b[1].x<p.x)!=bool(i):continue
   var pos=b[1]+Vector2(0,6.)
   var dist=p.distance_squared_to(pos)
   if dist<nearest:
    nearest=dist
    lamp.position=world.xyz(pos,2.45)
    lamp.light_color=b[0].get_child(0).modulate
  lamp.light_energy=5.4*(1.-smoothstep(100.,256.,nearest))

func grade():
 var lut=ImageTexture3D.new()
 var slices:Array[Image]=[]
 for z in 16:
  var img=Image.create(16,16,false,Image.FORMAT_RGB8)
  for y in 16:
   for x in 16:
    var rgb=Vector3(x,y,z)/15.
    var luma=rgb.dot(Vector3(.213,.715,.072))
    var tone=Vector3(-.014,.006,.016).lerp(Vector3(.055,.016,-.032),luma)
    rgb+=tone*4.*luma*(1.-luma)
    img.set_pixel(x,y,Color(rgb.x,rgb.y,rgb.z))
  slices.append(img)
 lut.create(Image.FORMAT_RGB8,16,16,16,false,slices)
 return lut
