extends RefCounted
const REACH={"smelter":8.,"warden":18.,"stalker":5.,"sniper":18.}
const GATES=[Vector2(-66.5,0),Vector2(66.5,0)]
const NAMES=["FUNDIÇÃO","NÚCLEO"]
const COLORS=[Color("ffae42"),Color("56faff")]
const BOUNDS=Vector2(25,11)
var index=-1
var city_nodes=[]
var city_walls=[]
var city_grid
var expedition=0
var wings
var rooms=[]
var arrival=Vector2.ZERO
var base_power=1
var base_speed=6.
var elapsed=0.
var boss_hp=0
var boss_name=""

func setup(w,kit,start):
 wings=w.wings
 for j in range(start,w.get_child_count()):city_nodes.append(w.get_child(j))
 city_walls=w.walls
 city_grid=w.streets
 for i in 5:
  w.walls=[]
  var color=[kit.GOLD,kit.ICE,kit.GOLD,kit.ICE,Color("95ff45")][i]
  for side in [-1,1]:
   kit.part(side*17,.7,0,1,1.4,24,kit.STEEL)
   kit.part(side*16.55,1.45,0,.16,.11,24,color)
   kit.part(0,.66,side*12,35,1.32,1,kit.BLACK)
   kit.part(0,1.37,side*11.6,35,.07,.14,color)
   for j in range(-8,9):
    kit.part(j*2,.02,side*10.6,1.33,.02,.13,color)
    kit.part(j*2,.88,side*12,1.85,.66,1.1,kit.STEEL)
  w.levels.build(w,kit,i,color)
  industrial(kit,color)
  var node=kit.finish(w,"room"+str(i))
  node.hide()
  var grid=AStarGrid2D.new()
  grid.region=Rect2i(-25,-11,51,23)
  grid.diagonal_mode=AStarGrid2D.DIAGONAL_MODE_ONLY_IF_NO_OBSTACLES
  grid.update()
  for x in range(-25,26):
   for y in range(-11,12):
    for wall in w.walls:
     if wall[3].has_point(Vector2(x,y)):grid.set_point_solid(Vector2i(x,y))
  rooms.append({node=node,walls=w.walls,grid=grid})
 w.walls=city_walls
 preload("res://industrial.gd").install(w,kit)
 atmosphere(w,kit)
 w.levels.setup(w,kit)

func cover(w,k,p,d,tall,c):
 w.obstacle(p,d,tall)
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

func switch(w,id):
 wings.legacy_wave=-1
 if id>=0:
  expedition=Time.get_ticks_usec()
  arrival=w.actors[0].p
  base_power=w.power
  base_speed=w.speed
 else:
  w.power=base_power
  w.speed=base_speed
 index=id
 scenery(w)
 w.lighting.floor_mat.set_shader_parameter("room",id)
 for n in city_nodes:n.visible=id<0

 w.walls=city_walls if id<0 else rooms[id].walls
 w.streets=city_grid if id<0 else rooms[id].grid
 w.limit=w.LIMIT if id<0 else BOUNDS
 w.gear.nearby=""
 w.wave=1
 w.hp=w.gear.growth.life()
 w.spawn()
 w.screen("play")

func gate(p):
 for i in 2:
  if GATES[i].distance_to(p)<2.3:return i
 return -1

func position(i):
 if !i:return arrival if index<0 else Vector2.ZERO
 if i>=6 and i<15 and i-6<wings.spawns.size():return wings.spawns[i-6]
 if i==15:return Vector2(-8,0)
 return Vector2(14 if i%2 else -14,-9+int((i-1)/2)*3)

