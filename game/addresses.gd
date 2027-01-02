extends RefCounted
# Anchors are the walkable landings, not the building centres.
const NORTH=-32.5
const FLAT=Vector2(-27.,NORTH)
const VEKTOR=Vector2(27.,NORTH)
const FRONT=.95
const LOT=Vector2(8.,6.)
const OLD=[Vector2(3.32,-5.24),Vector2(16.,-5.24)]

func relocate(p,previous):
	for i in 2:
		var landing=landings[i]
		if p.distance_to(previous[i])<.65 and previous[i]!=landing:return landing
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

var landings=[]
var seats=[]
func build(w,k):
	var street=w.get_node("Distrito07/RuaNorte")
	for title in ["HAB412","Vektor"]:
		var frame=street.get_node(title)
		gates.append(frame)
		k.metropolis.bind_scene(frame,k.material)
		var at=street.get_parent().transform*street.transform*frame.position
		var p=Vector2(at.x,at.z)
		landings.append(p+Vector2(0,FRONT))
		for side in 2:leaves.append(frame.get_node("Fachada"+title+"Porta"+str(side)))
		w.obstacle(p-Vector2(0,LOT.y*.5),LOT,true)
	w.net.FLAT=landings[0]
	w.net.PORT=landings[1]
	w.shift.destinations={w.shift.STREET:landings[1],w.shift.Case.RETURN_HOME:landings[0]}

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
		var center=landings[i]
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
		var delta=p-landings[i]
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
