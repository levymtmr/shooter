extends RefCounted
var weapons=[]
var moving=[]
var rockets=[]
var cycle=0.
var heat=0.
var model=0
var spin=0.
var loads=[]
var drum

func setup(w,k):
 setup_tanks(w,k)
 var gun=w.actors[0].parts[3]
 for i in 4:
  var c=[k.GOLD,k.PINK,k.ICE,k.GOLD][i]
  k.pilot.pad(Vector3(1.12,1.2,.35),Vector3(1.46,.448,.412),k.BLACK,Basis.IDENTITY,32)
  k.part(1.08,1.41,.35,.96,.09,.42,k.STEEL)
  k.part(.88,1.47,.35,.4,.06,.15,c)
  if i==2:w.forge.barrel(1.35,2.88,1.19,.35,.092,k.STEEL,40)
  match i:
   0:
    for signum in [-1,1]:
     var z=.35+.13*signum
     w.forge.barrel(1.35,2.47,1.21,z,.118,k.BLACK)
     for x in [1.53,2.18,2.36]:w.forge.barrel(x,x+.063,1.21,z,.133,k.EDGE)
     w.forge.barrel(2.46,2.49,1.21,z,.091,k.pilot.RUBBER)
   1:
    w.forge.barrel(1.54,1.83,1.19,.35,.26,k.STEEL)
   2:
    w.forge.barrel(.71,1.76,1.63,.35,.135,k.BLACK,40)
    for x in [.733,.813,1.54,1.62]:w.forge.barrel(x,x+.047,1.63,.35,.15,k.STEEL)
    w.forge.barrel(1.759,1.771,1.63,.35,.093,c)
    k.part(2.83,1.19,.35,.4,.21,.27,k.BLACK)
   3:
    k.pilot.contour([[0.,.345,.345,0.],[.12,.318,.318,0.],[.48,.301,.301,0.],[1.79,.287,.287,0.],[2.24,.338,.338,0.],[2.54,.32,.32,0.]],k.STEEL,Vector3(-.095,1.28,.35),Basis(Vector3.FORWARD,PI*.5),48)
    for x in [.15,2.,2.42]:k.part(x,1.28,.35,.13,.72,.72,k.BLACK,1,1)
    k.part(1.01,1.64,.35,.57,.08,.19,c)
    w.forge.barrel(2.399,2.49,1.28,.35,.307,k.BLACK,48)
    for j in 8:
     var a=TAU*j/8
     w.forge.barrel(.29,.81,1.28+.31*cos(a),.35+.31*sin(a),.038,k.pilot.COPPER,16)
  for side in [-1,1]:
   for j in 6:
    k.part(.74+j*.123,1.43,.35+side*.14,.066,.052,.072,k.EDGE)
    k.part(.8+j*.12,1.23,.35+side*.217,.067,.15,.032,c if j==i else k.STEEL)
   k.part(.81,1.02,.35+side*.19,.43,.08,.074,k.EDGE)
   k.part(1.22,1.48,.35+side*.1,.35,.04,.045,c)
  for j in 3:k.part(1.61+j*.134,1.2,.35,.038,.3,.32,k.BLACK,1,1)
  weapons.append(k.finish(gun,"special"+str(i)))
  match i:
   0:k.part(0,0,0,.56,.17,.45,c)
   1:
    for j in 4:
     var y=.15*cos(j*PI/2)
     var z=.15*sin(j*PI/2)
     w.forge.barrel(-.52,.52,y,z,.069,k.BLACK,24)
     w.forge.barrel(.39,.506,y,z,.081,k.EDGE,24)
     w.forge.barrel(.52,.532,y,z,.048,k.BLACK,20)
    for x in [-.14,.231]:w.forge.barrel(x,x+.068,0,0,.241,k.STEEL)
   2:k.part(0,0,0,.38,.14,.12,k.EDGE)
   3:k.part(0,0,0,.26,.73,.73,c,1,1)
  moving.append(k.finish(gun,"mechanism"+str(i)))
 # Detached ammunition lives outside the static equipment preview.
 k.part(.93,.98,.67,.72,.72,.42,k.STEEL,1,2)
 k.part(.93,.98,.9,.49,.49,.08,k.BLACK,1,2)
 for j in 12:
  var a=TAU*j/12
  k.part(.93+.185*cos(a),.98+.185*sin(a),.944,.049,.049,.03,k.PINK if j%3==0 else k.EDGE,1,2)
 drum=k.finish(gun,"drum")
 drum.material_override=k.suit
 var holder=Node3D.new()
 gun.add_child(holder)
 for i in 7:
  match i:
   0,5:
    k.part(0,0,0,.19,.35,.156,k.BLACK)
    for j in 3:k.part(0,-.113+.087*j,0,.211,.032,.173,k.EDGE)
    k.part(0,.162,0,.153,.071,.126,k.GOLD)
   1,2:
    k.part(0,0,0,.198,.372,.198,k.STEEL,1)
    for y in [-.11,0.,.11]:k.part(0,y,0,.212,.048,.212,k.PINK if i==1 else k.GOLD,1)
   3:
    k.part(0,0,0,.32,.125,.125,Color("bb4423"),1,1)
    k.part(-.14,0,0,.055,.144,.144,k.GOLD,1,1)
   4:
    loads.append(null)
    continue
   6:
    k.part(0,0,0,1.09,.329,.329,k.STEEL,1,1)
    k.part(-.51,0,0,.088,.377,.377,k.GOLD,1,1)
    k.pilot.sleeve(Vector3(.49,0,0),Vector3(.799,0,0),.161,.015,Color("ae4121"))
  var piece=k.finish(holder,"load"+str(i))
  piece.material_override=k.suit
  piece.hide()
  loads.append(piece)
 for i in range(1,w.actors.size()):
  var soldier=w.actors[i]
  var spare=MeshInstance3D.new()
  spare.mesh=loads[2 if i==15 else 0].mesh
  spare.material_override=k.suit
  spare.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
  soldier.parts[3].add_child(spare)
  spare.hide()
  soldier.spare=spare
 for i in 4:
  if !i:
   k.part(0,0,0,.8,.22,.22,k.STEEL,1,1)
   k.part(.39,0,0,.31,.26,.26,k.PINK,2)
   k.part(-.45,0,0,.31,.17,.17,k.GOLD,1,1)
  var n=k.finish(w,"missile")
  n.hide()
  rockets.append({n=n,p=Vector2.ZERO,v=Vector2.ZERO,life=0.,damage=0,high=false})