func configure(w,a,i):
 a.role=["guard","left","right","sniper","heavy"][(i-1)%5] if i else "player"
 a.mode="advance"
 a.cover_id=-1
 a.stun=0.
 a.hp=1 if !i else 0
 if index<0 or !i:return
 var boss=w.wave%5==0
 if i==15 and boss:
  a.role="boss"
  boss_hp=36+8*w.wave
  boss_name=w.encounter.NAMES[w.encounter.kind]
  a.hp=boss_hp
  a.motion.spectral=w.encounter.kind==1
  a.n.scale=Vector3.ONE*[1.74,1.52,1.62][w.encounter.kind]
 elif i<=mini(14,7+w.wave+index*2)-(4 if boss else 0):
  if !boss and i in w.sector.UNITS:
   a.role=w.sector.ROLES[w.sector.kind]
   a.n.scale=Vector3.ONE*[1.23,1.06,.91][w.sector.kind]
  a.hp=3+w.wave+(4 if a.role in ["heavy","smelter"] else 0)
  w.squad.equip(w,a,i)
  if a.role=="heavy":a.n.scale=Vector3.ONE*1.17
  if a.role=="sniper":a.n.scale=Vector3(.88,1.12,.88)
 a.motion.weapon={"smelter":3,"warden":5,"stalker":1,"sniper":5,"heavy":4,"boss":1 if a.motion.spectral else 6,"left":1,"right":1}.get(a.role,0)
 a.wait=1.15+float(i%3)*.33

func back(mid):
 return Rect2(mid+Vector2(-152,-246),Vector2(304,62))

func paint(w):
 var mid=w.size*.5
 if index<0:
  for i in 2:
   var center=w.map_center+GATES[i]*w.map_scale()
   w.hud.draw_rect(Rect2(center-Vector2(5,5),Vector2(10,10)),COLORS[i])
   if w.state=="map":w.label(center+Vector2(0,-22),NAMES[i],18,COLORS[i])
  if w.state=="map":return
  var id=gate(w.actors[0].p)
  if id>=0:
   var rect=w.gear.shop(w)
   w.glass.panel(w.hud,rect)
   w.label(rect.get_center(),"ENTRAR  /  "+NAMES[id],18,COLORS[id])
  return
 var center=w.map_center
 var scale=w.map_scale()
 w.map_frame()
 if wings.root.visible:
  wings.paint(w,center,scale)
 for side in [-1,1]:
  if !wings.known(Vector2(side*14,0)):continue
  w.hud.draw_rect(Rect2(center+Vector2(14.25*side-1.75,-11)*scale,Vector2(3.5,22)*scale),Color("226287b8"))
  for z in [-9.7,0.,9.7]:
   for t in 5:
    w.hud.draw_line(center+Vector2(side*(9+t*.75),z-1.2)*scale,center+Vector2(side*(9+t*.75),z+1.2)*scale,COLORS[index],1.)
  w.hud.draw_rect(Rect2(center+Vector2(20.85*side-4.15,-6)*scale,Vector2(8.3,12)*scale),Color("226287b8"))
 for wall in w.walls:
  if wall[0].size.x==9.:continue
  if wings.root.visible and wings.modern:
   var midwall=wall[0].get_center()
   if !wings.known(midwall) or (wall[1] and abs(midwall.x)>=26.):continue
  w.hud.draw_rect(Rect2(center+wall[0].position*scale,wall[0].size*scale),Color("476583de") if wall[1] else COLORS[index])
 for n in w.levels.hazards:
  if n.visible and wings.known(Vector2(n.position.x,n.position.z)):w.hud.draw_arc(center+Vector2(n.position.x,n.position.z)*scale,1.15*scale,0,TAU,16,w.R,2.)
 for a in w.actors:
  if a.hp<=0 or a.role=="player":continue
  if !wings.known(a.p):continue
  w.hud.draw_circle(center+a.p*scale,6 if a.role=="boss" else 3.6,w.R)
 if w.state=="map":return
 w.label(center+Vector2(0,90),w.levels.title(w),17,w.sector.COLORS[w.sector.kind] if w.sector.kind>=0 else COLORS[index])
 var boss=w.actors[15]
 if boss.hp>0 and w.readout.bars:
  w.hud.draw_rect(Rect2(mid.x-170,w.size.y-65,340,39),w.D)
  w.hud.draw_rect(Rect2(mid.x-170,w.size.y-32,340.*boss.hp/boss_hp,6),w.R)
  var duel=w.encounter
  var headline=duel.SKILLS[duel.kind] if duel.warning>0. else boss_name
  w.label(Vector2(mid.x,w.size.y-49),headline+"   •   FASE %d   •   %d"%[duel.phase(w),boss.hp],16,duel.COLORS[duel.kind])
  for j in [1,2]:
   w.hud.draw_rect(Rect2(mid.x-171+340.*j/3.,w.size.y-32,2,6),w.D)

