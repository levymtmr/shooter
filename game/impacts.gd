extends RefCounted
# Compact active particles into a single dynamic draw, without per-hit nodes.
const CAP=256
const HOT=Color(3.8,1.48,.18)
const BLUE=Color(.12,2.9,3.6)
var mesh=MultiMesh.new()
var particles=[]
var cursor=0
var ammo_fx=preload("res://ballistics.gd").new()
var lamp=OmniLight3D.new()
var sparks=GPUParticles3D.new()
var jet=MeshInstance3D.new()
var flare_time=0.
var pulse=0.
var eco=false
var ring=MeshInstance3D.new()
var age=1.
var radius=6.

func setup(world):
 ammo_fx.setup(world)
 var cloud=MultiMeshInstance3D.new()
 mesh.transform_format=MultiMesh.TRANSFORM_3D
 mesh.use_colors=true
 mesh.instance_count=CAP
 mesh.visible_instance_count=0
 var shard=SphereMesh.new()
 shard.radial_segments=6
 shard.rings=2
 mesh.mesh=shard
 mesh.custom_aabb=AABB(Vector3(-115,-3,-47),Vector3(230,20,94))
 cloud.multimesh=mesh
 cloud.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
 var mat=StandardMaterial3D.new()
 mat.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
 mat.vertex_color_use_as_albedo=true
 cloud.material_override=mat
 world.add_child(cloud)
 sparks.emitting=false
 sparks.amount=64
 sparks.lifetime=.81
 sparks.fixed_fps=30
 sparks.local_coords=false
 sparks.visibility_aabb=AABB(Vector3(-116,-8,-48),Vector3(232,30,96))
 sparks.process_material=ShaderMaterial.new()
 sparks.process_material.shader=preload("res://ricochet.gdshader")
 sparks.draw_pass_1=shard
 sparks.material_override=mat
 sparks.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
 world.add_child(sparks)
 var flame=SurfaceTool.new()
 flame.begin(Mesh.PRIMITIVE_TRIANGLES)
 for i in 9:
  var radial=Vector3.UP.rotated(Vector3.FORWARD,i*TAU/9.)
  var tangent=radial.cross(Vector3.FORWARD)
  for sign_x in [-1,1]:
   flame.set_color(Color(6.,4.,1.6))
   flame.add_vertex(Vector3.ZERO)
   flame.set_color(Color(4.,1.4,.08))
   flame.add_vertex(Vector3.FORWARD*.22+radial*.135+tangent*sign_x*.096)
   flame.set_color(Color(1.5,.19,.018))
   flame.add_vertex(Vector3.FORWARD*(.57+.087*(i%5))+radial*(.026 if i%2 else .264))
 jet.mesh=flame.commit()
 jet.material_override=mat.duplicate()
 jet.material_override.cull_mode=BaseMaterial3D.CULL_DISABLED
 jet.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
 world.add_child(jet)
 for i in CAP:
  particles.append({p=Vector3.ZERO,v=Vector3.ZERO,t=0.,life=0.,color=HOT,width=.05})
 lamp.omni_range=6.
 lamp.shadow_enabled=false
 world.add_child(lamp)
 var torus=TorusMesh.new()
 torus.rings=64
 torus.ring_segments=6
 torus.inner_radius=.97
 torus.outer_radius=1.
 ring.mesh=torus
 ring.material_override=mat.duplicate()
 ring.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
 world.add_child(ring)
 clear()

func clear():
 ammo_fx.clear()
 flare_time=0.
 jet.hide()
 sparks.restart()
 sparks.emitting=false
 for b in particles:b.t=0.
 mesh.visible_instance_count=0
 pulse=0.
 lamp.hide()
 age=1.
 ring.hide()

func emit(p,v,time,color,width):
 var b=particles[cursor]
 cursor=(cursor+1)%CAP
 b.p=p
 b.v=v
 b.life=time
 b.t=time
 b.color=color
 b.width=width

func flash(p,color,energy):
 if eco or energy< pulse:return
 lamp.position=p
 lamp.light_color=color
 lamp.light_energy=energy
 lamp.show()
 pulse=energy