func reload_pose(t):
 if t<=0.:
  if model==4:drum.position=Vector3.ZERO
  else:loads[model].hide()
  return Vector3.ZERO
 var active=t>.16 and t<.8
 var feed=sin(PI*smoothstep(.18,.77,t))
 var rack=sin(PI*smoothstep(.68,.94,t))
 var part=loads[model]
 if part!=null:part.visible=active
 match model:
  0:part.position=Vector3(.851,.983-.397*feed,.35)
  1:part.position=Vector3(.858,1.249+.401*feed,.35)
  2:part.position=Vector3(.918,1.134-.19*feed,.35-.479*feed)
  3:
   var shell=absf(sin(3.*PI*smoothstep(.16,.79,t)))
   part.position=Vector3(1.21-.23*shell,1.103-.307*shell,.35)
   moving[0].position.x-=.46*rack
  4:drum.position=Vector3(0,-.378*feed,.279*feed)
  5:
   part.position=Vector3(.961,.999-.454*feed,.35)
   moving[2].position.x-=.53*rack
  6:
   var insert=smoothstep(.27,.77,t)
   part.position=Vector3(.62+.56*insert,1.28-.62*feed,.35-.52*feed)
   moving[3].position.x-=.77*feed
 if model==4:return drum.position+Vector3(.91,.93,.473)
 return part.position+Vector3(0.,0.,-.086)

func equip(id):
 for piece in loads:
  if piece:piece.hide()
 drum.visible=id==4
 drum.position=Vector3.ZERO
 model=id
 cycle=0.
 heat=0.
 for i in 4:
  weapons[i].visible=id==3+i
  moving[i].visible=id==3+i
 animate(0.)

func animate(dt):
 heat=maxf(0.,heat-dt*.72)
 cycle=maxf(0.,cycle-dt)
 match model:
  3:moving[0].position=Vector3(1.86-.44*sin(PI*cycle),1.,.35)
  4:
   spin+=dt*(4.+heat*23.) if heat>0. else 0.
   moving[1].position=Vector3(2.13,1.19,.35)
   moving[1].rotation.x=spin
  5:moving[2].position=Vector3(1.39-.53*sin(PI*cycle),1.32,.61)
  6:moving[3].position=Vector3(1.81-.87*cycle,1.28,.35)

func clear():
 for piece in loads:
  if piece:piece.hide()
 drum.position=Vector3.ZERO
 for r in rockets:
  r.life=0.
  r.n.hide()
 heat=0.
 cycle=0.

