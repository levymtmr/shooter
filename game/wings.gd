extends RefCounted
# Each branch grows from a lab. Edges form a spanning tree plus optional shortcuts.
const DIR=[Vector2i.RIGHT,Vector2i.DOWN,Vector2i.LEFT,Vector2i.UP]
var root=Node3D.new()
var batches={}
var centers=[]
var spawns=[]
var cache_point=Vector2.ZERO
var rng=RandomNumberGenerator.new()

func batch(k,key,capacity):
 var node=MultiMeshInstance3D.new()
 var mm=MultiMesh.new()
 mm.transform_format=MultiMesh.TRANSFORM_3D
 mm.use_custom_data=key in ["slab","bridge"]
 mm.mesh=k.bake("wing_"+key)
 mm.instance_count=capacity
 mm.visible_instance_count=0
 node.multimesh=mm
 node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
 root.add_child(node)
 batches[key]=mm

func setup(w,k):
 w.add_child(root)
 # Recessed service deck, visible in gaps between chambers.
 if !k.models.has("service_deck"):
  for side in [-1,1]:
   k.part(side*72,-7.,0,92,.5,94,k.BLACK)
   for i in 18:
    var x=side*(28+i*5)
    k.part(x,-6.5,0,1.1,.7,74,k.STEEL)
    for j in 12:
     k.part(x,-6.12,j*6-33,.14,.08,2.,k.GOLD if i%3 else k.ICE)
 var pit=k.finish(root,"service_deck")
 pit.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
 if !k.models.has("wing_deck"):
  k.part(0,-2.,0,13.98,3.96,13.98,k.BLACK)
  for i in 7:
   for j in 7:k.part(i*2-6,-.05,j*2-6,1.97,.1,1.97,k.STEEL)
  for s in [-1,1]:
   for j in 7:
    k.part(s*1.72,.012,j*2-6,.08,.024,1.5,k.GOLD)
    k.part(j*2-6,.014,s*1.72,1.5,.024,.08,k.GOLD)
 batch(k,"deck",18)
 for length in [5,14]:
  if !k.models.has("wing_"+str(length)):
   k.part(0,.79,0,length,1.6,.52,k.BLACK)
   k.part(0,1.6,0,length,.08,.58,k.EDGE)
   for j in length:
    var x=j-(length-1)*.5
    k.part(x,.82,0,.94,1.34,.58,k.STEEL)
    k.part(x,1.3,0,.78,.075,.61,k.ICE if length==14 else k.GOLD)
    k.part(x,.4,0,.08,.8,.65,k.BLACK)
  batch(k,str(length),160)
 for tall in [true,false]:
  if !k.models.has("wing_tower" if tall else "wing_case"):
   var h=2.2 if tall else .9
   k.part(0,h*.5,0,2,h,2,k.BLACK)
   for j in 4:
    k.part(0,h*(j+.5)/4.,0,2.06,h*.19,2.06,k.STEEL)
   for s in [-1,1]:
    k.part(s*.81,h+.04,0,.12,.1,2,k.ICE if tall else k.GOLD)
   if tall:
    k.part(0,h+.2,0,1.45,.39,1.45,k.EDGE,1)
    k.part(0,h+.4,0,1.16,.05,1.16,k.ICE,1)
  batch(k,"tower" if tall else "case",72)
 modules(w,k)

func place(w,key,p,angle=0.):
 var mm=batches[key]
 var i=mm.visible_instance_count
 mm.set_instance_transform(i,Transform3D(Basis(Vector3.UP,angle),w.xyz(p,2.)))
 mm.visible_instance_count=i+1

func bulkhead(w,p,vertical,length):
 place(w,str(length),p,PI*.5 if vertical else 0.)
 w.obstacle(p,Vector2(.65,length) if vertical else Vector2(length,.65),true)