# Choose the protected side of an unoccupied barricade.
func shelter(w,a,p):
 var best=INF
 var spot=a.p
 a.cover_id=-1
 for k in w.walls.size():
  var wall=w.walls[k]
  if wall[1]:continue
  var r=wall[0]
  var axis=Vector2.DOWN if r.size.x>r.size.y else Vector2.RIGHT
  var delta=(r.get_center()-p).dot(axis)
  if absf(delta)<1.5:continue
  var dest=r.get_center()+axis*signf(delta)*1.42
  var cost=a.p.distance_to(dest)+absf(dest.distance_to(p)-8.)*.5
  if abs(a.p.x)>26. and a.p.distance_to(dest)>10.:continue
  if cost>=best or w.blocked(dest,p,true):continue
  var taken=false
  for b in w.actors:
   if b.hp>0 and b.cover_id==k:taken=true
  if !taken:
   best=cost
   spot=dest
   a.cover_id=k
 return spot

func decide(w,a,j,p):
 var delta=p-a.p
 var dist=delta.length()
 if dist>22. and abs(a.p.x)>26.:
  a.v=Vector2.ZERO
  return
 var unit=delta.normalized()
 var dest=p
 var pace=3.2
 var raised=false
 var blocked=w.blocked(a.p,p,false)
 var cycle=fposmod(elapsed,4.6)
 var assault=cycle>=2.6
 var role=a.role
 if role=="boss" and w.encounter.warning>0.:
  a.v=Vector2.ZERO
  a.mode="cast"
  a.n.rotation.y=lerp_angle(a.n.rotation.y,-(w.encounter.origin-a.p).angle(),.42)
  return
 a.mode="advance"
 if role=="guard" or role=="sniper":
  if w.frame%15==j%15 or a.cover_id<0:
   a.shelter=shelter(w,a,p)
  if a.cover_id>=0:
   dest=a.shelter
   a.mode="cover"
   if a.p.distance_to(dest)<.63:
    dest=a.p
    if !assault and cycle<1.8:
     a.mode="hide"
    else:
     a.mode="peek"
     raised=true
  elif !blocked and dist<10.:dest=a.p
 elif role in ["left","right"]:
  pace=4.6
  if !assault:
   var side=1. if role=="left" else -1.
   dest=(p+w.aim.orthogonal()*side*(6.+j%3)-w.aim*2.).clamp(-w.limit,w.limit)
   a.mode="flank"
  elif !blocked and dist<4.:dest=a.p
 elif role=="smelter":
  pace=2.45
  if !blocked and dist<4.5:dest=a.p
 elif role=="warden":
  raised=true
  pace=2.9
  if !w.blocked(a.p,p,true) and dist<12.:dest=a.p
 elif role=="stalker":
  pace=6.6 if cycle<1.4 else 3.8
  if !blocked and dist<2.4:dest=a.p
 elif role=="heavy":
  pace=2.15
  if !blocked and dist<6.:dest=a.p
 else:
  pace=[2.6,4.15,3.35][w.encounter.kind]+.42*(w.encounter.phase(w)-1)
  raised=true
  if !w.blocked(a.p,p,true) and dist<7.:
   dest=a.p
   if w.encounter.kind==1:
    dest=(a.p+unit.orthogonal()*(3. if cycle<2.3 else -3.)).clamp(-w.limit,w.limit)
   elif w.encounter.kind==2 and dist>3. and cycle<1.2:
    dest=p
    pace*=1.48
  if w.encounter.kind==0:pace*=.82+.3*absf(cos(a.motion.phase))
 if role!="boss":
  match w.sector.kind:
   0:pace*=.92+.18*absf(cos(a.motion.phase))
   1:pace*=1.25 if cycle<1.15 else .94
   2:pace*=1.32 if assault else .89
  if a.elite and a.hp*2<=a.max_hp:pace*=1.18
 var hiding=a.mode=="hide"
 a.motion.duck_target=1. if hiding else 0.
 a.motion.lift_target=1. if raised else 0.
 a.n.rotation.y=lerp_angle(a.n.rotation.y,-delta.angle(),.55)
 var waypoint=w.street_cell(dest)
 if !w.streets.is_in_boundsv(waypoint) or w.streets.is_point_solid(waypoint):dest=p
 # Stagger path queries across 15 physics ticks.
 if a.p.distance_to(dest)<.32:
  a.v=Vector2.ZERO
 else:
  if w.frame%15==j%15 or a.goal.distance_to(a.p)<.26:
   var path=w.streets.get_point_path(w.street_cell(a.p),w.street_cell(dest))
   a.goal=path[1] if path.size()>1 else dest
  a.v=a.p.direction_to(a.goal)*pace
 for other in w.actors:
  if other.hp<=0 or other.n==a.n:continue
  var gap=a.p-other.p
  if gap.length_squared()<1.25:a.v+=gap.normalized()*1.9
 var reach=REACH.get(role,14.)
 if hiding or a.wait>0. or dist>reach:return
 if w.blocked(a.p,p,raised):return
 if !assault and role in ["left","right"] and dist>4.:return
 # Shared attack window, with small offsets inside each squad.
 var spread=0
 var velocity=10.
 a.wait=1.85+j%3*.14
 match role:
  "smelter":
   spread=2
   velocity=8.
   a.wait=3.1
  "warden":
   velocity=20.
   a.wait=2.9
  "stalker":
   velocity=8.5
   a.wait=1.05
  "boss":
   var phase=w.encounter.phase(w)
   spread=[2,0,1][w.encounter.kind]+phase-1
   velocity=[11.,16.,8.][w.encounter.kind]+phase
   a.wait=[1.85,1.45,1.7][w.encounter.kind]-.24*phase
  "heavy":
   spread=1
   a.wait=2.8
  "sniper":
   velocity=19.
   a.wait=2.55
  "left","right":
   a.wait=1.32
 if role!="boss":
  match w.sector.kind:
   0:
    if role=="guard" and a.motion.shots%2==1:spread=1
   1:
    velocity*=1.19
    unit=(delta+w.axis[0]*minf(5.,w.speed)*dist/velocity).normalized()
   2:
    velocity*=.85
    if role=="stalker" or (dist<6. and role=="right"):spread=1
  if a.elite and a.hp*2<=a.max_hp:
   a.wait*=.78
   if role=="warden":spread=1
 a.n.rotation.y=-unit.angle()
 a.motion.fired(a)
 w.impacts.muzzle(a.parts[3].to_global(Vector3(1.96,1.19,.35)),w.xyz(unit),false)
 w.mixer.enemy(dist)
 for k in range(-spread,spread+1):
  var shot_dir=unit.rotated(k*(.095 if role=="warden" else .20))
  if role=="boss" and boss_name=="ESPECTRO":
   var lead=(delta+w.axis[0]*minf(6.,w.speed)*dist/velocity).normalized()
   shot_dir=lead.rotated(k*.13)
  var projectile=w.fx("shot",a.p,shot_dir*velocity,3.,Vector3.ONE*(.47 if role=="boss" else .32),1.35 if raised else .8)
  projectile.mesh=w.squad.bolts[w.sector.kind]