func fire(w,me,dir):
 var i=model-3
 var p=me.p
 var start=me.parts[3].to_global(Vector3([2.49,2.68,3.04,2.5][i],1.2,.35))
 w.mixer.cue(["scatter","auto","precision","launch"][i],[-9.,-15.,-9.,-10.][i],randf_range(.97,1.03))
 me.motion.kick=[1.58,.49,1.83,1.26][i]
 me.motion.push-=dir*[1.75,.22,2.35,1.32][i]
 cycle=[.56,.09,.78,.92][i]
 w.impacts.muzzle(start,w.xyz(dir),true)
 if i==3:
  for r in rockets:
   if r.life>0.:continue
   r.life=1.6
   r.p=p
   r.v=dir*21.
   r.damage=w.gear.damage+w.power-1
   r.high=w.high
   r.n.rotation.y=-dir.angle()
   r.n.position=w.xyz(p,1.15)
   r.n.show()
   break
  return
 if i==1:heat=minf(1.,heat+.127)
 var spread=heat*.079 if i==1 else 0.
 for j in (7 if i==0 else 1):
  var aim=dir.rotated((j-3)*.079 if i==0 else randf_range(-spread,spread))
  var distance=[10.,29.,44.][i]
  var stop=w.obstruction(p,p+aim*distance,w.high)
  distance=minf(stop,distance)
  var target=null
  for a in w.actors:
   if a.hp<=0 or a.role=="player":continue
   var delta=a.p-p
   var along=delta.dot(aim)
   if along<=0 or along>=distance or absf(delta.cross(aim))>.74*a.n.scale.x:continue
   if i==2:
    w.hit(a,w.gear.damage+w.power-1)
    w.impacts.burst(w.at(a.p,1.),w.xyz(aim),11,w.impacts.BLUE)
   else:
    target=a
    distance=along
  var tank=nearest_tank(p,aim,distance)
  if tank!=null:
   damage_tank(w,tank,w.gear.damage)
   if i!=2:
    distance=(tank.p-p).dot(aim)
    target=null
  if target!=null:
   var bonus=w.power-1
   if i==0:bonus=int(bonus/3.)
   w.hit(target,w.gear.damage+bonus)
  var end=w.at(p+aim*distance,1.34 if w.high else .82)
  if target!=null or stop<=distance:
   if stop<=distance:w.ordnance.scar(w,p+aim*maxf(0.,stop-.17))
   w.impacts.burst(end,w.xyz(-aim),[3,6,14][i],w.impacts.BLUE if i==2 else w.impacts.HOT)
  if distance>2.6:
   w.ordnance.trace(w,start,end)
   if i==2:
    var bolt=w.pools.ray.back()
    bolt.n.scale=Vector3(1.45,1.45,minf(7.,distance*.45))
    w.impacts.flash(start,Color("7ccaff"),5.)
   elif i==0:w.pools.ray.back().n.scale=Vector3(.47,.47,1.23)

func tick(w,dt):
 animate(dt)
 for r in rockets:
  if r.life<=0.:continue
  r.life-=dt
  var next=r.p+r.v*dt
  var contact=w.blocked(r.p,next,r.high) or next!=next.clamp(-w.limit,w.limit)
  if !contact:r.p=next
  r.n.position=w.at(r.p,1.32 if r.high else .83)
  for a in w.actors:
   if a.hp>0 and a.role!="player" and a.p.distance_squared_to(r.p)<.84:contact=true
  for tank in tanks:
   if tank.hp>0 and tank.p.distance_to(r.p)<.73:contact=true
  if !contact and r.life>0.:
   w.impacts.emit(r.n.position-w.xyz(r.v*.027),Vector3.UP,.21,Color(3.,.58,.06),.17)
   continue
  r.life=0.
  r.n.hide()
  w.ordnance.explosion(w,w.at(r.p))
  for tank in tanks:
   if tank.p.distance_to(r.p)<3. and !w.blocked(r.p,tank.p,true):damage_tank(w,tank,8)
  for a in w.actors:
   if a.role=="player" or a.hp<=0:continue
   var d=a.p.distance_to(r.p)
   if d<4.6 and !w.blocked(r.p,a.p,true):
    w.hit(a,roundi(r.damage*(1.-.72*d/4.6)),r.p)

var tanks=[]
func setup_tanks(w,k):
 for side in [-1,1]:
  for corner in [-1,1]:
   if !k.models.has("cell"):
    k.part(0,.65,0,.84,1.23,.84,Color("ba4024"),1)
    for h in [.12,.98,1.27]:
     k.part(0,h,0,.91,.12,.91,k.BLACK,1)
    k.part(0,1.36,0,.72,.09,.72,k.STEEL,1)
    k.part(0,1.42,0,.54,.11,.54,k.BLACK,1)
    k.part(.16,1.49,0,.18,.07,.18,k.GOLD,1)
    for i in 8:
     var a=Vector2.from_angle(i*TAU/8)
     k.part(a.x*.39,1.02,a.y*.39,.12,.06,.12,k.EDGE)
    k.part(0,.67,.41,.33,.32,.08,k.BLACK)
    k.part(0,.67,.46,.21,.15,.04,k.GOLD)
   var node=k.finish(w,"cell")
   var p=Vector2(side*7,corner*7)
   node.position=w.xyz(p)
   tanks.append({n=node,p=p,hp=0})

func reset_tanks(w):
 for tank in tanks:
  tank.hp=4 if w.dungeon.index>=0 else 0
  tank.n.visible=tank.hp>0

func nearest_tank(p,dir,distance):
 var closest=null
 for tank in tanks:
  var delta=tank.p-p
  var along=delta.dot(dir)
  if tank.hp>0 and along>0 and along<distance and absf(delta.cross(dir))<.61:
   closest=tank
   distance=along
 return closest

func damage_tank(w,tank,damage):
 if tank.hp<=0:return
 tank.hp-=damage
 w.impacts.burst(w.xyz(tank.p,.92),Vector3.UP,6)
 if tank.hp>0:return
 tank.n.hide()
 w.ordnance.explosion(w,w.xyz(tank.p))
 for a in w.actors:
  if a.role!="player" and a.hp>0 and a.p.distance_to(tank.p)<4.2 and !w.blocked(tank.p,a.p,true):
   w.hit(a,12,tank.p)
