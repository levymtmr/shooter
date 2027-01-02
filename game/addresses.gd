extends RefCounted
# Anchors are the walkable landings, not the building centres.
const NORTH=-32.5
const FLAT=Vector2(-27.,NORTH)
const VEKTOR=Vector2(27.,NORTH)
const FRONT=.95
const LOT=Vector2(8.,6.)
const OLD=[Vector2(3.32,-5.24),Vector2(16.,-5.24)]

static func relocate(p):
 for i in 2:
  var landing=FLAT if i==0 else VEKTOR
  if p.distance_to(OLD[i])<.65:return landing
  var delta=p-landing
  if absf(delta.x)<LOT.x*.5+.54 and delta.y<-.41 and delta.y>-(FRONT+LOT.y+.54):return landing
 return p
const EXIT=Vector2(3.55,2)
const ENTRY=Vector2(2.12,1.65)
const SEATS=[Vector2(1,-1.45),Vector2(-1.76,-1.45)]
var outside=[0.,0.]
var inside=0.
var returning=-1
var gates=[]
var leaves=[]
var shutters=[]
func sign_at(parent,text,where,tone,height):
 var tag=Label3D.new()
 tag.text=text
 tag.position=where
 tag.modulate=tone
 tag.font_size=64
 tag.pixel_size=height
 tag.outline_size=6
 parent.add_child(tag)
 return tag

func build(w,k):
 for address in [FLAT,VEKTOR]:
  var work=address==VEKTOR
  var color=k.ICE if work else k.GOLD
  var key="vektor" if work else "habitat"
  var frame=Node3D.new()
  w.add_child(frame)
  frame.position=w.xyz(address-Vector2(0,FRONT))
  gates.append(frame)
  # Recess the tower behind the sliding entry and keep the landing unobstructed.
  var tower=k.metropolis.prop(frame,"spire1" if work else "spire0",Vector3(0,0,-3.31),0.,53.)
  tower.scale=Vector3(8.,12. if work else 9.,5.38)/tower.mesh.get_aabb().size
  for side in [-1,1]:
   k.part(2.74*side,.08,-.26,2.49,.16,1.08,k.STEEL,3)
   k.part(2.74*side,.17,.22,2.12,.032,.052,color)
   k.part(3.78*side,1.55,-.39,.17,3.,.21,k.BLACK,3)
   k.part(3.78*side,1.65,-.27,.06,2.4,.05,color)
  var height=5.65 if work else 4.45
  k.part(0,height*.5,-1.78,3.04,height,3.46,k.BLACK,3)
  for side in [-1,1]:
   k.part(side*1.26,1.42,.04,.46,2.87,.4,k.STEEL,3)
   k.part(side*.98,1.38,.21,.064,2.75,.1,color)
   for j in 6:
    k.part(side*1.29,.31+j*.36,.265,.28,.15,.09,k.BLACK,3)
   k.part(side*1.45,2.36,-1.64,.17,4.66,.19,k.EDGE,1)
  k.part(0,.038,.16,2.54,.08,.47,k.STEEL,3)
  k.part(0,.083,.32,1.98,.015,.058,color)
  k.part(0,2.97,.19,3.08,.83,.44,k.STEEL,3)
  k.part(0,2.97,.43,2.96,.67,.08,k.BLACK,3)
  for j in range(2 if work else 1):
   for x in [-.94,0.,.94]:
    k.part(x,3.94+j*1.15,.04,.81,.89,.09,k.STEEL,3)
    for y in 4:k.part(x,3.65+j*1.15+.18*y,.1,.73,.083,.042,color if (y+j)%3==0 else k.BLACK)
  k.part(0,height,-1.58,3.14,.2,3.72,k.STEEL,3)
  for j in 8:k.part(0,height+.12,-.57-.32*j,2.47,.07,.18,k.BLACK,3)
  k.finish(frame,key+"_front")
  sign_at(frame,"VEKTOR" if work else "HAB   412",Vector3(0,2.98,.49),color,.0083)
  for side in [-1,1]:
   if !k.models.has(key+"_leaf"):
    k.part(0,1.35,.065,.94,2.7,.12,k.STEEL,3)
    k.part(0,1.68,.14,.72,.57,.04,k.BLACK,3)
    k.part(0,1.7,.18,.59,.048,.035,color)
    for j in 4:k.part(0,.35+j*.16,.14,.67,.058,.03,k.BLACK)
   var leaf=k.finish(frame,key+"_leaf")
   leaf.position.x=side*.47
   leaves.append(leaf)
  w.obstacle(address-Vector2(0,FRONT+LOT.y*.5),LOT,true)

