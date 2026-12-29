extends Node3D
const C=Color("45fafa")
const R=Color("ff3265")
const Y=Color("ffc052")
const D=Color("091226")
var hud=Node2D.new()
var cam=Camera3D.new()
var walls=[]
var actors=[]
var pools={}
var record=ConfigFile.new()
var state="menu"
var hp=100
var ammo=30
var wave=1
var kills=0
var power=1
var speed=6.
var high=false
var eco=false
var clock=0.
var check=0.
var cd=[0.,0.,0.,0.,0.]
var buttons=["ALTA","DASH","EMP","NOVA","REC"]
var times=[0.,2.,8.,5.,1.2]
var sticks=[-1,-1]
var origin=[Vector2.ZERO,Vector2.ZERO]
var axis=[Vector2.ZERO,Vector2.ZERO]
var aim=Vector2.RIGHT
var dash=Vector2.RIGHT
var fire=0.
var covered=false
var frame=0
var size:Vector2
func xyz(p,h=0.):
 return Vector3(p.x,h,p.y)
func box(parent,pos,dims,color,lit=false):
 var n=MeshInstance3D.new()
 var m=BoxMesh.new()
 m.size=dims
 var mat=StandardMaterial3D.new()
 mat.albedo_color=color
 if lit:mat.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
 m.material=mat
 n.mesh=m
 parent.add_child(n)
 n.position=pos
 return n
func _ready():
 record.load("user://stats.cfg")
 size=get_viewport().get_visible_rect().size
 add_child(cam)
 cam.projection=Camera3D.PROJECTION_ORTHOGONAL
 cam.size=max(22.,43.*size.y/size.x)
 cam.position=Vector3(0,32,20)
 cam.look_at(Vector3.ZERO)
 var sun=DirectionalLight3D.new()
 add_child(sun)
 sun.rotation_degrees=Vector3(-52,-35,0)
 sun.light_color=Color("aedaff")
 sun.light_energy=2.
 var env=Environment.new()
 env.background_mode=Environment.BG_COLOR
 env.background_color=D
 env.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
 env.ambient_light_color=Color("708cbd")
 env.tonemap_mode=Environment.TONE_MAPPER_ACES
 cam.environment=env
 var floor_mesh=MeshInstance3D.new()
 floor_mesh.mesh=PlaneMesh.new()
 floor_mesh.mesh.size=Vector2(42,25)
 floor_mesh.material_override=ShaderMaterial.new()
 floor_mesh.material_override.shader=preload("res://wet.gdshader")
 add_child(floor_mesh)
 for s in [-1,1]:
  var col=C if s<0 else R
  box(self,Vector3(s*20.5,.5,0),Vector3(1,1,25),D)
  box(self,Vector3(s*20,1,0),Vector3(.1,.1,25),col,true)
  for i in range(-9,10):
   if s<0:
    var h=1.5+abs(sin(i*7))*2
    box(self,Vector3(i*2,h/2,-12),Vector3(1.95,h,1),Color("263557"))
    box(self,Vector3(i*2,h-.2,-11.45),Vector3(1.6,.11,.1),C if i<0 else R,true)
   box(self,Vector3(i*2,.02,s*10),Vector3(1,.02,.08),Y,true)
  for t in [-1,1]:
   obstacle(Vector2(s*6,t*4),Vector2(5,1),false)
   obstacle(Vector2(s*12,t*6),Vector2(2,2),true)
 for i in 16:
  var n=Node3D.new()
  add_child(n)
  var color=C if i==0 else (Y if i%3==0 else R)
  box(n,Vector3(0,.04,0),Vector3(1.15,.05,.9),D,true)
  box(n,Vector3(0,.65,0),Vector3(.72,.95,.9),Color("50567a"))
  box(n,Vector3(0,1.25,0),Vector3(.59,.46,.58),color,true)
  box(n,Vector3(.28,1.28,0),Vector3(.09,.2,.5),D,true)
  box(n,Vector3(.65,.81,.34),Vector3(1.22,.26,.24),color,true)
  actors.append({n=n,p=Vector2.ZERO,v=Vector2.ZERO,hp=0,wait=0.})
  n.visible=false
 for k in ["shot","ray","mark","spark"]:
  pools[k]=[]
  for i in {"shot":64,"ray":32,"mark":80,"spark":25}[k]:
   var n=box(self,Vector3.ZERO,Vector3.ONE,{"shot":R,"ray":C,"mark":D,"spark":Y}[k],true)
   n.visible=false
   pools[k].append({n=n,p=Vector2.ZERO,v=Vector2.ZERO,life=0.})
 add_child(hud)
 hud.draw.connect(paint)
 get_viewport().scaling_3d_scale=.75
 spawn()
