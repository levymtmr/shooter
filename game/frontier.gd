extends RefCounted
var signs=[]
var panels=[]

func open_roof(p):
 var opening=smoothstep(62.,67.,absf(p.x))*(1.-smoothstep(1.75,3.55,absf(p.y)))*(1.-smoothstep(71.,75.,absf(p.x)))
 for i in 2:
  var amount=opening if int(p.x>0)==i else 0.
  signs[i].visible=amount<.81
  for j in 2:
   var part=panels[i*2+j]
   part.position.z=(j*2-1)*1.81*amount
   part.scale.z=1.-amount*.69
 return opening

var fade=0.
const THRESHOLD=69.75

func traverse(w,p,dt):
 fade=maxf(0.,fade-dt*3.2)
 if w.dungeon.index>=0:return false
 var delta=p-w.hive.GATE
 if absf(delta.x)<1.15 and delta.y<-.45 and delta.y> -1.1:
  w.dungeon.switch(w,2)
  w.dungeon.arrival=w.hive.GATE+Vector2(0,2.6)
  fade=1.
  return true
 if absf(p.y)>1.9:return false
 var x=absf(p.x)
 # Only cross from inside the stairwell. The street behind it stays traversable.
 if x<THRESHOLD or x>72.:return false
 var id=int(p.x>0.)
 w.dungeon.switch(w,id)
 w.dungeon.arrival=w.dungeon.GATES[id]
 fade=1.
 w.mixer.cue("dash",-11.,.72)
 return true

var clusters=[]
var caches=[]
const POINTS=[Vector2(-84,-27),Vector2(-84,27),Vector2(84,-27),Vector2(84,27)]
const NAMES=["CINTURÃO DE CINZAS","JARDINS IÔNICOS"]

