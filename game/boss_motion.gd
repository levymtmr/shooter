extends RefCounted

# Joint meshes are authored in torso coordinates. Rotate about their mount,
# leaving the collision shape and navigation position on the ground.
var joints=[[],[],[]]
var stages=[[],[],[]]
var bolts=[]
var auxiliary=[[],[],[]]
var rims=[]
var kind=-1
var stage=1
var progress=1.
var recoil=0.
var wind=0.
var dying_pose=Transform3D.IDENTITY
const SPARKS=[Color(4.,1.2,.1),Color(.3,3.,4.),Color(1.3,4.,.16)]

func joint(w,k,t,side,pivot):
 var n=k.finish(w.actors[15].parts[0],"link%d_%d"%[t,side])
 n.material_override=k.suit
 joints[t].append({node=n,side=side,pivot=pivot})

func setup(w,k):
 for t in 3:
  var led=[k.GOLD,k.ICE,Color("95ff45")][t]
  for layer in 2:
   match t:
    0:
     for s in [-1,1]:
      for j in 4:
       var p=Vector3(-.53,1.03+j*.21,s*(.39+.48*layer))
       k.pilot.pad(p,Vector3(.47,.14,.39),Color("a44922"),Basis(Vector3.BACK,-.35))
       k.pilot.sleeve(p+Vector3(.14,0,0),p+Vector3(.39,.06,0),.086,.053,led)
      if layer:
       k.pilot.sleeve(Vector3(-.46,1.58,.51*s),Vector3(-.72,2.52,.93*s),.21,.12,k.STEEL)
       k.pilot.sleeve(Vector3(-.72,2.5,.93*s),Vector3(-.76,2.7,1.01*s),.13,.06,led)
    1:
     for j in 16:
      var v=Vector2.from_angle(j*TAU/16.)*(.94+layer*.31)
      var pt=Vector3(-.66,v.x,v.y)
      k.pilot.pad(pt,Vector3(.13,.13,.34),k.ICE if j%2 else k.PINK,Basis(Vector3.RIGHT,j*TAU/16))
      if layer:k.pilot.sleeve(pt,pt+Vector3(0,v.x,v.y)*.36,.095,.004,led)
    2:
     for s in [-1,1]:
      for j in 5:
       var base=Vector3(-.39,1.05+j*.13,.31*s)
       var tip=base+Vector3(-.39-.4*layer,.16*j-.17, (.72+.36*layer)*s)
       k.pilot.sleeve(base,tip,.147,.02,Color("487137"))
       k.pilot.sleeve(tip,tip+(tip-base)*.24,.064,.002,led)
   var n=k.finish(w.actors[15].parts[0],"stage%d_%d"%[t,layer])
   n.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
   stages[t].append(n)
  for j in 28:
   var v=Vector2.from_angle(j*TAU/28)
   k.part(v.x,.08,v.y,.14,.085,.14,led,2)
  var ring=k.finish(w,"rupture"+str(t))
  ring.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
  rims.append(ring)
  k.part(0,0,0,.37,.37,.37,led,2)
  var ball=k.finish(w,"charge"+str(t))
  ball.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
  bolts.append(ball)
  if t!=1:
   for j in 2:
    var tracer=k.finish(w,"charge"+str(t))
    tracer.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
    auxiliary[t].append(tracer)

func reset(t):
 kind=t
 stage=1
 progress=1.
 recoil=0.
 wind=0.
 for i in 3:
  rims[i].hide()
  bolts[i].hide()
  for tracer in auxiliary[i]:tracer.hide()
  for n in stages[i]:n.hide()
  for part in joints[i]:
   part.node.visible=i==kind
   part.node.transform=Transform3D.IDENTITY

func restore(w,a):
 stage=w.encounter.phase(w)
 progress=float(stage)
 prepare(w,a,0.)
 a.motion.pose(a,Vector2.ZERO,1./60.)
 animate(w,a)

