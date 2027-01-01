extends Skeleton3D
# Bones are local to the existing torso and foot carriers. The carriers keep
# root motion, terrain elevation, weapon sockets and collision independent.
const NAMES=["hips","spine","head","arm_L","forearm_L","hand_L","arm_R","forearm_R","hand_R","thigh_L","calf_L","foot_L","thigh_R","calf_R","foot_R"]
const PARENTS=[-1,0,1,1,3,4,1,6,7,0,9,10,0,12,13]
const ID=Transform3D.IDENTITY
var rest=[Vector3.ZERO,Vector3(0,1.,0),Vector3(.04,1.56,0)]
var binding=Skin.new()
var civilian=false

func _init(npc=false,large=false):
 civilian=npc
 name="Skeleton3D"
 if npc:rest[2].y=1.48
 for s in [-1,1]:
  if npc:
   rest.append_array([Vector3(.01,1.31,.29*s),Vector3(-.055,1.034,.38*s),Vector3(.11,.808,.405*s)])
  else:
   rest.append_array([Vector3(0,1.386,.345*s),Vector3(.203 if s<0 else .046,1.092,.438*s),Vector3(.797,1.227,.159) if s<0 else Vector3(.455,1.205,.277)])
 for s in [-1,1]:
  var z=s*(.148 if npc else .113/(.688 if large else .612))
  rest.append_array([Vector3(0,.81 if npc else .866,z),Vector3(.061,.462 if npc else .5,z),Vector3(0,.152,z)])
 for i in NAMES.size():
  add_bone(NAMES[i])
  var parent=PARENTS[i]
  if parent>=0:set_bone_parent(i,parent)
  set_bone_rest(i,Transform3D(Basis.IDENTITY,rest[i]-rest[parent] if parent>=0 else rest[i]))
  binding.add_bind(i,Transform3D(Basis.IDENTITY,-rest[i]))
 reset_bone_poses()

func attach(node):
 node.skin=binding
 node.skeleton=node.get_path_to(self)

# Specify a rigid transform at each joint, then convert to parent space.
# Only rotations and translations are blended, never non-uniform scale.
func joint(i,rotation,origin,parent=ID):
 var pose=Transform3D(rotation,origin)
 set_bone_pose(i,parent.inverse()*pose)
 return pose

func link(i,a,b,parent=ID):
 var from=(rest[i+1]-rest[i]).normalized()
 var to=(b-a).normalized()
 return joint(i,Basis(Quaternion(from,to)),a,parent)

func step(i,hip,knee,ankle,rotation):
 var leg=9+(i-1)*3
 var upper=link(leg,hip,knee)
 var lower=link(leg+1,knee,ankle,upper)
 joint(leg+2,rotation,ankle,lower)

func aim(left,right,m):
 var chest=joint(1,Basis(Vector3.BACK,.009*sin(m.breath)-m.kick*.016),rest[1])
 var pitch=.074*m.raised-.148*sin(PI*m.reload_progress)-.046*m.kick+.009*sin(m.breath)
 joint(2,Basis.from_euler(Vector3(0,-.092*m.stride.y,pitch)),rest[2],chest)
 for side in 2:
  var arm=3+side*3
  var delta=left if !side else right
  var shoulder=rest[arm]
  var wrist=rest[arm+2]+delta
  var elbow=rest[arm+1]+delta*.43+Vector3(-.026*m.kick,-.042*m.duck,.045*m.sight*(side*2-1))
  var upper=link(arm,shoulder,elbow,chest)
  var lower=link(arm+1,elbow,wrist,upper)
  joint(arm+2,Basis(Vector3.BACK,pitch*.4),wrist,lower)

func stroll(swing,phase,weight):
 var chest=joint(1,Basis(Vector3.UP,swing*.13),rest[1])
 joint(2,Basis.from_euler(Vector3(.026*swing,.088*sin(phase*.32),.035*weight)),rest[2],chest)
 for index in 2:
  var s=index*2-1
  var arm=3+index*3
  var upper=joint(arm,Basis(Vector3.BACK,swing*s),rest[arm],chest)
  set_bone_pose_rotation(arm+1,Quaternion(Vector3.BACK,.39*absf(swing)+.05*weight))
  set_bone_pose_rotation(9+index*3,Quaternion(Vector3.BACK,swing*s*.86))
  var lift=maxf(0.,-cos(phase)*s)*weight
  set_bone_pose_rotation(10+index*3,Quaternion(Vector3.BACK,-.51*lift))
  set_bone_pose_rotation(11+index*3,Quaternion(Vector3.BACK,.26*lift))

func relax(t):
 set_bone_pose_rotation(2,Quaternion(Vector3.BACK,-.36*t))
 for i in 2:
  set_bone_pose_rotation(3+i*3,Quaternion(Vector3.RIGHT,(i*2-1)*.5*t))
  set_bone_pose_rotation(4+i*3,Quaternion(Vector3.BACK,-.58*t))

# Blend a civilian into the seat. Opposing calf rotation keeps shoes level.
func console_pose(sit,t,working=false):
 reset_bone_poses()
 var bend=sin(PI*sit)
 var reach=1. if working else sit
 var pitch=(-.16 if working else .12*sit)-.33*bend+.014*sin(t*3.)
 set_bone_pose_position(0,Vector3(0,-.205*sit,0))
 set_bone_pose_rotation(1,Quaternion(Vector3.BACK,pitch))
 set_bone_pose_rotation(2,Quaternion(Vector3.UP,.18*sin(t*1.5) if working else 0.)*Quaternion(Vector3.BACK,-.16*reach+.05*sin(t*4.)))
 for side in 2:
  var leg=9+3*side
  var arm=3+3*side
  var tap=sin(t*13.+side*2.) if working else 0.
  set_bone_pose_rotation(leg,Quaternion(Vector3.BACK,1.23*sit))
  set_bone_pose_rotation(leg+1,Quaternion(Vector3.BACK,-1.12*sit))
  set_bone_pose_rotation(leg+2,Quaternion(Vector3.BACK,-.11*sit))
  var upper=(.85 if working else .54)*reach-pitch+.035*tap
  set_bone_pose_rotation(arm,Quaternion(Vector3.BACK,upper))
  set_bone_pose_rotation(arm+1,Quaternion(Vector3.BACK,(.94 if working else .85)*reach-upper-pitch+.055*tap))
  set_bone_pose_rotation(arm+2,Quaternion(Vector3.BACK,-.18*reach+.13*tap))