func obstacle(p,d,tall):
 var h=2.6 if tall else .95
 walls.append([Rect2(p-d/2,d),tall])
 box(self,xyz(p,h/2),xyz(d,h),Color("344264"))
 box(self,xyz(p,h),xyz(d*.92,.08),D)
 for s in [-1,1]:
  box(self,xyz(p+Vector2(0,s*d.y*.47),h),Vector3(d.x,.06,.08),R if tall else C,true)
func spawn():
 for group in pools.values():
  for e in group:
   e.life=0.
   e.n.hide()
 for i in actors.size():
  var a=actors[i]
  a.p=Vector2.ZERO if !i else Vector2(16 if i%2 else -16,-9+int((i-1)/2)*2.6)
  a.hp=(3+wave) if i<=min(15,11+wave) else 0
  a.wait=1.+i*.12
  a.n.visible=a.hp>0
  a.n.position=xyz(a.p)
  a.n.rotation.y=PI if a.p.x>0 else 0.
 ammo=30
 cd.fill(0.)
func fx(k,p,v,life,dims,h):
 var group=pools[k]
 var e=group.pop_front()
 group.append(e)
 e.p=p
 e.v=v
 e.life=life
 e.n.scale=dims
 e.n.position=xyz(p,h)
 e.n.show()
 return e.n
func blocked(p,q,raised):
 for w in walls:
  if raised and !w[1]:continue
  var r=w[0]
  if r.has_point(p) or r.has_point(q):return true
  for c in [r.position,r.end]:
   if Geometry2D.segment_intersects_segment(p,q,c,Vector2(r.end.x,r.position.y))!=null or Geometry2D.segment_intersects_segment(p,q,c,Vector2(r.position.x,r.end.y))!=null:return true
 return false
func move(a,v):
 for step in [Vector2(v.x,0),Vector2(0,v.y)]:
  var q=(a.p+step).clamp(Vector2(-19,-10.6),Vector2(19,11))
  var ok=true
  for w in walls:
   if w[0].grow(.53).has_point(q):ok=false
  if ok:a.p=q
 a.n.position=xyz(a.p)
func hit(a,damage):
 a.hp-=damage
 fx("spark",a.p,Vector2.ZERO,.1,Vector3.ONE*.7,1.)
 if a.hp<=0:
  a.n.hide()
  kills+=1
  fx("mark",a.p,Vector2.ZERO,12.,Vector3(.75,.02,.55),.03)
func action(i):
 if cd[i]>0:return
 cd[i]=times[i]
 Input.vibrate_handheld(14,.35)
 match i:
  0:high=!high
  1:dash=axis[0].normalized() if axis[0].length()>.1 else aim
  2,3:
   for j in range(1,16):
    var a=actors[j]
    if a.hp>0 and a.p.distance_to(actors[0].p)<(10 if i==2 else 6):
     if i==2:a.wait=4.
     hit(a,1 if i==2 else 8)