func prepare(w,a,dt):
 var duel=w.encounter
 var target=duel.phase(w)
 if target!=stage:
  stage=target
  w.impacts.burst(w.at(a.p,2.2),Vector3.UP,22,SPARKS[kind])
  w.impacts.flash(w.at(a.p,2.6),duel.COLORS[kind],6.)
  w.mixer.cue("reload",-8.,.73+.19*stage)
 progress=move_toward(progress,float(stage),dt*2.4)
 recoil=maxf(0.,recoil-2.65*dt)
 var m=a.motion
 var t=m.breath
 var raise=clampf(1.-duel.warning/(1.6-.15*duel.power),0.,1.)
 wind=smoothstep(0.,.68,raise) if duel.warning>0. else 0.
 if duel.warning>0.:
  a.v=Vector2.ZERO
  m.recovery=0.
 var moving=minf(1.,m.stride.length())
 match kind:
  0:
   m.brace=-.23*wind-.12*recoil-.06*moving*absf(sin(m.phase))
   m.rock=.18*wind-.22*recoil
   m.barrel=.78*wind+.45*recoil
  1:
   m.brace=.07+.067*sin(t*1.9)+.28*wind
   m.rock=-.16*wind+.19*recoil
   m.barrel=.34*wind-.15*recoil
  2:
   m.brace=-.10-.065*sin(t*2.6)-.14*recoil
   m.rock=.18+.08*cos(t*2.6)-.32*wind+.26*recoil
   m.barrel=-.16*wind+.21*recoil

func deploy(a,fall=0.):
 var t=a.motion.breath
 for i in 2:
  var n=stages[kind][i]
  var f=smoothstep(i+1.,i+2.,progress)
  n.visible=f>.01
  if !n.visible:continue
  if kind==1:
   n.position=Vector3(0,1.61,0)
   n.rotation.x=(t*(.6+wind)+fall*6.)*(1 if i else -1)
   n.scale=Vector3.ONE*f*(1.+.18*wind+.67*fall)
  else:
   var pivot=Vector3(-.38,1.38,0)
   var basis=Basis(Vector3.BACK,.09*sin(t*3.)*wind-fall*.8).scaled(Vector3.ONE*f)
   n.transform=Transform3D(basis,pivot-basis*pivot)

func animate(w,a):
 var duel=w.encounter
 var t=a.motion.breath
 var spread=progress-1.
 deploy(a)
 for part in joints[kind]:
  var s=part.side
  var pivot=part.pivot
  var angles=Vector3.ZERO
  var offset=Vector3.ZERO
  match kind:
   0:
    offset=Vector3(-.13*recoil,.14*wind+.055*spread,s*(.11*spread+.1*wind))
    angles.x=s*(.065*spread+.23*wind)
    angles.z=-.89*wind-.49*recoil
   1:
    angles.x=s*(.14*spread+.21*sin(t*2.)-.64*wind+.68*recoil)
    angles.y=s*(.19*sin(t*1.4)+.48*wind)
    offset=Vector3(-.1*wind,.09*spread,s*.18*spread)
   2:
    var sway=t*1.82+s*1.77
    angles.x=s*(.095*spread+.18*wind)+.1*sin(sway)
    angles.y=.27*cos(sway)*(1.-wind)-s*.19*wind
    angles.z=.14*sin(sway)+wind*(.25+.09*s)-recoil*(.82+.12*s)
    offset=Vector3(.27*recoil,.14*spread,s*.12*spread)
  var basis=Basis.from_euler(angles).scaled(Vector3.ONE*.78)
  part.node.transform=Transform3D(basis,pivot+offset-basis*pivot)
 if kind!=1:
  for j in 2:
   var tracer=auxiliary[kind][j]
   var flight=.39-.09*j
   tracer.visible=duel.warning>0. and duel.warning<=flight and duel.power>j+1
   if !tracer.visible:continue
   var s=2*j-1
   var muzzle=Vector3(-.285,2.18,.512*s) if !kind else Vector3(.59,1.98,.87*s)
   var mount=joints[kind][j if !kind else j*2].node
   var destination=duel.center(j+1) if !kind else duel.origin+Vector2(0,s*duel.radius()*.59)
   var h=1.-duel.warning/flight
   tracer.position=mount.to_global(muzzle).lerp(w.at(destination,.21),h)+Vector3.UP*4.*h*(1.-h)*(2.8 if !kind else 1.2)
 var shot=bolts[kind]
 shot.visible=duel.warning>0. and wind>.04
 if !shot.visible:return
 var start=a.parts[3].to_global(Vector3(1.96,1.19,.35))
 if kind==2:start=joints[2][1].node.to_global(Vector3(.59,2.41,0))
 var target=w.at(duel.origin,.32)
 var u=clampf(1.-duel.warning/.52,0.,1.)
 if kind==1:
  var ray=target-start
  shot.position=start+ray*.5
  var direction=ray.normalized()
  var up=Vector3.RIGHT if absf(direction.y)>.97 else Vector3.UP
  if ray.length_squared()<.001:
   shot.hide()
   return
  shot.basis=Basis.looking_at(direction,up).scaled_local(Vector3(.28*wind,.28*wind,ray.length()/.37))
 else:
  shot.scale=Vector3.ONE*(.3+wind)
  shot.position=start.lerp(target,u)+Vector3.UP*4.*u*(1.-u)*(3.8 if kind==0 else 1.8)

