extends RefCounted
# One PBR material per assembly. Vertex alpha marks emissive faces.
const BLACK=Color("101624")
const STEEL=Color("465472")
const EDGE=Color("8e99ac")
const GOLD=Color("ffa437")
const ICE=Color("36efff")
const PINK=Color("ff295b")
var shapes=[]
var joint=0
var batch=SurfaceTool.new()
var models={}
var metropolis=preload("res://metropolis.gd").new()
var material
var suit
var shop_material
var pilot
func _init(lighting,use_assets=true):
	var lib=lighting.library
	suit=lib.shader("suit",preload("res://fabric.gdshader"),{"patina":preload("res://art/pbr/actors/patina.png"),"cloth":preload("res://art/pbr/actors/albedo.png"),"relief":preload("res://art/pbr/actors/normal.png"),"packed":preload("res://art/pbr/actors/orm.png")})
	pilot=preload("res://operator.gd").new(self)
	var params={"surface_map":lighting.surface_map,"plates":lighting.plates,"service":preload("res://service.png")}
	lib.finish_maps(params,"district")
	material=lib.shader("alloy",preload("res://alloy.gdshader"),params)
	params["shop"]=true
	params["irradiance"]=lighting.baked.light_data.lightmap_textures[0]
	shop_material=lib.shader("store",preload("res://alloy.gdshader"),params)
	if use_assets:
		lib.assets.assemblies(models,material)
		metropolis.load_pack(lib.assets,models)
		lib.assets.cast_meshes(models)
		for i in 3:
			var key="holo"+str(i)
			if models.has(key):models[key].surface_set_material(0,lib.shader(key,preload("res://holo.gdshader"),{"tint":[ICE,PINK,GOLD][i]}))
	shapes=[rail(),lathe([[0.,-.5],[.48,-.5],[.5,-.46],[.45,-.41],[.45,.41],[.5,.46],[.48,.5],[0.,.5]],10),lathe([[0.,-.5],[.28,-.42],[.46,-.21],[.5,0.],[.46,.21],[.28,.42],[0.,.5]],12),chamfer()]
	batch.begin(Mesh.PRIMITIVE_TRIANGLES)
# Reuse one indexed bevel profile for hard-surface props, including corner caps.
const BEVEL=3
# Folded sheet stock with clipped opposing corners. Larger housings
# use a full three-axis chamfer. Both profiles are indexed once.
func rail():
	var mesh=SurfaceTool.new()
	mesh.begin(Mesh.PRIMITIVE_TRIANGLES)
	var ring=[Vector3(-.5,0,-.425),Vector3(-.425,0,-.5),Vector3(.5,0,-.5),Vector3(.5,0,.425),Vector3(.425,0,.5),Vector3(-.5,0,.5)]
	var u=Vector3.UP*.5
	for sign_y in [-1,1]:
		var cap=[]
		for p in ring:cap.append(p+sign_y*u)
		face(mesh,cap,Vector3.UP*sign_y)
	for i in ring.size():
		var a=ring[i-1]
		var b=ring[i]
		face(mesh,[a-u,b-u,b+u,a+u],Vector3.UP.cross(b-a).normalized())
	mesh.index()
	return mesh.commit_to_arrays()

func lathe(profile,sides):
	var mesh=SurfaceTool.new()
	mesh.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in sides:
		var a=Vector3.RIGHT.rotated(Vector3.UP,i*TAU/sides)
		var b=Vector3.RIGHT.rotated(Vector3.UP,((i+1)%sides)*TAU/sides)
		for j in range(1,profile.size()):
			var lo=profile[j-1]
			var hi=profile[j]
			var n=((a+b).normalized()*(hi[1]-lo[1])+Vector3.UP*(lo[0]-hi[0])).normalized()
			var pts=[a*lo[0]+Vector3.UP*lo[1]]
			if lo[0]>0.:pts.append(b*lo[0]+Vector3.UP*lo[1])
			pts.append(b*hi[0]+Vector3.UP*hi[1])
			if hi[0]>0.:pts.append(a*hi[0]+Vector3.UP*hi[1])
			face(mesh,pts,n)
	mesh.index()
	return mesh.commit_to_arrays()

func chamfer():
	var mesh=SurfaceTool.new()
	mesh.begin(Mesh.PRIMITIVE_TRIANGLES)
	var axes=[Vector3.RIGHT,Vector3.UP,Vector3.BACK]
	for i in 3:
		var a=axes[i]
		var b=axes[(i+1)%3]
		var c=axes[(i+2)%3]
		for s in [-1,1]:
			var x=a*s
			face(mesh,[x*.5+(b+c)*.415,x*.5+(b-c)*.415,x*.5-(b+c)*.415,x*.5+(c-b)*.415],x)
			for t in [-1,1]:
				var y=b*t
				var p=x*.5+y*.415
				var q=x*.415+y*.5
				face(mesh,[p+c*.415,q+c*.415,q-c*.415,p-c*.415],(x+y).normalized())
				if i==0:
					for u in [-1,1]:
						var z=c*u
						face(mesh,[p+z*.415,q+z*.415,(x+y)*.415+z*.5],(x+y+z).normalized())
	mesh.index()
	return mesh.commit_to_arrays()