func _physics_process(dt):
 clock+=dt
 size=get_viewport().get_visible_rect().size
 hud.queue_redraw()
 if state!="play":return
 frame+=1
 check+=dt
 if check>1.5:
  check=0.
  var vp=get_viewport()
  var fps=Engine.get_frames_per_second()
  vp.scaling_3d_scale=.6 if eco else clampf(vp.scaling_3d_scale+(-.05 if fps<58 else (.025 if fps>=60 else 0.)),.6,.8)
 for i in 5:
  if i==4 and cd[i]>0 and cd[i]<=dt:ammo=30
  cd[i]=maxf(0.,cd[i]-dt)
 var me=actors[0]
 move(me,(dash*26 if cd[1]>1.81 else axis[0]*speed)*dt)
 var p=me.p
 var near=false
 for w in walls:
  if !w[1] and w[0].grow(.85).has_point(p):near=true
 if near and !covered:Input.vibrate_handheld(12,.3)
 covered=near
 me.n.scale.y=1.22 if high else (.64 if near else 1.)
 fire-=dt
 if axis[1].length()>.1:aim=axis[1].normalized()
 me.n.rotation.y=-aim.angle()
 if axis[1].length()>.35 and fire<=0 and cd[4]<=0:
  fire=.105
  ammo-=1
  if !ammo:action(4)
  var dist=36.
  var target=null
  for j in range(1,16):
   var a=actors[j]
   var delta=a.p-p
   if a.hp>0 and delta.dot(aim)>0 and abs(delta.cross(aim))<.82 and delta.length()<dist:
    dist=delta.length()
    target=a
  for step in range(1,int(dist*5)+1):
   if blocked(p+aim*(step-1)*.2,p+aim*step*.2,high):
    dist=step*.2
    target=null
    break
  if target!=null:hit(target,power)
  fx("ray",p+aim*dist*.5,Vector2.ZERO,.055,Vector3(dist,.06,.06),1.35 if high else .76).rotation.y=-aim.angle()
 var alive=false
 for j in range(1,16):
  var a=actors[j]
  if a.hp<=0:continue
  alive=true
  a.wait-=dt
  var dir=p-a.p
  if j%3==frame%3:
   var wall=blocked(a.p,p,false)
   a.v=dir.normalized()*(2.3 if dir.length()>6 or wall else 0.)+dir.normalized().orthogonal()*sin(clock+j)*1.6
   a.n.rotation.y=-dir.angle()
   if !wall and a.wait<=0:
    a.wait=maxf(.95,2.6-wave*.12)+j*.05
    fx("shot",a.p,dir.normalized()*(10 if j%3 else 14),4.,Vector3.ONE*.32,.8)
  if a.wait<=3.5:move(a,a.v*dt)
 for k in pools:
  for e in pools[k]:
   if e.life<=0:continue
   e.life-=dt
   if k=="shot":
    var q=e.p+e.v*dt
    if blocked(e.p,q,false):e.life=0.
    elif q.distance_to(p)<.62 and cd[1]<1.81:
     hp-=7
     Input.vibrate_handheld(16,.4)
     e.life=0.
    e.p=q
    e.n.position=xyz(q,.8)
   if e.life<=0:e.n.hide()
 if hp<=0:screen("dead")
 elif !alive:screen("upgrade")
func screen(s):
 if s in ["dead","upgrade","pause"] and kills>record.get_value("stats","best",0):
  record.set_value("stats","best",kills)
  record.save("user://stats.cfg")
 state=s
 sticks.fill(-1)
 axis.fill(Vector2.ZERO)
func center(i):
 return Vector2(size.x-[152,292,396,438,328][i],size.y-[360,322,240,127,70][i])
func options():
 if state=="upgrade":return ["+1  DANO","+20%  VELOCIDADE","REPARO TOTAL"]
 return ["CONTINUAR" if state=="pause" else "INICIAR","ATUALIZAR","ECO  "+("ON" if eco else "OFF")]
func tile(i):
 return Rect2(size*.5+Vector2(-410+i*280,68),Vector2(260,68))
