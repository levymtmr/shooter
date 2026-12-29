extends RefCounted
var phase=0.
var stride=Vector2.ZERO
var kick=0.
var push=Vector2.ZERO
var fall=-1.
var tilt=0.

func pose(a,delta,dt):
 var player=a.role=="player"
 var local=delta.rotated(a.n.rotation.y)
 var pace=minf(8.,local.length()/dt)
 var running=smoothstep(2.5,5.6,pace)
 phase+=minf(19.,pace*lerpf(4.3,2.8,running))*dt
 stride=stride.lerp(local.normalized()*minf(1.,pace/2.),1.-exp(-20.*dt))
 var weight=stride.length()
 for i in [1,2]:
  var foot=a.parts[i]
  var side=-1 if i==1 else 1
  var swing=sin(phase)*side
  var lift=maxf(0.,cos(phase)*side)*weight
  var travel=stride*swing*(.27+.2*running)
  foot.position=Vector3(travel.x,lift*(.13+.16*running),side*(.172 if player else .25)+travel.y*.52)
  foot.rotation.z=(1. if player else -1.)*swing*.32*stride.x
  foot.rotation.x=(-1. if player else 1.)*swing*.24*stride.y
 var torso=a.parts[0]
 torso.position=Vector3(-kick*.08,abs(sin(phase))*(.055+.06*running)*weight,sin(phase)*weight*.045)
 torso.rotation=Vector3(stride.y*.14,sin(phase)*weight*.1,kick*.08-stride.x*(.08+.09*running))
 var gun=a.parts[3]
 gun.rotation.z=kick*.145
 gun.position=Vector3(-.16*kick,0,0)
 if player:
  gun.scale=Vector3(.76,.69,.69)
  gun.position+=Vector3(.11,.49,.007)
 kick=maxf(0.,kick-dt*8.5)
 push=push.move_toward(Vector2.ZERO,dt*24.)

func collapse(a,dt):
 fall+=dt
 var t=smoothstep(.02,.49,fall)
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