func face(mesh,points,n):
	if (points[1]-points[0]).cross(points[2]-points[0]).dot(n)>0.:points.reverse()
	for i in range(2,points.size()):
		for j in [0,i-1,i]:
			mesh.set_normal(n)
			mesh.add_vertex(points[j])

# Latches, strapped corner guards, recessed vents and feet, batched with the case.
func trim_case(x,z,w,h,d,led):
	part(x,.055,z,w+.14,.09,d+.14,Color("060b12"),BEVEL)
	for side in [-1,1]:
		var face_z=z+side*(d*.5+.021)
		part(x,h*.47,face_z,w*.56,h*.56,.046,BLACK,BEVEL)
		for j in 3:
			part(x,h*(.33+.11*j),face_z+side*.032,w*.41,.032,.025,EDGE)
		part(x,h*.72,face_z+side*.035,w*.25,.047,.036,led)
		var px=x+side*w*.38
		part(px,h+.038,z,.105,.083,d*1.03,EDGE,BEVEL)
		for s in [-1,1]:
			var pz=z+s*(d*.5+.035)
			part(px,h*.5,pz,.127,h,.086,BLACK,BEVEL)
			part(px,h*.72,pz+s*.04,.175,.18,.078,STEEL,BEVEL)
			part(px,h*.72,pz+s*.09,.072,.065,.023,GOLD,1,2)
			part(px,h+.084,z+d*.35*s,.064,.034,.064,BLACK,1)

func segment(start,end,width,color):
	var v=end-start
	var p=(start+end)*.5
	part(p.x,p.y,p.z,width,width,v.length()+.02,color,0,0,Basis.looking_at(v,Vector3.UP))

func part(x,y,z,w,h,d,col,shape=0,axis=0,orientation=null):
	var a=shapes[shape]
	var rot=[Basis.IDENTITY,Basis(Vector3.FORWARD,PI/2),Basis(Vector3.RIGHT,PI/2)][axis]
	var b=rot.scaled(Vector3(w,h,d)) if orientation==null else orientation*Basis.from_scale(Vector3(w,h,d))
	var c=col.srgb_to_linear()
	c.a=1. if col in [ICE,PINK,GOLD,Color.WHITE,Color("95ff45")] else 0.
	var normal_basis=b.inverse().transposed()
	for i in a[Mesh.ARRAY_INDEX]:
		var normal=(normal_basis*a[Mesh.ARRAY_NORMAL][i]).normalized()
		var tangent=normal.cross(Vector3.UP if abs(normal.y)<.95 else Vector3.BACK).normalized()
		var pos=Vector3(x,y,z)+b*a[Mesh.ARRAY_VERTEX][i]
		batch.set_uv2(Vector2(joint,0))
		batch.set_color(c)
		batch.set_normal(normal)
		batch.set_tangent(Plane(tangent,1.))
		batch.set_uv(Vector2(pos.dot(tangent),pos.dot(normal.cross(tangent)))*.42)
		batch.add_vertex(pos)
func bake(key):
	if !models.has(key):
		batch.set_material(material)
		batch.index()
		models[key]=batch.commit()
		batch.begin(Mesh.PRIMITIVE_TRIANGLES)
	return models[key]
func finish(parent,key):
	bake(key)
	var node=MeshInstance3D.new()
	node.mesh=models[key]
	if key.begins_with("body") or key.begins_with("walker") or key.begins_with("relic_") or key in ["operator_leg","shoe","carbono","titanio"]:node.material_override=suit
	if key=="shadow":node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(node)
	return node
