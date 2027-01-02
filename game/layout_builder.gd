extends RefCounted
# Visual anchors stay outside the collision grid. Only the layout owns cover.
var perimeter=Node3D.new()
var anchors={}
var batches={}

func seed_for(w):
 return w.gear.world_seed ^ (w.dungeon.expedition*31+w.wave*7919+w.dungeon.index)

const ROOMS=[
 preload("res://scenes/dungeons/Fundicao.tscn"),
 preload("res://scenes/dungeons/Nucleo.tscn"),
 preload("res://scenes/dungeons/ForjaDoTita.tscn"),
 preload("res://scenes/dungeons/CamaraEspectral.tscn"),
 preload("res://scenes/dungeons/Cisterna.tscn")
]

func rooms(w,kit):
 for i in 5:
  w.walls=[]
  var color=[kit.GOLD,kit.ICE,kit.GOLD,kit.ICE,Color("95ff45")][i]
  if !kit.models.has("room"+str(i)):
   for side in [-1,1]:
    kit.part(side*17,.7,0,1,1.4,24,kit.STEEL)
    kit.part(side*16.55,1.45,0,.16,.11,24,color)
    kit.part(0,.66,side*12,35,1.32,1,kit.BLACK)
    kit.part(0,1.37,side*11.6,35,.07,.14,color)
    for j in range(-8,9):
     kit.part(j*2,.02,side*10.6,1.33,.02,.13,color)
     kit.part(j*2,.88,side*12,1.85,.66,1.1,kit.STEEL)
  w.levels.build(w,kit,i,color)
  if !kit.models.has("room"+str(i)):w.dungeon.industrial(kit,color)
  var node=ROOMS[i].instantiate()
  node.get_node("Referencia").free()
  var shell=node.get_node("Sala").find_children("*","MeshInstance3D",true,false)[0]
  var works=node.get_node("Industrial").find_children("*","MeshInstance3D",true,false)[0]
  shell.mesh=kit.bake("room"+str(i))
  # Sector-specific meshes are pooled. Retain the authored transforms for each room.
  var mounts=[]
  for item in node.get_children():
   if !item.has_meta("module"):continue
   mounts.append(item.transform)
   item.free()
  w.add_child(node)
  node.hide()
  var grid=AStarGrid2D.new()
  grid.region=Rect2i(-25,-11,51,23)
  grid.diagonal_mode=AStarGrid2D.DIAGONAL_MODE_ONLY_IF_NO_OBSTACLES
  grid.update()
  for x in range(-25,26):
   for y in range(-11,12):
    for wall in w.walls:
     if wall[3].has_point(Vector2(x,y)):grid.set_point_solid(Vector2i(x,y))
  w.dungeon.rooms.append({node=node,shell=shell,works=works,mounts=mounts,walls=w.walls,grid=grid})
 w.walls=w.dungeon.city_walls
 build_edge(w,w.lighting.library)

func cover(w,k,p,d,tall,c,built):
 w.obstacle(p,d,tall)
 if built:return
 var h=2.35 if tall else .93
 k.part(p.x,h/2,p.y,d.x,h,d.y,k.STEEL,k.BEVEL)
 k.part(p.x,.048,p.y,d.x+.26,.09,d.y+.24,Color("060911"),k.BEVEL)
 if !tall and d.y>d.x:
  k.trim_case(p.x,p.y,d.x,h,d.y,c)
  return
 k.part(p.x,h,p.y,d.x*.97,.09,d.y*.97,k.BLACK)
 if tall:
  for s in [-1,1]:
   k.part(p.x+s*d.x*.46,h*.5,p.y,d.x*.16,h+.12,d.y*.97,k.BLACK)
   k.part(p.x,h*.5,p.y+s*d.y*.5,d.x*.77,h*.84,.09,k.BLACK)
   for j in 3:
    k.part(p.x+s*d.x*.542,h*.5,p.y+(j-1)*.42,.12,2.,.18,k.EDGE if j==1 else Color("8b5941"),1)
   for j in 8:
    k.part(p.x,.48+j*.17,p.y+s*(d.y*.5+.08),d.x*.68,.078,.13,k.STEEL)
   k.part(p.x,1.99,p.y+s*(d.y*.5+.08),d.x*.58,.074,.07,c)
  k.part(p.x,.18,p.y,d.x+.17,.32,d.y+.17,k.BLACK)
  k.part(p.x,h+.12,p.y,1.65,.18,1.65,k.EDGE,1)
  k.part(p.x,h+.24,p.y,1.22,.1,1.22,c,1)
  k.part(p.x,h+.33,p.y,.87,.12,.87,k.BLACK,1)
 else:
  for j in range(-2,3):
   var x=p.x+j*d.x*.189
   k.part(x,h+.062,p.y,d.x*.174,.09,.88,k.STEEL)
   k.part(x,h+.121,p.y,d.x*.129,.055,.55,k.BLACK)
   k.part(x,h+.157,p.y,d.x*.104,.053,.31,c)
   for side in [-1,1]:
    k.part(x,.45,p.y+.51*side,d.x*.17,.69,.068,k.BLACK)
    k.part(x,.49,p.y+.55*side,d.x*.136,.46,.042,Color("4a535b"))
    k.part(x,.41,p.y+.58*side,d.x*.093,.073,.037,k.BLACK)
    k.part(x,.81,p.y+.56*side,d.x*.124,.054,.036,k.EDGE)
    k.part(x,h+.123,p.y+.354*side,d.x*.08,.043,.052,k.EDGE)

