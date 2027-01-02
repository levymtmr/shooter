extends RefCounted
# Scale visual carriers only. Their children include gloves, weapons and armor.
const FRAME=Vector3(.73,1.,.612)
const LEG=Vector3(.78,1.,.71)
const HIP=.113
static func fit(parts,large=false):
	parts[0].scale=Vector3(.78,1.,.688) if large else FRAME
	for i in [1,2]:parts[i].scale=LEG

var phase=0.
var stride=Vector2.ZERO
var kick=0.
var push=Vector2.ZERO
var fall=-1.
var tilt=0.

# Per-weapon pitch, kick recovery, reload cant and reload pitch.
const HANDLING=[
	[.105,10.,.62,.32],[.073,14.,-.58,.18],[.132,7.,.76,.49],
	[.155,6.,-.71,.31],[.071,11.,.68,-.17],[.128,5.,.54,.21],[.093,4.8,-.49,.54]]
const GRIP=Vector3(.455,1.205,.277)
const SUPPORT=Vector3(.797,1.227,.159)
const STOCK=Vector3(.11,.49,.007)
const SIZE=Vector3(.76,.69,.69)
var contact=Vector3.ZERO
var weapon=0
var aim_target=0.
var lift_target=0.
var duck_target=0.
var sight=0.
var raised=0.
var duck=0.
var breath=0.
var reload_progress=0.
var recovery=0.
var duration=1.
var shots=0
var spectral=false
var brace=0.
var barrel=0.
var rock=0.
var layers=[[],[],[]]

func bind(outfit):
	for group in layers:group.clear()
	for i in [1,2,3,4,6]:
		for variant in outfit.pieces[i]:
			if !variant[0].visible:continue
			for j in variant.size():layers[j+1 if i in [2,3] else 0].append(variant[j])

func bend(node,index,one,two):
	if node.mesh and node.material_override:
		node.set_instance_shader_parameter(&"limb_a",one)
		node.set_instance_shader_parameter(&"limb_b",two)
	for layer in layers[index]:
		layer.set_instance_shader_parameter(&"limb_a",one)
		layer.set_instance_shader_parameter(&"limb_b",two)

func fired(a):
	shots+=1
	kick=1.32 if a.role in ["heavy","boss","sniper"] else 1.
	# Fit a reload inside the existing AI attack window, preserving combat balance.
	if shots% (2 if a.role in ["boss","sniper"] else 4)==0:
		duration=a.wait*.71
		recovery=duration+.12