func actor(parent,kind):
	var c=[ICE,PINK,GOLD,Color("50ffa6"),Color("bf6eff"),GOLD][kind]
	var armor=[Color("647883"),Color("91394e"),Color("d88031"),Color("098765"),Color("9151bf"),Color("c93439")][kind]
	var body="body"+str(kind)
	if !models.has(body):pilot.body(kind,armor,c)
	var torso=finish(parent,body)
	if models.has("full_body"):torso.material_override=null
	var firearm="gun"+str(kind)
	if !models.has(firearm):pilot.rifle(c)
	var weapon=finish(torso,firearm)
	prepare_shadow()
	var shadow=finish(parent,"shadow")
	shadow.position.y=.055
	if kind==0:shadow.scale=Vector3(.75,1.,.69)
	var feet=[]
	for s in [-1,1]:
		if models.has("full_body"):
			# Empty carriers keep equipment and IK sockets off the rendered body.
			var socket=MeshInstance3D.new()
			parent.add_child(socket)
			feet.append(socket)
			continue
		var part="leg0" if s<0 else "leg1"
		if !models.has(part):part="operator_leg"
		if !models.has(part):
			joint=4
			pilot.leg()
			joint=0
		var foot=finish(parent,part)
		foot.material_override=suit
		foot.position.z=s*.25
		feet.append(foot)
	return [torso,feet[0],feet[1],weapon]