func _input(e):
 if !(e is InputEventScreenTouch or e is InputEventScreenDrag):return
 var p=e.position
 if e is InputEventScreenTouch and e.pressed:
  if state!="play":
   for i in 3:
    if !tile(i).has_point(p):continue
    if state=="upgrade":
     if i==0:power+=1
     if i==1:speed*=1.2
     hp=100 if i==2 else mini(100,hp+20)
     wave+=1
     spawn()
     screen("play")
    elif i==0:
     if state!="pause":
      hp=100
      wave=1
      kills=0
      speed=6.
      power=1
      spawn()
     screen("play")
    elif i==1 and Engine.has_singleton("AndroidRuntime"):
     var bridge=Engine.get_singleton("JavaClassWrapper").wrap("com.levymtmr.shooter.Updater")
     if bridge:bridge.launch(Engine.get_singleton("AndroidRuntime").getActivity())
    elif i==2:
     eco=!eco
     get_viewport().scaling_3d_scale=.6 if eco else .75
   return
  if p.y<95 and p.x>size.x-185:
   screen("pause")
   return
  for i in 5:
   if p.distance_to(center(i))<49:
    action(i)
    return
  var side=int(p.x>size.x*.5)
  if sticks[side]<0:
   sticks[side]=e.index
   origin[side]=p
 else:
  var i=sticks.find(e.index)
  if i<0:return
  if e is InputEventScreenTouch:
   sticks[i]=-1
   axis[i]=Vector2.ZERO
  else:axis[i]=((p-origin[i])/80.).limit_length()
func label(p,t,n=20,c=Color.WHITE):
 hud.draw_string(ThemeDB.fallback_font,p+Vector2(-300,n*.34),t,HORIZONTAL_ALIGNMENT_CENTER,600,n,c)
func paint():
 var mid=size*.5
 if !eco:
  for i in 82:
   var p=Vector2(fmod(i*131.+clock*64,size.x),fmod(i*79.+clock*410,size.y))
   hud.draw_line(p,p+Vector2(3,17),Color(.6,.85,1,.25),1.4)
 if state!="play":
  hud.draw_rect(Rect2(Vector2.ZERO,size),Color(.01,.025,.07,.7))
  hud.draw_rect(Rect2(mid-Vector2(450,163),Vector2(900,326)),Color("ee091226"))
  hud.draw_line(mid+Vector2(-450,-163),mid+Vector2(450,-163),C,3)
  label(mid-Vector2(0,125),"DISTRITO  07    /    RECORDE  %03d"%record.get_value("stats","best",0)+"     •     V "+ProjectSettings.get_setting("application/config/version"),17,C)
  label(mid-Vector2(0,60),{"menu":"NEON  RIFT","pause":"PAUSA","dead":"SINAL PERDIDO","upgrade":"ESCOLHA UM MOD"}[state],64)
  label(mid+Vector2(0,18),"Arraste à esquerda para mover e à direita para atirar. ALTA atravessa muretas." if state=="menu" else "ONDA  %02d     /     %d ABATES"%[wave,kills],19,Y)
  for i in 3:
   hud.draw_rect(tile(i),C if !i else Color("243553"))
   label(tile(i).get_center(),options()[i],19,D if !i else C)
  return
 label(Vector2(175,38),"HP  %03d      /      %02d  CAR"%[maxi(hp,0),ammo],22,C)
 hud.draw_rect(Rect2(72,62,hp*2.1,6),C)
 label(Vector2(mid.x,42),"ONDA  %02d    •    %03d"%[wave,kills],22)
 label(Vector2(size.x-106,42),"II   PAUSA")
 for i in 2:
  var p=origin[i] if sticks[i]>=0 else Vector2(176 if !i else size.x-165,size.y-150)
  hud.draw_arc(p,80,0,TAU,48,Color(.7,.9,1,.6),3)
  hud.draw_circle(p+axis[i]*70,29,Color(.4,.9,1,.42))
 for i in 5:
  var p=center(i)
  hud.draw_circle(p,42,Color("be0a1428"))
  hud.draw_arc(p,42,0,TAU*(1.-cd[i]/maxf(.1,times[i])),40,Y if !i and high else C,3)
  label(p,buttons[i] if !cd[i] else "%.1f"%cd[i],17)
 for i in [2,3]:
  if cd[i]>times[i]-.4:
   hud.draw_arc(cam.unproject_position(xyz(actors[0].p)),(times[i]-cd[i])*(800 if i==2 else 480),0,TAU,64,C if i==2 else Y,4)
func _notification(what):
 if what==NOTIFICATION_APPLICATION_PAUSED and state=="play":screen("pause")