# Recessed service levels and power conduits stay outside the walkable floor.
func industrial(k,c):
 for side in [-1,1]:
  k.part(0,-4.,side*12.,35.,8.,1.,k.BLACK)
  k.part(side*17.,-4.,0.,1.,8.,24.,k.BLACK)
  for tier in 3:
   var y=-3.-tier*4.
   k.part(0,y,side*(14+tier),52,.46,.46,k.STEEL,1,1)
   k.part(side*(19+tier),y,0,.5,.5,42,k.STEEL,1,2)
   for j in range(-4,5):
    k.part(j*5,y+.23,side*(14+tier),1.8,.09,.11,c)
  for j in range(-6,7):
   var z=side*(19+abs(j)%3*2)
   var h=-1.-abs(j*7)%9
   k.part(j*4,h-8,z,3.7,16,4,k.BLACK)
   for level in 4:
    k.part(j*4,h-level*1.6,z-side*2.02,2.94,.23,.16,c if (j+level)%3 else k.STEEL)
   k.part(j*4,h+.05,z,2.4,.16,2.1,k.STEEL)
   for s in [-1,1]:
    k.part(j*4+s*.71,h+.21,z,1,.22,1.7,k.BLACK)
    k.part(j*4+s*.71,h+.35,z,.66,.11,1.2,c if (j+s)%4==0 else k.STEEL)
   k.part(j*4+1.45,h+1.21,z,.08,2.75,.08,k.EDGE)
   k.part(j*4+1.45,h+2.63,z,.12,.13,.12,k.PINK)
   k.part(j*5,-11,side*27,4.35,9,6,k.BLACK)
   for l in 4:k.part(j*5,-7-l*1.3,side*24,3.42,.28,.12,k.ICE if j%2 else k.PINK)
  for j in range(-3,4):
   k.part(side*23,-8,j*5,4,13,4.5,k.BLACK)
   k.part(side*23,-1.45,j*5,2.8,.1,3.,k.STEEL)
   k.part(side*21.,-3,j*5,.18,.21,3.7,c)
  for j in range(-4,5):
   k.part(j*4,1.1,side*12,.34,2.2,.93,k.BLACK)
   k.part(j*4,2.22,side*12,.24,.1,.74,c)
  for j in range(-18,19):
   k.part(j*.92,3.5+.005*j*j,side*12.7,.96,.067,.065,k.BLACK)
   k.part(side*17.9,3.2+.004*j*j,j*.69,.074,.075,.72,k.BLACK)
  k.part(6*side,.31,0,.88,.62,.88,k.BLACK,1)
  k.part(6*side,.65,0,.76,.08,.76,k.STEEL,1)
  k.part(6*side,.7,0,.53,.09,.53,k.BLACK,1)