func branch(w,side,grid):
 var first=Vector2i(side,0)
 var cells={first:4 if side==1 else 1}
 var frontier=[first]
 var count=rng.randi_range(6,9)
 while cells.size()<count:
  var a=frontier[rng.randi_range(0,frontier.size()-1)]
  var choices=[]
  for i in 4:
   var b=a+DIR[i]
   if b.x*side in [1,2,3] and abs(b.y)<=1 and !cells.has(b):choices.append(i)
  if choices.is_empty():
   frontier.erase(a)
   continue
  var dir=choices[rng.randi_range(0,choices.size()-1)]
  var next=a+DIR[dir]
  cells[a]|=1<<dir
  cells[next]=1<<((dir+2)%4)
  frontier.append(next)
 if modern:return carve(w,cells,side)
 var points=[]
 for cell in cells:
  var p=Vector2(side*19+cell.x*14,cell.y*14)
  points.append(p)
  centers.append(p)
  grid.fill_solid_region(Rect2i(Vector2i(p)-Vector2i(7,7),Vector2i(15,15)),false)
  place(w,"deck",p,PI*.5*rng.randi_range(0,3))
  for i in 4:
   var neighbor=cell+DIR[i]
   if cells.has(neighbor) and i>=2:continue
   var edge=p+Vector2(DIR[i])*7
   if cells[cell]&(1<<i) or (cells.has(neighbor) and rng.randf()<.27):
    for s in [-1,1]:bulkhead(w,edge+Vector2(DIR[(i+1)%4])*4.5*s,i%2==0,5)
   else:bulkhead(w,edge,i%2==0,14)
  var start=rng.randi_range(0,3)
  for j in rng.randi_range(1,4):
   var corner=(start+j)%4
   var q=p+Vector2(DIR[corner]+DIR[(corner+1)%4])*rng.randf_range(3.1,4.6)
   var tall=rng.randf()<.45
   place(w,"tower" if tall else "case",q)
   w.obstacle(q,Vector2(2.06,2.06),tall)
 return points

func build(w):
 rng.seed=w.layout.seed_for(w)
 centers.clear()
 modern=legacy_wave!=w.wave
 tiles.clear()
 painted=-1
 seen.clear()
 side_seen.clear()
 vaults.clear()
 last_cell=Vector2i(999,999)
 for n in doors+prizes:n.hide()
 for mm in batches.values():mm.visible_instance_count=0
 w.limit=Vector2(106,34) if modern else Vector2(68,21)
 w.walls=w.walls.duplicate()
 var grid=AStarGrid2D.new()
 grid.region=Rect2i(Vector2i(-w.limit),Vector2i(w.limit)*2+Vector2i.ONE)
 grid.diagonal_mode=AStarGrid2D.DIAGONAL_MODE_ONLY_IF_NO_OBSTACLES
 grid.update()
 grid.fill_solid_region(grid.region,true)
 grid.fill_solid_region(Rect2i(-25,-11,51,23),false)
 var west=branch(w,-1,grid)
 var east=branch(w,1,grid)
 if modern:finish_tiles(w,grid)
 for wall in w.walls:
  var r=wall[3]
  var box=Rect2i(Vector2i(r.position.ceil()),Vector2i(r.end.floor()-r.position.ceil())+Vector2i.ONE)
  grid.fill_solid_region(box.intersection(grid.region),true)
 w.streets=grid
 cache_point=west.back() if rng.randf()<.5 else east.back()
 for i in 5:
  spawns.append(west[-1-i])
  spawns.append(east[-1-i])

# Four-metre modules. A six-module pitch leaves space between room silhouettes.
var chart=Image.create(852,276,false,Image.FORMAT_RGBA8)
var chart_texture=ImageTexture.create_from_image(chart)
var painted=-1
var tiles={}
var seen={}
var vaults={}
var last_cell=Vector2i(999,999)
var legacy_wave=-1
var modern=false
var doors=[]
var prizes=[]
var side_seen={}
const SHAPES=[
 ["..#..","..#..","#####","..#..","..#.."],
 [".....",".###.","..#..","..#..","..#.."],
 [".....",".##..",".##..",".####","....."],
 [".....","#####","#####",".....","....."],
 ["..#..",".###.","#####",".###.","..#.."],
 [".....",".###.",".###.",".###.","....."],
 [".....","##.##","#####","##.##","....."]
]

