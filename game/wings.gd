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
 for side in [-1,1]:
  k.part(side*56,-7.,0,60,.5,74,k.BLACK)
  for i in 12:
   var x=side*(28+i*5)
   k.part(x,-6.5,0,1.1,.7,74,k.STEEL)
   for j in 12:
    k.part(x,-6.12,j*6-33,.14,.08,2.,k.GOLD if i%3 else k.ICE)
 var pit=k.finish(root,"service_deck")
 pit.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
 k.part(0,-2.,0,13.98,3.96,13.98,k.BLACK)
 for i in 7:
  for j in 7:k.part(i*2-6,-.05,j*2-6,1.97,.1,1.97,k.STEEL)
 for s in [-1,1]:
  for j in 7:
   k.part(s*1.72,.012,j*2-6,.08,.024,1.5,k.GOLD)
   k.part(j*2-6,.014,s*1.72,1.5,.024,.08,k.GOLD)
 batch(k,"deck",18)
 for length in [5,14]:
  k.part(0,.79,0,length,1.6,.52,k.BLACK)
  k.part(0,1.6,0,length,.08,.58,k.EDGE)
  for j in length:
   var x=j-(length-1)*.5
   k.part(x,.82,0,.94,1.34,.58,k.STEEL)
   k.part(x,1.3,0,.78,.075,.61,k.ICE if length==14 else k.GOLD)
   k.part(x,.4,0,.08,.8,.65,k.BLACK)
  batch(k,str(length),160)
 for tall in [true,false]:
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
 rng.seed=w.gear.world_seed ^ (w.dungeon.expedition*31+w.wave*7919+w.dungeon.index)
 centers.clear()
 for mm in batches.values():mm.visible_instance_count=0
 w.limit=Vector2(68,21)
 w.walls=w.walls.duplicate()
 var grid=AStarGrid2D.new()
 grid.region=Rect2i(-68,-21,137,43)
 grid.diagonal_mode=AStarGrid2D.DIAGONAL_MODE_ONLY_IF_NO_OBSTACLES
 grid.update()
 grid.fill_solid_region(grid.region,true)
 grid.fill_solid_region(Rect2i(-25,-11,51,23),false)
 var west=branch(w,-1,grid)
 var east=branch(w,1,grid)
 for wall in w.walls:
  var r=wall[3]
  var box=Rect2i(Vector2i(r.position.ceil()),Vector2i(r.end.floor()-r.position.ceil())+Vector2i.ONE)
  grid.fill_solid_region(box.intersection(grid.region),true)
 w.streets=grid
 cache_point=west.back() if rng.randf()<.5 else east.back()
 for i in 5:
  spawns.append(west[-1-i])
  spawns.append(east[-1-i])