func build(w,k):
 for i in 2:
  var side=i*2-1
  var c=k.GOLD if !i else k.ICE
  # A sunken freight entrance at the end of the arterial road.
  for t in [-1,1]:w.obstacle(Vector2(side*66.75,t*2.45),Vector2(12.5,.62),true)
  w.obstacle(Vector2(side*72.9,0),Vector2(.6,5.),true)
  if !k.models.has("descent"+str(i)):
   for t in [-1,1]:
    for j in 15:
     k.part(side*(54+j*4),.67,t*42,3.94,1.34,1,k.BLACK)
     k.part(side*(54+j*4),1.4,t*42,3.63,.1,.18,c)
    k.part(side*66.75,-.57,t*2.45,12.5,3.1,.62,k.STEEL,k.BEVEL)
    k.part(side*65,1.,t*2.45,9,.1,.2,c)
    k.part(side*68,1.,t*2.45,.8,5.4,.9,k.BLACK,k.BEVEL)
    k.part(side*67.55,1.,t*2.45,.1,4.6,.35,c)
    for j in 5:
     k.part(side*(60-j*2),.03,t*1.75,1.4,.045,.12,c)
    # Flanged service pipes and inset access panels on both sides of the cut.
    for j in 7:
     var px=side*(61.24+1.73*j)
     k.part(px,.58,t*2.78,1.59,.79,.12,k.BLACK,k.BEVEL)
     for h in [.32,.49,.66]:k.part(px,h,t*2.86,1.23,.068,.076,k.EDGE)
     k.part(px,.91,t*2.85,.83,.069,.06,c if j%2 else k.EDGE)
     k.part(px,1.06,t*2.45,.11,.1,.57,k.EDGE)
    for j in 2:
     k.part(side*70.46,1.41+j*.36,t*2.41,4.95,.31,.31,Color("94562e") if !j else k.EDGE,1,1)
     for l in 5:k.part(side*(68.4+l),1.41+j*.36,t*2.41,.13,.41,.41,k.BLACK,1,1)
    for j in 3:
     var px=side*(54.83+j*2.18)
     k.part(px,.026,t*2.18,2.13,.042,1.06,k.BLACK)
     for h in 8:k.part(px+.229*h-.8,.062,t*2.18,.13,.042,.88,k.STEEL)
     k.part(px,.083,t*2.64,1.78,.037,.05,c)
    k.part(side*61,.74,t*2.42,.74,1.53,.77,k.BLACK,k.BEVEL)
    k.part(side*61,1.56,t*2.42,.67,.16,.61,c,k.BEVEL)
    k.part(side*61,1.72,t*2.42,.54,.17,.53,k.EDGE,k.BEVEL)
    for j in 4:k.part(side*60.61,.41+j*.2,t*2.42,.065,.081,.51,k.EDGE)
   for j in 16:
    var h=-.125*j
    var x=side*(61.25+.5*j)
    k.part(x,h-.13,0,.51,.26,4.4,k.STEEL)
    k.part(x-side*.2,h+.012,0,.07,.03,4.3,c)
   # Recessed service passage, ribs and illuminated conduits beyond the steps.
   k.part(side*71,-2.14,0,4.1,.28,4.35,k.BLACK)
   for j in 12:
    k.part(side*(69.15+j*.31),-2.,0,.22,.055,4.2,k.STEEL)
   for t in [-1,1]:
    for j in 4:
     k.part(side*70.4,-1.48+j*.49,t*2.04,4.6,.17,.17,k.EDGE if j%2 else k.BLACK,1,1)
    for j in 6:
     var px=side*(61.5+j*1.25)
     var h=.71-j*.3125
     k.part(px,h-.38,t*1.98,.1,.76,.1,k.EDGE,1)
     k.segment(Vector3(px,h,t*1.98),Vector3(px+side*1.25,h-.3125,t*1.98),.095,k.EDGE)
   for j in 4:
    var px=side*(67.86+j*1.47)
    for t in [-1,1]:
     k.part(px,-.65,1.94*t,.29,2.74,.3,k.BLACK,k.BEVEL)
     k.part(px,-.53,1.77*t,.095,1.92,.056,c)
     k.segment(Vector3(px,.64,t*1.96),Vector3(px,1.87,t*1.15),.34,k.STEEL)
     k.segment(Vector3(px,.56,t*1.78),Vector3(px,1.71,t*1.05),.065,c)
   k.part(side*72.9,-.15,0,.55,4.1,4.55,Color("040810"))
   for j in 3:
    for t in [-1,1]:
     k.segment(Vector3(side*(69.12+j),-1.94,t*.67),Vector3(side*(69.51+j),-1.94,0),.068,c)
   for j in range(-10,11):
    k.part(side*110,.7,j*4,1,1.4,3.96,k.STEEL)
    k.part(side*110,1.45,j*4,.12,.07,3.6,c)
  k.finish(w,"descent"+str(i))
  for t in [-1,1]:
   if !k.models.has("shutter%d_%d"%[i,t]):
    for j in 4:
     var px=side*(67.86+j*1.47)
     k.part(px,1.85,.61*t,.35,.32,1.22,k.BLACK,k.BEVEL)
     k.part(px,1.67,.49*t,.23,.075,.98,c)
    for j in 3:
     var px=side*(68.61+j*1.47)
     k.part(px,2.08,t*1.17,1.43,.13,2.31,k.STEEL,k.BEVEL)
     k.part(px,2.16,t*1.61,1.19,.086,.094,c)
     for l in 6:
      k.part(px-.48+.19*l,2.16,t*.83,.12,.052,1.13,k.BLACK)
     for s in [-1,1]:k.part(px+s*.51,2.17,t*1.99,.11,.09,.11,k.EDGE,1)
   panels.append(k.finish(w,"shutter%d_%d"%[i,t]))
  var signboard=Label3D.new()
  signboard.billboard=BaseMaterial3D.BILLBOARD_ENABLED
  signboard.position=Vector3(side*67.4,3.3,-1.1)
  signs.append(signboard)
  signboard.text="▼  "+w.lang.localize(w.dungeon.NAMES[i])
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
  if !k.models.has("salvage"):
   k.part(0,.55,0,1.54,1.1,1.2,k.BLACK,k.BEVEL)
   k.trim_case(0,0,1.54,1.1,1.2,k.ICE)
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
  if !k.models.has("trail"+str(i)):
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