func begin_death(w,a):
 bolts[kind].hide()
 for tracer in auxiliary[kind]:tracer.hide()
 a.spare.hide()
 dying_pose=a.parts[0].transform
 w.impacts.burst(w.at(a.p,2.),Vector3.UP,30,SPARKS[kind])
 w.mixer.cue("blast",-9.,.67+kind*.2)

func death(w,a,dt):
 var before=a.motion.fall
 var t=before+dt
 a.motion.fall=t
 var body=a.parts[0]
 var collapse=smoothstep(.38,1.12,t)
 var fall=smoothstep(.0,.74,t)
 a.bones.relax(fall)
 var tr=dying_pose
 match kind:
  0:
   tr.origin.y-=.48*fall
   tr.basis=Basis(Vector3.BACK,.28*fall-1.62*collapse)*tr.basis
   tr.origin.y+=.86*collapse
  1:
   tr.origin.y+=.86*sin(PI*fall)
   tr.basis=Basis(Vector3.UP,fall*TAU)*tr.basis
   tr.basis=tr.basis.scaled(Vector3.ONE*maxf(.02,1.-collapse))
  2:
   tr.origin.y-=.25*fall
   tr.basis=Basis(Vector3.RIGHT,sin(t*12.)*.28*(1.-collapse)+1.46*collapse)*tr.basis
   tr.origin.y+=.66*collapse
 body.transform=tr
 for i in [1,2]:
  a.parts[i].rotation.z=-1.24*fall
  if kind==1:a.parts[i].visible=t<.82
 deploy(a,fall)
 for i in joints[kind].size():
  var part=joints[kind][i]
  var s=part.side
  var q=smoothstep(.1+i*.16,.53+i*.16,t)
  var rot=Basis(Vector3.RIGHT,s*q*1.19)*Basis(Vector3.BACK,-q*(1.48 if kind==2 else .52))
  part.node.transform=Transform3D(rot,part.pivot-rot*part.pivot+Vector3(0,0,s*.36*q))
  var beat=.18+i*.16
  if before<beat and t>=beat:
   w.impacts.burst(part.node.to_global(part.pivot+Vector3.UP*.44),Vector3.UP,17,SPARKS[kind])
 var impact=.84 if kind==0 else .73
 if before<impact and t>=impact:
  if kind==0:w.ordnance.explosion(w,w.at(a.p))
  else:
   w.impacts.flash(w.at(a.p,2.),w.encounter.COLORS[kind],12.)
   w.impacts.burst(w.at(a.p,1.),Vector3.UP,56,SPARKS[kind])
   w.mixer.cue("blast",-6.,1.54 if kind==1 else .69)
   w.ordnance.shake=.04 if w.eco else .1
  # A fan of shards, rising fragments or splashes, using the existing particle pool.
  var count=12 if w.eco else 30
  for i in count:
   var theta=TAU*i/count
   var d=Vector3(cos(theta),0,sin(theta))
   var origin=w.at(a.p,.42)
   var speed=d*7.+Vector3.UP*(4.+i%4)
   if kind==1:
    origin+=d*1.8
    speed=-d*3.8+Vector3.UP*(6.+i%6)
   elif kind==2:
    speed=d*(3.+i%5)+Vector3.UP*(8. if i%2 else 3.)
   w.impacts.emit(origin,speed,.72,SPARKS[kind],.12 if kind==1 else .18)
 var ring=rims[kind]
 ring.visible=t>=impact and t<impact+.59
 if ring.visible:
  var r=.25+4.3*(1.-pow(1.-(t-impact)/.59,2))
  ring.position=w.at(a.p,.18)
  ring.scale=Vector3(r,1.,r)
 if t>=1.52:
  ring.hide()
  a.n.hide()