func burst(p,dir,count,color=HOT):
 for i in range(maxi(2,count/2) if eco else count):
  var v=Vector3(randf_range(-1,1),randf_range(.05,1.3),randf_range(-1,1))
  v=(v+dir*.55).normalized()*randf_range(3.,10.)
  emit(p,v,randf_range(.17,.56),color,randf_range(.028,.071))

func muzzle(p,dir,player):
 var col=Color(4.,3.1,1.3) if player else HOT
 emit(p,dir*3.,.065,col,.21)
 burst(p,dir,4 if player else 2,col)
 if !eco:ammo_fx.fire(p,dir,player)
 if player:
  if !eco:
   jet.transform=Transform3D(Basis.looking_at(dir),p)
   jet.show()
   flare_time=.064
   var floor_h=ammo_fx.game.get_ref().floor_y(Vector2(p.x,p.z))+.035
   for i in 5:
    var v=dir*ammo_fx.visual_rng.randf_range(1.,5.)+Vector3.UP*(i*.81-3.4)+dir.cross(Vector3.UP)*(i-2)*.83
    sparks.emit_particle(Transform3D(Basis.IDENTITY,p),v,HOT,Color(floor_h,0,0,0),GPUParticles3D.EMIT_FLAG_POSITION|GPUParticles3D.EMIT_FLAG_VELOCITY|GPUParticles3D.EMIT_FLAG_CUSTOM)
  flash(p-dir*.22,Color("ffae60"),7.)
  if !eco:
   for j in 4:emit(p,dir*ammo_fx.visual_rng.randf_range(5.,13.)+Vector3.UP*ammo_fx.visual_rng.randf_range(-.6,.6),.074,HOT,.071)
 else:flash(p,Color("ff7636"),2.1)

func blast(p,emp):
 age=0.
 radius=10. if emp else 6.
 ring.position=p+Vector3.UP*.15
 ring.material_override.albedo_color=Color("34ebff") if emp else Color("ff9734")
 ring.visible=emp
 var col=BLUE if emp else HOT
 flash(p+Vector3.UP*1.7,ring.material_override.albedo_color,14.)
 for i in (24 if eco else 48):
  var angle=TAU*i/(24 if eco else 48)
  var d=Vector3(cos(angle),0,sin(angle))
  emit(p+d*.7+Vector3.UP*.35,d*randf_range(6.,radius*2.6)+Vector3.UP*randf_range(1.,6.),randf_range(.26,.63),col,.065)
  if !emp and i%2==0:
   emit(p+d*randf_range(.42,1.2)+Vector3.UP*.4,d*randf_range(3.,11.)+Vector3.UP*randf_range(1.,8.),randf_range(.19,.42),Color(3.,randf_range(.16,.92),.028),randf_range(.18,.54))

func tick(dt):
 ammo_fx.tick(dt)
 if flare_time>0.:
  flare_time-=dt
  jet.visible=flare_time>0.
  jet.scale=Vector3.ONE*maxf(.04,flare_time/.064)
 if pulse>0.:
  pulse=maxf(0.,pulse-65.*dt)
  lamp.light_energy=pulse
  lamp.visible=pulse>0. and !eco
 if age<.42:
  age+=dt
  var r=maxf(.05,radius*(1.-pow(1.-minf(age/.42,1.),2.)))
  ring.scale=Vector3(r,2.,r)
  ring.visible=radius>6. and age<.42
 var active=0
 for b in particles:
  if b.t<=0.:continue
  b.t-=dt
  if b.t<=0.:continue
  b.v.y-=19.*dt
  b.p+=b.v*dt
  if b.p.y<.055:
   b.p.y=.055
   b.v*=Vector3(.65,-.39,.65)
  var f=b.t/b.life
  var w=b.width*(.3+.7*f)
  var basis=Basis.looking_at(b.v.normalized(),Vector3.RIGHT if abs(b.v.normalized().y)>.98 else Vector3.UP)
  basis=basis*Basis.from_scale(Vector3(w,w,w+b.v.length()*.038*f))
  mesh.set_instance_transform(active,Transform3D(basis,b.p))
  mesh.set_instance_color(active,b.color*(.16+.84*f))
  active+=1
 mesh.visible_instance_count=active