func pose(a,delta,dt):
	var player=a.role=="player"
	var boss=a.role=="boss"
	var heavy=a.role=="heavy" or (boss and !spectral)
	if !player:
		recovery=maxf(0.,recovery-dt)
		reload_progress=clampf(1.-recovery/duration,0.,1.) if recovery>0. else 0.
		aim_target=0. if a.mode=="hide" or a.stun>0. else (1. if a.wait<.57 else .59)
	var ease=1.-exp(-14.*dt)
	sight=lerpf(sight,aim_target,ease)
	raised=lerpf(raised,lift_target,ease)
	duck=lerpf(duck,duck_target,ease)
	breath+=dt*(1.91 if heavy else 2.69)
	var local=delta.rotated(a.n.rotation.y)/maxf(.8,a.n.scale.x)
	var pace=minf(8.,local.length()/dt)
	var running=smoothstep(2.35,5.5,pace)
	phase=fposmod(phase+minf(17.,pace*lerpf(4.81,2.58,running))*dt,TAU)
	stride=stride.lerp(local.normalized()*minf(1.,pace/1.65),1.-exp(-19.*dt))
	var weight=stride.length()
	var sway=sin(phase)*weight
	var bob=sin(phase)*sway
	var float_step=.038*sin(breath*1.72) if spectral else (-.035*bob if heavy else 0.)
	var height=.011*sin(breath)+float_step-.31*duck-(.046+.049*running)*bob-.028*running
	var lean=stride.x*(.081+.099*running)*(1.-.58*sight)+.15*duck
	if !player:
		height+=brace
		lean+=rock
	var torso=a.parts[0]
	torso.rotation=Vector3(stride.y*.094+.03*sway,sway*(.127-.107*sight),kick*.048-lean)
	var hip=Vector3(-.067*duck,height,(.064 if heavy else .039)*sway)
	torso.position=hip+Vector3.UP*.855-torso.basis*(Vector3.UP*.855)
	for i in [1,2]:
		var foot=a.parts[i]
		var side=-1 if i==1 else 1
		var swing=-sin(phase)*side
		var lift=maxf(0.,-cos(phase)*side)*weight
		var travel=stride*swing*(.276+.133*running)
		var step_height=lift*(.12+.143*running)
		foot.position=Vector3(travel.x-side*(.051+.073*sight)*(1.-weight),step_height,side*((.156 if heavy else HIP)+.061*duck)+travel.y*.68)
		foot.rotation.z=-.33*lift*maxf(0.,stride.x)
		foot.rotation.y=-side*.092
		# Solve a two-link leg in the foot's frame, using the hip and ankle as endpoints.
		var ankle=Vector3(0,.152,0)
		var top=foot.basis.inverse()*(hip+Vector3(0,.866,HIP*side)-foot.position)
		var axis=top-ankle
		var pole=Vector3(1,0,side*.18).slide(axis.normalized()).normalized()
		var knee=(ankle+top)*.5+pole*sqrt(maxf(.002,.135-axis.length_squared()*.25))
		# Convert the solved foot coordinates back into the full-body skin.
		var relative=torso.transform.affine_inverse()*foot.transform
		a.bones.step(i,relative*top,relative*knee,relative*ankle,relative.basis.orthonormalized())
		bend(foot,i,Vector4(top.x,top.y-.866,top.z,0.),Vector4(knee.x-.061,knee.y-.5,knee.z,0.))
	var handling=HANDLING[weapon]
	var t=reload_progress
	var load_pose=smoothstep(.025,.24,t)*(1.-smoothstep(.73,.99,t)) if t>0. else 0.
	var rack=sin(PI*smoothstep(.68,.94,t)) if t>.68 else 0.
	var feed=sin(PI*smoothstep(.19,.74,t)) if t>.19 else 0.
	if weapon==3:feed=absf(sin(3.*PI*smoothstep(.16,.79,t)))
	var gun=a.parts[3]
	var pitch=barrel+handling[0]*kick+handling[3]*load_pose+.055*rack
	pitch+=raised*.064-(1.-sight)*(.061+.166*running)+lean*.59
	var rotation=Basis.from_euler(Vector3(handling[2]*load_pose,.24*load_pose-torso.rotation.y*sight,pitch))
	var offset=Vector3(-.082*kick-.066*load_pose,.117*sight+.14*raised+.061*load_pose-.069*running*(1.-sight),-.078*sight)
	gun.transform=Transform3D(rotation*Basis.from_scale(SIZE),GRIP+offset+rotation*(STOCK-GRIP))
	var hand=offset+rotation*(SUPPORT-GRIP)-(SUPPORT-GRIP)
	var reach=Vector3(-.125,-.242,.055)*feed
	match weapon:
		1:reach=Vector3(-.13,.126,-.117)*feed
		2:reach=Vector3(-.19,-.156,-.191)*feed
		3:reach=Vector3(-.066,-.123,.081)*feed-Vector3.RIGHT*.163*rack
		4:reach=Vector3(-.096,-.232,.207)*feed
		5:reach+=Vector3(-.186,.083,.14)*rack
		6:reach=Vector3(-.227,.187,-.154)*feed
	hand+=reach
	if !player:
		a.spare.visible=t>.16 and t<.8
		if t>0.:
			a.spare.position=Vector3(.83,.976-.34*feed,.35)
			contact=a.spare.position+Vector3(0,0,-.085)
	if t>.068 and t<.895:
		var hold=smoothstep(.068,.23,t)*(1.-smoothstep(.73,.895,t))
		hand=hand.lerp(gun.transform*contact-SUPPORT,hold)
	a.bones.aim(hand,offset,self)
	bend(torso,0,Vector4(hand.x,hand.y,hand.z,0),Vector4(offset.x,offset.y,offset.z,0))
	kick=maxf(0.,kick-dt*handling[1])
	push=push.move_toward(Vector2.ZERO,dt*24.)

func collapse(a,dt):
	fall+=dt
	if a.has("spare"):a.spare.hide()
	var t=smoothstep(.02,.49,fall)
	a.bones.relax(t)
	var bounce=maxf(0.,sin((fall-.49)*26.))*.09 if fall>.49 and fall<.62 else 0.
	var body=a.parts[0]
	body.rotation=Vector3(tilt*t,0.,1.47*t-bounce)
	body.position=Vector3(0.,.32*t-.29*sin(PI*t),0.)
	for i in [1,2]:
		var foot=a.parts[i]
		foot.rotation.z=-1.39*t
		foot.position=Vector3(.19*t,.12*t,(.26+.15*t)*(-1 if i==1 else 1))
	a.parts[3].rotation.y=tilt*t
	if fall>1.6:a.n.hide()
