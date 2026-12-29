extends RefCounted
var clusters=[]
var caches=[]
const POINTS=[Vector2(-84,-27),Vector2(-84,27),Vector2(84,-27),Vector2(84,27)]
const NAMES=["CINTURÃO DE CINZAS","JARDINS IÔNICOS"]

func build(w,k):
 for i in 2:
  var side=i*2-1
  var c=k.GOLD if !i else k.ICE
  # A sunken freight entrance at the end of the arterial road.
  for t in [-1,1]:
   for j in 10:
    k.part(side*(54+j*4),.67,t*34,3.94,1.34,1,k.BLACK)
    k.part(side*(54+j*4),1.4,t*34,3.63,.1,.18,c)
   w.obstacle(Vector2(side*65,t*2.45),Vector2(9,.62),true)
   k.part(side*65,.18,t*2.45,9,1.6,.62,k.STEEL)
   k.part(side*65,1.,t*2.45,9,.1,.2,c)
   k.part(side*68,1.,t*2.45,.8,5.4,.9,k.BLACK)
   k.part(side*67.55,1.,t*2.45,.1,4.6,.35,c)
   for j in 5:
    k.part(side*(60-j*2),.03,t*1.75,1.4,.045,.12,c)
  w.obstacle(Vector2(side*69,0),Vector2(1,4.6),true)
  for j in 16:
   var h=-.125*j
   var x=side*(61.25+.5*j)
   k.part(x,h-.13,0,.51,.26,4.4,k.STEEL)
   k.part(x-side*.2,h+.012,0,.07,.03,4.3,c)
  k.part(side*69,.5,0,.9,5.1,5,k.BLACK)
  k.part(side*68.46,.25,0,.14,4.4,3.86,k.STEEL)
  for j in 12:k.part(side*68.33,-1.6+j*.34,0,.12,.21,3.8,k.BLACK)
  k.part(side*68.2,2.76,0,.32,.14,5,c)
  for j in range(-8,9):
   k.part(side*90,.7,j*4,1,1.4,3.96,k.STEEL)
   k.part(side*90,1.45,j*4,.12,.07,3.6,c)
  for j in range(-8,9):
   for s in [-1,1]:
    k.part(side*(70+j*2),.015,3.65*s,1.83,.025,.28,k.STEEL)
    k.part(side*(70+j*2),.036,3.65*s,1.23,.014,.08,c)
  k.finish(w,"descent"+str(i))
  var signboard=Label3D.new()
  signboard.billboard=BaseMaterial3D.BILLBOARD_ENABLED
  signboard.position=Vector3(side*66,3.56,0)
  signboard.text="▼  "+w.dungeon.NAMES[i]
  signboard.modulate=c
  signboard.font_size=54
  signboard.pixel_size=.012
  w.add_child(signboard)
  for t in [-1,1]:
   for j in 4:
    var key="biome"+str(i)
    if !k.models.has(key):
     k.part(0,.34,0,3.8,.68,10,k.BLACK)
     for z in [-3,0,3]:
      if i==0:
       k.part(0,1.08,z,2.1,1.61,2.1,Color("873925"),1)
       for y in [.82,1.73]:k.part(0,y,z,2.22,.11,2.22,k.EDGE,1)
       k.part(0,1.95,z,1.78,.16,1.78,c,1)
       k.part(0,2.05,z,1.39,.1,1.39,k.BLACK,1)
       for s in [-1,1]:k.part(s*1.48,1.,z,.47,.47,3.1,k.STEEL,1,2)
      else:
       k.part(0,1.25,z,.46,1.9,.46,Color("386968"),1)
       for l in 6:
        var a=Vector2.from_angle(l*TAU/6)
        k.part(a.x*.83,1.5+(l%2)*.33,z+a.y*.83,1.34,1.1,1.38,Color("16765b") if l%2 else Color("369a79"),2)
        k.part(a.x*1.22,1.98,z+a.y*1.22,.23,.41,.23,c,2)
       k.part(0,2.39,z,1.58,.65,1.58,Color("6b54ad"),2)
       k.part(0,2.75,z,.41,.15,.41,c,1)
     for s in [-1,1]:k.part(s*1.84,.64,0,.1,.12,9.55,c)
    var n=k.finish(w,key)
    w.obstacle(Vector2.ZERO,Vector2(4,10),true)
    clusters.append([n,w.walls.back(),side,t,j])
 for p in POINTS:
  if caches.is_empty():
   k.part(0,.55,0,1.54,1.1,1.2,k.BLACK)
   for j in [-1,1]:k.part(j*.52,.64,0,.14,1.11,1.3,k.GOLD)
   k.part(0,1.25,0,.51,.22,.51,k.ICE,1)
  var node=k.finish(w,"salvage")
  node.position=w.xyz(p)
  caches.append(node)
 setup_routes(w,k)
 generate(w)

func generate(w):
 var rng=RandomNumberGenerator.new()
 rng.seed=w.gear.world_seed
 for entry in clusters:
  var p=Vector2(entry[2]*(55+entry[4]*8+rng.randf_range(-.8,.8)),entry[3]*rng.randf_range(11.,25.))
  entry[0].position=w.xyz(p)
  var wall=entry[1]
  wall[0].position=p-Vector2(2,5)
  wall[2].position=w.xyz(wall[0].position,-1.)
  wall[3]=wall[0].grow(.53)
 if w.dungeon.city_grid:
  var grid=w.dungeon.city_grid
  grid.fill_solid_region(grid.region,false)
  for wall in w.dungeon.city_walls:
   var r=wall[3]
   grid.fill_solid_region(Rect2i(Vector2i(r.position.ceil()),Vector2i(r.end.floor()-r.position.ceil())+Vector2i.ONE).intersection(grid.region))

  plot(grid)

func tick(w,p):
 for i in 4:
  caches[i].visible=i not in w.gear.found
  if caches[i].visible and p.distance_squared_to(POINTS[i])<3.:
   w.gear.found.append(i)
   w.gear.earn(65)
   w.gear.growth.gain(w,90)
   w.city.note="Reserva encontrada   +65 CR   +90 XP"
   w.city.message_time=3.
   w.mixer.cue("cash",-11.)

var routes=[]
var paths=[]
func setup_routes(w,k):
 for i in 4:
  var c=k.GOLD if i<2 else k.ICE
  k.part(0,.02,0,1.47,.036,1.06,k.BLACK)
  for s in [-1,1]:
   k.part(.61*s,.046,0,.074,.019,.72,c)
   k.part(.28*s,.043,0,.36,.016,.81,k.STEEL)
  var piece=k.finish(w,"trail"+str(i))
  var n=MultiMeshInstance3D.new()
  n.multimesh=MultiMesh.new()
  n.multimesh.transform_format=MultiMesh.TRANSFORM_3D
  n.multimesh.mesh=piece.mesh
  piece.free()
  n.multimesh.instance_count=120
  n.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
  w.add_child(n)
  paths.append(n.multimesh)

func plot(grid):
 routes.clear()
 for i in 4:
  var start=Vector2i(52*signi(int(POINTS[i].x)),0)
  var route=grid.get_point_path(start,Vector2i(POINTS[i]))
  routes.append(route)
  var mm=paths[i]
  mm.visible_instance_count=clampi(route.size()-1,0,mm.instance_count)
  for j in mm.visible_instance_count:
   var step=route[j+1]-route[j]
   var pos=route[j]+step*.5
   var rot=Basis(Vector3.UP,atan2(step.x,step.y))
   mm.set_instance_transform(j,Transform3D(rot.scaled_local(Vector3(1.,1.,step.length())),Vector3(pos.x,0.,pos.y)))