func modules(w,k):
 if !k.models.has("wing_slab"):
  k.part(0,-1.,0,4,1.96,4,k.BLACK)
  for x in [-1,1]:
   for z in [-1,1]:k.part(x,-.04,z,1.97,.08,1.97,k.STEEL)
 batch(k,"slab",512)
 if !k.models.has("wing_bridge"):
  k.part(0,-.5,0,4,.93,4,k.BLACK)
  for j in 10:k.part(0,-.06,j*.4-1.8,3.85,.12,.34,k.STEEL)
  for s in [-1,1]:k.part(1.68*s,.01,0,.1,.02,3.85,k.GOLD)
 batch(k,"bridge",256)
 if !k.models.has("wing_rim"):
  k.part(0,.78,0,4,1.56,.5,k.BLACK)
  for j in 4:
   k.part(j-1.5,.79,0,.94,1.34,.58,k.STEEL)
   k.part(j-1.5,1.24,0,.72,.08,.61,k.ICE)
  k.part(0,1.56,0,4,.08,.62,k.EDGE)
 batch(k,"rim",1000)
 for side in [-1,1]:
  var door=MeshInstance3D.new()
  if !k.models.has("vault_panel"):
   k.part(0,.78,0,4,1.56,.5,k.BLACK)
   for j in 4:
    k.part(j-1.5,.79,0,.94,1.34,.58,k.STEEL)
    k.part(j-1.5,1.24,0,.72,.08,.61,k.ICE if j!=1 else k.GOLD)
   k.part(0,1.56,0,4,.08,.62,k.EDGE)
  door.mesh=k.bake("vault_panel")
  root.add_child(door)
  doors.append(door)
  var prize=MeshInstance3D.new()
  prize.mesh=batches.case.mesh
  root.add_child(prize)
  prizes.append(prize)
  # Keep the vault invisible from the overhead camera until its panel opens.
  for key in ["slab","rim","bridge"]:
   var name=key+str(side)
   var node=MultiMeshInstance3D.new()
   var mm=MultiMesh.new()
   mm.transform_format=MultiMesh.TRANSFORM_3D
   mm.use_custom_data=key in ["slab","bridge"]
   mm.mesh=batches[key].mesh
   mm.instance_count=32
   mm.visible_instance_count=0
   node.multimesh=mm
   node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
   root.add_child(node)
   batches[name]=mm

func mark(cell,kind,side=0):
 tiles[cell]=[kind,side]

func carve(w,cells,side):
 var points=[]
 var extreme=Vector2i.ZERO
 var offset=rng.randi_range(0,SHAPES.size()-1)
 for cell in cells:
  var c=Vector2i(side*3,0)+cell*6
  if abs(c.x)>abs(extreme.x):extreme=c
  var shape=SHAPES[(offset+points.size())%SHAPES.size()]
  var rot=rng.randi_range(0,3)
  var p=Vector2(c)*4
  points.append(p)
  centers.append(p)
  var cover=[]
  for y in 5:
   for x in 5:
    if shape[y][x]!="#":continue
    var q=c+DIR[rot]*(x-2)+DIR[(rot+1)%4]*(y-2)
    mark(q,"slab")
    if q.x!=c.x and q.y!=c.y:cover.append(q)
  if !cover.is_empty():
   var at=Vector2(cover[rng.randi_range(0,cover.size()-1)])*4
   var tall=rng.randf()<.4
   place(w,"tower" if tall else "case",at)
   w.obstacle(at,Vector2(2.06,2.06),tall)
  for i in 4:
   var adj=cell+DIR[i]
   if cells.has(adj) and i>=2:continue
   if cells[cell]&(1<<i) or (cells.has(adj) and rng.randf()<.22):
    for j in range(1,6 if cells.has(adj) else 3):
     var step=c+DIR[i]*j
     if !tiles.has(step):mark(step,"bridge")
 var out=Vector2i(side,0)
 for j in [1,2]:
  if !tiles.has(extreme+out*j):mark(extreme+out*j,"bridge")
 var entry=extreme+out*3
 mark(entry,"bridge",side)
 for x in [4,5]:
  for y in range(-1,2):mark(extreme+out*x+Vector2i(0,y),"slab",side)
 var slot=0 if side<0 else 1
 var panel=Vector2(entry)*4-Vector2(out)*2
 var target=Vector2(extreme+out*5)*4
 doors[slot].position=w.xyz(panel,2.)
 doors[slot].rotation.y=PI*.5
 prizes[slot].position=w.xyz(target,2.)
 vaults[side]={panel=panel,target=target,slot=slot,open=false,taken=false,counts={}}
 return points