func tower(parent,x,z,style,lot):
	var neon=[ICE,PINK,GOLD][style]
	var key="tower"+str(style)
	if !models.has(key):
		var h=5.+style*1.2
		part(0,h*.5,0,11,h,10,BLACK)
		# Recessed service bays on the back lane and louvres above the windows.
		for bay in 5:
			var bay_x=2.1*(bay-2)
			part(bay_x,h*.5,-5.09,2.02,h-.32,.28,STEEL,BEVEL)
			part(bay_x,h*.55,-5.23,1.86,h*.72,.18,BLACK,BEVEL)
			for j in 5:
				part(bay_x,h-.89-.43*j,-5.35,1.58,.26,.1,neon if (bay+style+j*2)%5==0 else EDGE)
				part(bay_x,h-.72-.43*j,-5.46,1.79,.053,.42,STEEL)
			part(bay_x,.84,-5.33,1.65,1.16,.29,BLACK,BEVEL)
			for j in 4:part(bay_x,.55+j*.17,-5.49,1.22,.051,.08,EDGE)
		for side in [-1,1]:
			for j in 5:
				var bay_z=(j-2)*1.85
				part(side*5.56,h-1.09,bay_z,.45,.105,1.79,EDGE,BEVEL)
				part(side*5.56,h*.5,bay_z-.86,.18,h-.33,.126,BLACK)
				part(side*5.55,.78,bay_z,.17,1.18,1.45,BLACK,BEVEL)
				part(side*5.65,.89,bay_z,.055,.068,1.18,neon if j==style else EDGE)
			for j in 7:
				var u=j*.56
				segment(Vector3(side*(1.2+u),h-.25-.85*sin(u*.8),5.4),Vector3(side*(1.76+u),h-.25-.85*sin((u+.56)*.8),5.4),.055,BLACK)
			for j in 3:
				var trim_x=side*(1.94+j*1.05)
				if style==0:
					part(trim_x,2.6,5.78,.044,.64,.044,BLACK)
					pilot.pad(Vector3(trim_x,2.31,5.78),Vector3(.443,.635,.443),GOLD)
					for u in [-1,1]:part(trim_x,2.31+u*.26,5.78,.315,.077,.315,BLACK,1)
				elif style==1:
					part(trim_x,1.65,5.38,.35,1.98,.35,EDGE,1)
					part(trim_x,1.65,5.38,.37,1.41,.37,ICE,1)
				else:
					part(trim_x,1.58,5.37,.77,2.33,.35,BLACK,BEVEL)
					for u in 6:part(trim_x,1.+u*.23,5.56,.53,.077,.06,neon if j==u%3 else EDGE)

		for side in [-1,1]:
			part(side*5.32,h*.5,0,.4,h,10.05,STEEL)
			part(side*5.51,1.6,0,.1,.15,9,neon)
			for k in 5:
				part(side*5.51,h-.7,k*1.85-3.7,.09,.35,1.45,neon if k%3 else STEEL)
			part(side*4.7,h*.5,5,.4,h,.34,EDGE)
			part(side*4.7,h*.5,5.19,.15,h-.6,.05,neon)
			part(side*3,1.6,5.03,2.5,2.7,.1,STEEL,BEVEL)
			for k in 7:part(side*3,.42+k*.35,5.1,2.34,.19,.13,BLACK)
			part(side*3,3.1,5.22,2.95,.16,.52,neon)
		part(0,1.5,5.03,2.5,3,.16,STEEL)
		part(0,1.4,5.14,2.2,2.8,.1,BLACK)
		# Illuminated display cases, canopies and a projecting shop sign.
		for side in [-1,1]:
			for row in 3:
				for column in 4:
					part(side*(2.06+column*.62),.8+row*.65,5.21,.43,.29,.08,neon if (column+row+style)%3 else STEEL)
			part(side*3,2.88,5.45,2.9,.12,.92,BLACK,BEVEL)
			part(side*3,2.92,5.91,2.94,.09,.07,neon)
		part(0,3.64,5.22,4.6,.91,.19,BLACK,BEVEL)
		part(0,3.18,5.34,4.54,.055,.07,neon)
		for k in 11:part(k-5,h-.85,5.03,.74,.49,.08,neon if (k+style)%4 else STEEL)
		# Facade conduits, service strips and recessed access panels.
		for side in [-1,1]:
			for k in 2:
				part(side*(4.18+k*.18),1.64,5.17,.115,3.28,.12,EDGE if k else STEEL,1)
				part(side*5.55,2.22+k*.27,0,.17,.17,9.7,STEEL,1,2)
			for i in 4:
				part(side*5.56,1.26,i*2.4-3.6,.15,1.84,.15,EDGE)
				part(side*4.26,.5+i*.8,5.25,.44,.08,.08,BLACK)
			part(side*.83,1.28,5.245,.055,2.45,.09,neon)
			part(side*.39,1.82,5.25,.54,.64,.07,STEEL)
			part(side*.39,1.82,5.3,.42,.48,.04,BLACK)
			part(side*.39,1.92,5.34,.28,.07,.04,neon)
			for k in 5:part(side*(1.94+.51*k),2.98,5.46,.16,.08,.82,STEEL)
		part(0,1.4,5.25,.05,2.68,.08,EDGE)
		part(0,h,0,11.2,.25,10.2,STEEL)
		part(0,h+.14,0,10.6,.15,9.6,BLACK)
		for k in 3:
			part(-3,h+.5,k*2-2,2,.66,1.8,STEEL)
			part(-3,h+.88,k*2-2,1.52,.15,1.52,BLACK,1)
			part(-3,h+.98,k*2-2,.46,.12,.46,neon,1)
			part(2+k,h+.5,0,.55,.55,9,STEEL,1,2)
			for s in [-1,1]:part(2+k,h+.5,s*3,.65,.65,.24,EDGE,1,2)
		for side in [-1,1]:
			part(0,h+.27,side*4.72,10.45,.2,.18,EDGE)
			part(side*5.16,h+.27,0,.18,.2,9.5,STEEL)
			for k in 4:
				part(.03,h+.25,side*(.64+k*1.1),1.66,.09,.96,STEEL)
				part(.03,h+.31,side*(.64+k*1.1),1.43,.07,.72,BLACK)
		for i in 3:
			for j in range(-2,3):part(-3+j*.24,h+1.05,i*2-2,.055,.06,1.36,EDGE)
		part(-4.71,h+1.18,3.8,.1,2.2,.1,EDGE,1)
		part(-4.71,h+2.31,3.8,.16,.17,.16,PINK)
	var node=finish(parent,key)
	node.position=Vector3(x,0,z)
	var signboard=Label3D.new()
	signboard.text=[parent.gear.FOOD,parent.gear.HEALTH,parent.gear.TECH][style]
	signboard.font_size=60
	signboard.pixel_size=.01
	signboard.modulate=neon
	signboard.position=Vector3(0,3.66,5.38)
	node.add_child(signboard)
	var pos=Vector2(x,z)
	var room=interior(parent,style,neon)
	room.position=node.position
	if !metropolis.meshes.is_empty():metropolis.shop(node,style,lot)
	var holo_key="holo"+str(style)
	if !models.has(holo_key):
		if style==1:
			part(0,0,0,1.65,.48,.48,ICE)
			part(0,0,0,.48,1.65,.48,ICE)
		elif style==0:
			part(0,-.26,0,1.5,.74,1.5,ICE,1)
			for j in 3:part(j*.38-.38,.52,0,.11,.65,.11,ICE)
		else:
			part(0,0,0,1.3,1.3,1.3,ICE)
			for j in 4:part(j*.34-.51,0,0,.1,1.8,.2,ICE)
		var shader_mat=ShaderMaterial.new()
		shader_mat.shader=preload("res://holo.gdshader")
		shader_mat.set_shader_parameter("tint",neon)
		batch.set_material(shader_mat)
		models[holo_key]=batch.commit()
		batch.begin(Mesh.PRIMITIVE_TRIANGLES)
	var holo=finish(node,holo_key)
	holo.position=Vector3(-3,4.36,5.92)
	holo.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.blocks.append([node,pos,5.+style*1.2,signboard.text,room,holo])
	parent.obstacle(pos+Vector2(0,-3.25),Vector2(11,3.5),true)
	for side in [-1,1]:
		parent.obstacle(pos+Vector2(side*4.75,0),Vector2(1.5,7),true)
		parent.obstacle(pos+Vector2(side*3.48,4.75),Vector2(4.04,.5),true)
		parent.obstacle(pos+Vector2(side*5.32,4),Vector2(.36,1.5),true)