var vents=[]
var shuttle
func atmosphere(w,k):
 for i in rooms.size():
  var mat=ShaderMaterial.new()
  mat.shader=preload("res://vapor.gdshader")
  mat.set_shader_parameter("grain",w.lighting.surface_map)
  mat.set_shader_parameter("tint",Color("879da6"))
  for side in [-1,1]:
   var steam=MeshInstance3D.new()
   steam.mesh=QuadMesh.new()
   steam.mesh.size=Vector2(1.45,2.1)
   steam.material_override=mat
   steam.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
   rooms[i].node.add_child(steam)
   steam.position=Vector3(side*6,1.69,0)
   vents.append(steam)
 k.part(0,0,0,4,.82,1.6,k.STEEL)
 k.part(.4,.56,0,2.3,.46,1.44,k.BLACK)
 for side in [-1,1]:
  k.part(-1.1,0,side*.92,2,.7,.54,k.BLACK,1,1)
  k.part(-2.23,0,side*.92,.61,.45,.45,k.ICE,1,1)
 shuttle=k.finish(w,"courier")
 shuttle.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
 shuttle.hide()

func scenery(w):
 shuttle.visible=index>=0 and !w.eco
 if shuttle.visible:shuttle.position=Vector3(wrapf(elapsed*8.,-29.,29.),-2.,-15.4)
 for vent in vents:vent.visible=!w.eco