func finish_tiles(w,grid):
 var props={}
 for key in ["tower","case"]:
  var batch_data=batches[key]
  for i in batch_data.visible_instance_count:
   var item=batch_data.get_instance_transform(i).origin
   props[Vector2i(Vector2(item.x,item.z)/4)]=true
 # Merge parallel runs for collision and pathfinding. Rendering stays instanced.
 for q in tiles:
  var t=tiles[q]
  var suffix="" if !t[1] else str(t[1])
  var p=Vector2(q)*4
  grid.fill_solid_region(Rect2i(q*4-Vector2i(2,2),Vector2i(5,5)),false)
  place(w,t[0]+suffix,p,PI*.5 if tiles.has(q+Vector2i.RIGHT) else 0.)
  var floor_batch=batches[t[0]+suffix]
  var mask=Color(0.,0.,0.,0.)
  for i in 4:
   var d=DIR[i]
   if !boundary(q,d):continue
   mask[i]=1.
   place(w,"rim"+suffix,p+Vector2(d)*2,PI*.5 if i%2==0 else 0.)
   var axis=DIR[(i+1)%4]
   if boundary(q-axis,d):continue
   var n=1
   while boundary(q+axis*n,d):n+=1
   var mid=p+Vector2(d)*2+Vector2(axis)*(n-1)*2
   w.obstacle(mid,Vector2(.62,n*4) if i%2==0 else Vector2(n*4,.62),true)
  if props.has(q):mask.r+=2.
  floor_batch.set_instance_custom_data(floor_batch.visible_instance_count-1,mask)
 for side in vaults:
  var v=vaults[side]
  for key in ["slab","rim","bridge"]:
   var name=key+str(side)
   v.counts[name]=batches[name].visible_instance_count
  sync(v)
 explore(w,Vector2.ZERO)

func boundary(q,d):
 if !tiles.has(q) or tiles.has(q+d):return false
 return !(q.y==0 and abs(q.x)==7 and abs(q.x+d.x)==6)

func sync(v):
 doors[v.slot].visible=!v.open
 prizes[v.slot].visible=v.open and !v.taken
 for key in v.counts:batches[key].visible_instance_count=v.counts[key] if v.open else 0

func explore(w,p):
 if !root.visible or !modern:return
 for v in vaults.values():
  if !v.open and p.distance_to(v.panel)<2.3:
   v.open=true
   sync(v)
   last_cell=Vector2i(999,999)
   w.mixer.cue("cash",-14.,.8)
  if v.open and !v.taken and p.distance_to(v.target)<1.8:
   v.taken=true
   sync(v)
   w.gear.earn(100)
   w.loot.notice="ÁREA SECRETA  +100 CR"
   w.loot.time=2.
   w.mixer.cue("cash",-12.,1.2)
 var cell=Vector2i((p/4.).round())
 if cell==last_cell:return
 last_cell=cell
 if abs(p.x)>=6:side_seen[signi(cell.x)]=true
 if abs(p.x)<20:return
 if abs(cell.x)<7:cell=Vector2i(signi(cell.x)*7,0)
 var frontier={cell:true}
 var visited={}
 for depth in 4:
  var next={}
  for q in frontier:
   if visited.has(q) or !tiles.has(q):continue
   var side=tiles[q][1]
   if side and !vaults[side].open:continue
   visited[q]=true
   seen[q]=true
   for d in DIR:next[q+d]=true
  frontier=next

func known(p):
 if !root.visible or !modern or abs(p.x)<12.:return true
 if abs(p.x)<26.:return side_seen.has(signi(p.x))
 return seen.has(Vector2i((p/4.).round()))

func paint(w,center,scale):
 if !modern:
  for pt in centers:w.hud.draw_rect(Rect2(center+(pt-Vector2(7,7))*scale,Vector2(14,14)*scale),Color("153953"))
  return
 if painted!=seen.size():
  painted=seen.size()
  chart.fill(Color.TRANSPARENT)
  for q in seen:
   var a=Vector2i(426,138)+q*16
   var t=tiles[q]
   var col=Color("895b22") if t[1] else (Color("347280") if t[0]=="bridge" else Color("19485c"))
   chart.fill_rect(Rect2i(a-Vector2i(8,8),Vector2i(16,16)),col)
   for d in DIR:
    if boundary(q,d):
     var half=Vector2i(1,8) if d.x else Vector2i(8,1)
     chart.fill_rect(Rect2i(a+d*7-half,half*2),Color("74c6d6"))
  chart_texture.update(chart)
 var extent=Vector2(106.5,34.5)*scale
 w.hud.draw_texture_rect(chart_texture,Rect2(center-extent,extent*2),false)
 for v in vaults.values():
  if v.open and !v.taken and known(v.target):w.hud.draw_circle(center+v.target*scale,4.,w.Y)

func snapshot():
 var flags={}
 for side in vaults:flags[side]=[vaults[side].open,vaults[side].taken]
 return {seen=seen,sides=side_seen,flags=flags,legacy=legacy_wave}

func restore(data):
 if !root.visible or !modern or data.is_empty():return
 seen=data.seen
 side_seen=data.sides
 for side in data.flags:
  var v=vaults[side]
  v.open=data.flags[side][0]
  v.taken=data.flags[side][1]
  sync(v)