func plaza(w,x,z):
	# Sheltered transit islands leave both axes clear for walking.
	if !models.has("platform"):
		for side in [-1,1]:
			part(side*1.84,1.52,0,.19,3.04,.26,STEEL,BEVEL)
			part(side*1.84,1.77,.14,.06,2.12,.04,ICE)
			part(side*1.45,.26,.52,.13,.52,.69,STEEL,BEVEL)
		for j in 4:part(0,.58,.24+j*.18,3.42,.095,.15,EDGE,BEVEL)
		for j in 3:part(0,.8+j*.19,.13,3.42,.15,.1,STEEL,BEVEL)
		part(0,3,.28,4.51,.19,2.06,BLACK,BEVEL)
		part(0,2.94,1.31,4.21,.06,.06,GOLD)
		for j in 7:part(-1.89+j*.63,3.12,.28,.58,.06,1.87,STEEL,BEVEL)
	var shelter=finish(w,"platform")
	w.city.shelters.append(shelter)
	shelter.position=Vector3(x,0,z)
	w.obstacle(Vector2(x,z+.41),Vector2(3.9,1.08),true)
	w.net.address.sign_at(shelter,"07    /    TRANSIT",Vector3(0,2.32,.22),ICE,.004)
	if !metropolis.meshes.is_empty():
		metropolis.prop(shelter,"panel",Vector3(0,1.91,0),0.,19.).scale=Vector3(2.3,1.,1.)
		metropolis.prop(w,"vendor",Vector3(x+3.46,0,z+.3))
		w.obstacle(Vector2(x+3.46,z+.3),Vector2(1.14,1.01),true)

func foundation():
	if !models.has("foundation"):
		part(0,.08,0,11.12,.16,10.12,STEEL)
		part(0,.17,0,10.7,.04,9.7,BLACK)
		for side in [-1,1]:
			part(0,.23,side*4.93,10.8,.09,.1,PINK)
	return bake("foundation")

func district(parent):
	var city=parent.get_node("Distrito07")
	# Runtime replaces only the preview of animated bridges, seeded sectors and floor.
	if city.has_node("Referencia"):city.get_node("Referencia").free()
	var lots=city.get_node("Quadras")
	var bases=[]
	for lot in lots.get_children():
		if !lot.has_meta("style"):continue
		var style=lot.get_meta("style")
		var at=city.transform*lots.transform*lot.position
		if style<0:plaza(parent,at.x,at.z)
		else:
			tower(parent,at.x,at.z,style,lot)
			bases.append(Transform3D(Basis.IDENTITY,Vector3(at.x,0,at.z)))
		lot.free()
	# Rebuild a single batch from the edited shop positions at startup.
	var floors=MultiMesh.new()
	floors.transform_format=MultiMesh.TRANSFORM_3D
	floors.mesh=foundation()
	floors.instance_count=bases.size()
	for i in bases.size():floors.set_instance_transform(i,bases[i])
	var pads=MultiMeshInstance3D.new()
	pads.name="BasesLojas"
	pads.multimesh=floors
	parent.add_child(pads)
	for s in [-1,1]:
		for t in [-1,1]:
			for i in 3:parent.obstacle(Vector2(s*(6+16*i),t*4),Vector2(1.06,.68),false)
	if !models.has("world"):
		for s in [-1,1]:
			for t in [-1,1]:
				for i in 3:
					var x=s*(6+16*i)
					var z=t*4
					part(x,.44,z,1.06,.88,.68,BLACK,BEVEL)
					part(x,.63,z,.95,.69,.61,STEEL,BEVEL)
					part(x,1.,z,.99,.07,.65,EDGE,BEVEL)
					for side in [-1,1]:
						part(x,.78,z+side*.31,.69,.058,.04,ICE)
						for j in 3:part(x,.35+j*.1,z+side*.31,.63,.05,.04,BLACK)
			# Broken kerbs leave a level crossing at the mouth of every shop.
			for j in range(-22,23):
				var x=j*2
				if abs(x)%16 in [10,12] or abs(x)<2:continue
				part(x,.04,s*3.49,1.96,.08,.19,EDGE,BEVEL)
				part(x,.085,s*3.49,1.58,.016,.083,GOLD if j%3==0 else BLACK)
			for i in range(-13,14):
				part(i*4,.64,s*42,3.94,1.28,1,STEEL)
				part(i*4,1.3,s*42,3.52,.08,.19,GOLD)
			for x in [11,27,43]:
				for j in range(-4,5):
					part(s*x,.036,j*.7,2.25,.014,.32,EDGE)
	if metropolis.meshes.is_empty():finish(parent,"world")
	else:
		var avenue=city.get_node("Avenida")
		avenue.get_node("Base").find_children("*","MeshInstance3D",true,false)[0].mesh=models.world
		metropolis.bind_scene(avenue,material)
	# One instanced drain cassette per service bay with open slats and exposed bus.
	if !models.has("grate"):
		part(0,.009,0,1.54,.012,.464,BLACK,BEVEL)
		for s in [-1,1]:
			part(0,.025,s*.212,1.57,.043,.058,EDGE,BEVEL)
			part(0,.018,s*.098,1.41,.012,.025,GOLD)
			for t in [-1,1]:part(.723*t,.051,.208*s,.058,.026,.058,STEEL,1)
		for i in 15:part((i-7)*.103,.039,0,.058,.035,.39,STEEL)
	var grates=MultiMesh.new()
	grates.transform_format=MultiMesh.TRANSFORM_3D
	grates.mesh=bake("grate")
	grates.instance_count=24
	for i in 24:
		var x=(1 if i%2 else -1)*(10+8*(i/4))
		var z=3.82 if i%4<2 else -3.82
		grates.set_instance_transform(i,Transform3D(Basis.IDENTITY,Vector3(x,0,z)))
	var drains=MultiMeshInstance3D.new()
	drains.multimesh=grates
	drains.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(drains)
	var steam=MultiMeshInstance3D.new()
	var vents=MultiMesh.new()
	vents.transform_format=MultiMesh.TRANSFORM_3D
	vents.mesh=QuadMesh.new()
	vents.mesh.size=Vector2(1.35,2.)
	vents.instance_count=6
	for i in 6:
		var tr=grates.get_instance_transform(i*4+i%4)
		tr.origin.y=1.04
		vents.set_instance_transform(i,tr)
	steam.multimesh=vents
	steam.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	steam.material_override=ShaderMaterial.new()
	steam.material_override.shader=preload("res://vapor.gdshader")
	steam.material_override.set_shader_parameter("grain",parent.lighting.surface_map)
	steam.material_override.set_shader_parameter("tint",Color("d1a578"))
	drains.add_child(steam)
	parent.lighting.steam=steam