func anchor(slot,p,yaw,scale=Vector3.ONE):
 var marker=Marker3D.new()
 if !anchors.has(slot):anchors[slot]=[]
 marker.name=slot+"_"+str(anchors[slot].size())
 marker.transform=Transform3D(Basis(Vector3.UP,yaw)*Basis.from_scale(scale),p)
 perimeter.add_child(marker)
 anchors[slot].append(marker)

func build_edge(w,library):
 w.add_child(perimeter)
 perimeter.hide()
 # Continuous foundation below the side passages. Keep openings at x = ±26.
 for side in [-1,1]:
  var yaw=PI if side>0 else 0.
  for bay in range(-6,7):
   var x=bay*4.
   anchor("brace",Vector3(x,-9.,side*12.64),yaw,Vector3(1.,9.,2.))
   anchor("wall",Vector3(x,0.,side*12.68),yaw)
   anchor("duct",Vector3(x,-.88,side*11.98),yaw)
   anchor("cable",Vector3(x,1.,side*12.64),yaw)
   if bay%2==0:anchor("lamp",Vector3(x,1.,side*12.45),yaw)
   # An unbroken second service gallery behind the retaining wall.
   anchor("brace",Vector3(x,-12.,side*16.),yaw,Vector3(1.,11.,5.))
   anchor("duct",Vector3(x,-1.14,side*15.78),yaw)
   if side<0:
    # Two closed tiers rise behind the north wall, below the camera sightline.
    var crown=2.6+posmod(bay,3)*.47
    anchor("brace",Vector3(x,-1.2,-16.),yaw,Vector3(1.,crown+1.2,4.))
    anchor("duct",Vector3(x,1.34,-14.73),yaw)
    anchor("wall",Vector3(x,crown,-16.),yaw,Vector3(1.,1.,3.))
    anchor("lamp",Vector3(x,crown-.58,-14.8),yaw)
    anchor("brace",Vector3(x,-4.,-20.),yaw,Vector3(1.,10.,6.))
    anchor("cable",Vector3(x,4.5,-18.11),yaw)
    anchor("duct",Vector3(x,5.5,-18.11),yaw)
    anchor("wall",Vector3(x,6.,-20.),yaw,Vector3(1.,.62,1.4))
    if posmod(bay,3)!=1:anchor("lamp",Vector3(x,5.,-18.04),yaw)
  for bay in range(-3,3):
   anchor("brace",Vector3(side*25.9,-9.,bay*4.+2.),-side*PI*.5,Vector3(1.,10.48,1.))
 for slot in anchors:
  var mesh=library.assets.module(slot)
  if !mesh:continue
  var mm=MultiMesh.new()
  mm.transform_format=MultiMesh.TRANSFORM_3D
  mm.mesh=mesh
  mm.instance_count=anchors[slot].size()
  for i in mm.instance_count:mm.set_instance_transform(i,anchors[slot][i].transform)
  var node=MultiMeshInstance3D.new()
  node.multimesh=mm
  node.material_override=library.module(slot)
  node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
  perimeter.add_child(node)
  batches[slot]=node