func arrive(work):
 # Show the open reverse side, then slide shut behind the player.
 returning=int(work)
 outside[returning]=1.
 slide_front(returning)

func slide_front(i):
 var amount=smoothstep(0.,1.,outside[i])
 for j in 2:
  var leaf=leaves[2*i+j]
  # Retract into the post only once the leading edge reaches its pocket.
  leaf.scale.x=1.-.57*smoothstep(.42,1.,amount)
  leaf.position.x=(2*j-1)*(.47*leaf.scale.x+.92*amount)

func update(p,dt):
 for i in 2:
  var center=FLAT if !i else VEKTOR
  var delta=p-center
  var near=absf(delta.x)<1.06 and delta.y>-.58 and delta.y<1.53
  if returning==i and (!near or delta.y<-.08):returning=-1
  var gate=gates[i]
  gate.scale.y=lerpf(gate.scale.y,.11 if delta.y< -1.25 and absf(delta.x-delta.y-3.9)<7.4 else 1.,minf(dt*15.,1.))
  var next=move_toward(outside[i],1. if near and returning!=i else 0.,minf(dt,.05)*3.8)
  if outside[i]!=next:
   outside[i]=next
   slide_front(i)

func entering(p,v):
 if v.y>=-.12 or -v.y<absf(v.x)*.55:return -1
 for i in 2:
  var delta=p-(FLAT if !i else VEKTOR)
  if outside[i]>.9 and absf(delta.x)<.79 and delta.y<=-.10 and delta.y>-.58:return i
 return -1

func animate_inside(pos,dt,enabled):
 var near=enabled and pos.distance_to(EXIT)<1.29
 inside=move_toward(inside,1. if near else 0.,dt*3.8)
 var amount=smoothstep(0.,1.,inside)
 for i in shutters.size():
  var panel=shutters[i]
  panel.position.z=EXIT.y+(-1 if i%2==0 else 1)*(.41+.79*amount)

func exiting(pos,v):
 return inside>.9 and pos.x>=3.48 and absf(pos.y-EXIT.y)<.64 and v.x>.12 and v.x>absf(v.y)*.55

func door(k,root,color,key):
 # A shallow service trench frames the cutaway sides of both interiors.
 k.part(0,-1.48,0,42,.12,42,k.BLACK)
 for i in 3:
  k.part(4.8+i*.32,-.8,0,.21,.21,8.,k.STEEL,1,2)
  k.part(0,-.77,3.8+i*.32,10,.2,.2,k.STEEL,1,1)
 k.part(0,-.72,3.43,9.,1.15,.12,k.BLACK)
 k.part(4.42,-.72,0,.12,1.15,7.,k.BLACK)
 k.finish(root,key+"_trench")
 k.part(0,1.23,0,.12,2.4,.78,k.BLACK,3)
 k.part(-.078,1.18,0,.03,.08,.61,color)
 for side in [-1,1]:
  var panel=k.finish(root,key+"_sliding")
  panel.position=Vector3(4.14,0,2.+side*.41)
  shutters.append(panel)
 for side in [-1,1]:
  k.part(4.12,1.24,2.+side*.91,.26,2.54,.18,k.STEEL,3)
  k.part(3.96,1.22,2.+side*.81,.06,2.36,.055,color)
 k.part(4.12,2.54,2.,.31,.21,2.06,k.BLACK,3)
 k.part(4.12,.05,2.,.72,.1,1.77,k.STEEL,3)
 for j in 3:k.part(3.9+j*.2,.11,2.,.05,.02,1.48,color)
 var tag=sign_at(root,"EXIT  ›",Vector3(4.08,2.85,2),color,.0039)
 tag.billboard=BaseMaterial3D.BILLBOARD_ENABLED