func vehicle(parent,style):
	var key="car"+str(style)
	if !models.has(key):
		var paint=[Color("286480"),Color("923867"),Color("bf772d")][style]
		# Longitudinal rings form the nose, belt line and tapered glasshouse.
		var axis=Basis(Vector3.FORWARD,PI/2)
		var rear=[-1.04,-.83,-1.32][style]
		pilot.contour([[-1.87,.12,.57,.0],[-1.78,.215,.726,0.],[-1.29,.254,.801,-.01],[-.42,.216,.769,0.],[.79,.223,.767,0.],[1.26,.239,.804,.0],[1.72,.188,.747,.031],[1.87,.105,.603,.068]],paint,Vector3(0,.413,0),axis,24)
		pilot.contour([[-1.55,.047,.49,.0],[rear,.32,.66,-.06],[-.31,.37,.692,-.087],[.27,.327,.67,-.08],[.92,.048,.547,.0]],Color("142e42"),Vector3(0,.562,0),axis,24)
		pilot.contour([[rear-.12,.018,.354,.051],[rear+.02,.053,.447,.01],[-.42,.064,.482,0.],[.17,.055,.425,.012],[.34,.021,.347,.048]],paint,Vector3(0,.965,0),axis,20)
		for side in [-1,1]:
			pilot.sleeve(Vector3(rear,.928,.386*side),Vector3(.24,.936,.38*side),.035,.029,paint)
		part(0,.215,0,3.52,.132,1.39,BLACK,BEVEL)
		for s in [-1,1]:
			part(1.799,.458,.464*s,.115,.073,.362,Color.WHITE,BEVEL)
			part(-1.827,.46,.428*s,.104,.076,.455,PINK,BEVEL)
			part(0,.268,.712*s,1.86,.037,.041,ICE,BEVEL)
			pilot.pad(Vector3(.54,.714,.785*s),Vector3(.218,.112,.24),paint)
			pilot.sleeve(Vector3(.222,.947,s*.393),Vector3(.85,.58,s*.57),.038,.048,paint)
			pilot.sleeve(Vector3(rear,.908,s*.41),Vector3(-1.47,.589,s*.586),.055,.086,paint)
			pilot.sleeve(Vector3(-.34,.947,s*.402),Vector3(-.39,.56,s*.697),.047,.061,BLACK)
			for u in [-1,1]:
				part(u*1.18,.28,.71*s,.56,.56,.18,BLACK,1,2)
				part(u*1.18,.28,.81*s,.32,.32,.04,EDGE,1,2)
				pilot.pad(Vector3(u*1.18,.546,s*.605),Vector3(.937,.226,.43),paint)
			part(s*1.812,.36,0,.12,.216,1.26,BLACK,BEVEL)
			part(s*1.793,.212,0,.185,.062,1.45,EDGE,BEVEL)
		if style==2:
			part(-.4,1.064,0,.29,.126,.68,BLACK,BEVEL)
			part(-.4,1.129,0,.236,.066,.59,GOLD,BEVEL)
		elif style==0:
			for j in 5:part(-1.32+j*.113,.705+.054*j,0,.073,.044,.933,BLACK,BEVEL)
		for j in 4:part(1.1+.115*j,.653-.012*j,0,.058,.026,.55,BLACK,BEVEL)
	var car=finish(parent,key)
	car.lod_bias=.6
	if !models.has("headlights"):
		var plane=PlaneMesh.new()
		plane.size=Vector2(8.6,2.52)
		plane.material=ShaderMaterial.new()
		plane.material.shader=preload("res://road_light.gdshader")
		models["headlights"]=plane
	var spill=finish(car,"headlights")
	spill.position.y=.064
	spill.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	spill.visibility_range_end=18.
	return car

