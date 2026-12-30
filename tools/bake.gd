extends SceneTree
# Offline diffuse irradiance for the horizontal receiver. Direct light plus
# a broad proxy for first bounce, clipped at each shop's back wall.
const DENSITY=6
func _initialize():
 if DisplayServer.get_name()=="headless":
  push_error("Bake with the Vulkan renderer to serialize the texture array.")
  quit(1)
  return
 var img=Image.create(248*DENSITY,112*DENSITY,false,Image.FORMAT_RGB8)
 for x in [-97,-43,-27,-11,11,27,43,97]:
  for z in ([-30,-15,15,30] if abs(x)>90 else [-25,-11,11,25]):
   var tint=[Color("36efff"),Color("ff295b"),Color("ffa437")][posmod(int(x/4)+int(z/7),3)].srgb_to_linear()
   for off in [Vector3(0,2.9,5.9),Vector3(2.6,2.5,-.9),Vector3(-2.6,2.5,-.9),Vector3(0,2.,-5.6)]:
    var c=Color("ffc483").srgb_to_linear() if off.x<0 else tint
    for i in range(-48,49):
     for j in range(-48,49):
      var dx=(i+.5)/DENSITY
      var dz=(j+.5)/DENSITY
      if (off.z>5. and dz<-.9) or (off.z< -5. and dz>.6):continue
      if off.x!=0. and (abs(dx+off.x)>5.5 or abs(dz+off.z)>5.):continue
      var d=Vector3(dx,off.y,dz).length()
      if d>=8.:continue
      var power=(7.*off.y/(d*d*d)+.14)*(1.-smoothstep(4.,8.,d))
      var u=roundi((124+x+off.x)*DENSITY)+i
      var v=roundi((56+z+off.z)*DENSITY)+j
      img.set_pixel(u,v,img.get_pixel(u,v)+c*power)
 img.generate_mipmaps()
 var array=Texture2DArray.new()
 array.create_from_images([img])
 var data=LightmapGIData.new()
 data.uses_spherical_harmonics=false
 data.lightmap_textures=[array]
 data.add_user(NodePath("../Avenue"),Rect2(0,0,1,1),0,-1)
 quit(ResourceSaver.save(data,"res://avenue.res",ResourceSaver.FLAG_COMPRESS))