func prepare_shadow():
	if !models.has("shadow"):
		var plane=PlaneMesh.new()
		plane.size=Vector2(2.1,1.72)
		var mat=ShaderMaterial.new()
		mat.shader=preload("res://contact.gdshader")
		plane.material=mat
		models["shadow"]=plane

func citizen(parent,style):
	prepare_shadow()
	var key="walker"+str(style)
	if !models.has(key):
		var coat=[Color("9358d6"),Color("24ba9b"),Color("e3b741")][style]
		pilot.civilian(style,coat)
	var walker=finish(parent,key)
	walker.scale=Vector3(.74,1.,.69)
	if models.has("full_body"):walker.material_override=null
	for side in [-1,1]:
		if models.has("full_body"):break
		var part="shoe0" if side<0 else "shoe1"
		if !models.has(part):part="shoe"
		if !models.has(part):
			joint=5
			pilot.sleeve(Vector3.ZERO,Vector3(.05,-.267,0),.117,.097,pilot.CLOTH)
			pilot.sleeve(Vector3(.05,-.267,0),Vector3(-.022,-.55,0),.093,.071,pilot.CLOTH)
			pilot.pad(Vector3(.045,-.526,0),Vector3(.338,.156,.186),BLACK)
			pilot.pad(Vector3(.045,-.582,0),Vector3(.347,.055,.193),STEEL)
		joint=0
		var leg=finish(walker,part)
		leg.material_override=suit
		leg.position=Vector3(0,.748,side*.14)
		leg.scale.y=1.225
		leg.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	if models.has("shadow"):
		var shade=finish(walker,"shadow")
		shade.position.y=.045
		shade.scale=Vector3(.56,1.,.5)
		shade.visibility_range_end=12.
	if models.has("full_body"):
		var bones=preload("res://puppet.gd").new(true)
		walker.add_child(bones)
		bones.attach(walker)
	return walker

func upgrades(torso,weapon):
	var pieces=[]
	part(1.08,1.47,.35,.79,.1,.26,PINK)
	part(.93,.93,.35,.37,.35,.26,BLACK)
	pieces.append(finish(weapon,"pulso"))
	part(1.68,1.19,.35,.95,.34,.34,BLACK,1,1)
	part(2.13,1.19,.35,.16,.38,.38,GOLD,1,1)
	part(.88,1.52,.35,.49,.22,.22,GOLD,1,1)
	pieces.append(finish(weapon,"orbita"))
	for tier in 2:
		for s in [-1,1]:
			var tilt=Basis(Vector3.RIGHT,-s*.36)
			pilot.pad(Vector3(-.01,1.467,.39*s),Vector3(.438,.288,.364),STEEL if tier==0 else EDGE,tilt,18)
			pilot.pad(Vector3(.013,1.489,.567*s),Vector3(.18,.055,.044),ICE if tier==0 else GOLD,tilt)
		pieces.append(finish(torso,"carbono" if tier==0 else "titanio"))
	return pieces

const STORES=[preload("res://scenes/interiores/KaiRamen.tscn"),preload("res://scenes/interiores/RiftMed.tscn"),preload("res://scenes/interiores/IonTech.tscn")]
func interior(parent,style,neon):
	if !metropolis.meshes.is_empty():
		var store=STORES[style].instantiate()
		store.get_node("Referencia").free()
		parent.add_child(store)
		store.hide()
		var counter=store.get_node("Balcao").find_children("*","MeshInstance3D",true,false)[0]
		counter.mesh=models["store"+str(style)]
		counter.material_override=shop_material
		var marker=store.get_node("Atendente")
		var seller=citizen(store,style)
		seller.transform=marker.transform
		marker.free()
		store.move_child(seller,0)
		metropolis.bind_scene(store,material)
		return store
	var key="store"+str(style)
	if !models.has(key):
		part(0,1.9,-4.85,11,3.8,.3,BLACK)
		part(0,3.58,-4.65,10.8,.12,.18,neon)
		part(0,.22,.94,7.96,.04,6.88,STEEL)
		for row in 6:
			for col in 4:
				part((col-1.5)*1.91,.245,row*1.07-1.04,1.886,.01,1.045,Color("233745") if style else Color("492f26"))
		for side in [-1,1]:
			for j in 3:
				var x=side*(.89+j*1.04)
				part(x,.725,-1.473,.978,.855,.125,BLACK,BEVEL)
				for r in 5:part(x,.444+r*.134,-1.55,.812,.062,.052,EDGE if r!=1 else neon)
				var z=j*2-2
				part(side*4.6,1.69,z,1.01,.13,1.36,BLACK,BEVEL)
				if style==0:
					pilot.contour([[0.,.137,.137,0.],[.16,.27,.27,0.],[.2,.28,.28,0.],[.196,.243,.243,0.],[.134,.022,.022,0.]],Color("dac1a0"),Vector3(x,1.4,-1.89))
					part(x,1.562,-1.89,.429,.026,.429,Color("d7551e"),1)
					for r in 3:
						part(side*4.6,1.91+r*.29,z,.85,.268,.85,Color("9f5126"),1)
						part(side*4.6,2.03+r*.29,z,.88,.041,.88,GOLD,1)
				elif style==1:
					part(side*4.6,2.39,z,.86,1.37,.86,EDGE,1)
					part(side*4.6,2.4,z,.93,1.039,.93,Color("21546a"),1)
					for r in [-1,1]:
						part(side*4.6,2.4+r*.519,z,.96,.067,.96,ICE,1)
						part(side*4.6+r*.36,2.4,z+.31,.072,1.27,.08,STEEL)
					part(x,1.44,-1.78,.51,.08,.32,BLACK,BEVEL)
					part(x,1.49,-1.78,.41,.024,.226,ICE)
				else:
					for r in 4:
						part(side*4.6,1.887+r*.284,z,.97,.261,1.29,STEEL,BEVEL)
						for t in 3:part(side*4.097,1.887+r*.284,z+.18*t,.042,.081,.075,GOLD if r==t else BLACK)
					part(x,1.49,-1.82,.79,.137,.45,EDGE,BEVEL)
					part(x,1.571,-1.82,.67,.036,.33,BLACK)
					for t in 3:part(x-.22+t*.143,1.598,-1.82,.056,.026,.22,GOLD)

		for s in [-1,1]:
			part(s*5.34,1.,0,.32,2.,10,BLACK)
			part(s*5.34,2.,0,.32,.06,10,neon)
			part(s*3.48,.54,4.85,4.04,1.08,.32,STEEL)
			part(s*3.48,1.1,4.85,4.04,.06,.32,neon)
			part(s*1.42,.23,1.8,.05,.04,6.5,neon)
			for j in 3:
				part(s*4.57,.8,j*2-2,1.1,1.42,1.87,STEEL)
				part(s*4.57,1.53,j*2-2,1.,.08,1.69,BLACK)
				for l in 3:
					part(s*4.57,1.61,j*2-2+l*.41-.42,.77,.08,.23,neon if l==j else EDGE)
		part(0,.65,-2,7,1.3,1,STEEL)
		part(0,1.34,-2,7.24,.12,1.18,BLACK)
		part(0,1.21,-1.48,6.9,.08,.08,neon)
		for j in 9:
			var x=j-4
			for row in 3:
				var y=.78+row*.92
				part(x,y,-4.25,.99,.08,.78,EDGE)
				if (j+row*2)%4==0:continue
				if style==0:
					part(x,y+.23,-4.25,.62,.36,.62,Color("b64926"),1)
					part(x,y+.41,-4.25,.58,.05,.58,GOLD,1)
				elif style==1:
					part(x,y+.37,-4.25,.55,.69,.55,STEEL,1)
					part(x,y+.41,-4.25,.58,.25,.58,neon,1)
				else:
					part(x,y+.36,-4.25,.8,.56,.53,BLACK)
					part(x,y+.36,-3.97,.68,.4,.04,neon if j%3==row else STEEL)
		part(2,1.66,-2,1.04,.61,.13,BLACK)
		part(2,1.66,-1.92,.92,.47,.04,ICE)
	var room=finish(parent,key)
	room.material_override=shop_material
	var clerk=citizen(room,style)
	clerk.position=Vector3(0,.2,-3.14)
	clerk.rotation.y=-PI/2
	room.hide()
	return room
