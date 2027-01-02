extends RefCounted
# Source meshes are adapted offline to the collision envelopes. The importer
# generates native index LODs. Never duplicate meshes or textures per instance.
const KIT={
	"link_seat":"gaming-chair","recliner":"fabric-recliner-chair","bed":"wooden-platform-bed",
	"wardrobe":"sliding-door-wardrobe","table":"oak-dining-table","fridge":"mini-fridge",
	"lamp":"industrial-pipe-lamp","display":"desktop-computer-monitor","keyboard":"mechanical-keyboard",
	"laptop":"open-laptop-computer","desk":"standing-desk","task_seat":"executive-leather-office-chair",
	"car0":"cyberpunk-sports-car","car1":"futuristic-concept-car","car2":"futuristic-police-car",
	"air0":"futuristic-flying-car","spire0":"cyberpunk-city-building",
	"spire1":"futuristic-skyscraper","spire2":"industrial-factory-building",
	"terminal":"sci-fi-computer-terminal","vendor":"outdoor-vending-machine",
	"cabinet":"sci-fi-server-rack","reactor":"sci-fi-power-generator",
	"panel":"sci-fi-control-panel","coil":"electrical-transformer-model",
	"incubator":"laboratory-incubator","lantern":"modern-led-street-light",
	"signal":"three-lamp-traffic-light","ramen":"japanese-ramen-shop",
	"pavement":"asphalt-road-segment","drain":"cast-iron-manhole-cover"
}
const ICE=Color("50dfff")
const WARM=Color("ff9439")
var meshes={}
func load_pack(registry,models):
	for key in KIT:
		var source=registry.scene_mesh("res://art/metropolis/"+KIT[key]+".glb")
		if !source:
			push_error("Missing Mint module "+key)
			continue
		var mesh=source.duplicate()
		var src=source.surface_get_material(0)
		var mat=ShaderMaterial.new()
		mat.shader=preload("res://metropolis.gdshader")
		mat.set_shader_parameter("paint",src.albedo_texture)
		mat.set_shader_parameter("grain",src.normal_texture)
		mat.set_shader_parameter("finish_map",src.roughness_texture)
		var warm=key in ["spire2","reactor","signal","ramen","vendor","coil"]
		mat.set_shader_parameter("lamp",WARM if warm else ICE)
		var gain=.62 if key in ["spire0","reactor","terminal","lantern","cabinet","panel","signal"] else .04
		mat.set_shader_parameter("light_gain",gain)
		mat.set_shader_parameter("tint",Color("637589") if key in ["spire1","car1","incubator","terminal"] else Color("becad6"))
		mat.set_shader_parameter("asphalt",key=="pavement")
		mat.set_shader_parameter("vehicle",key.begins_with("car"))
		mesh.surface_set_material(0,mat)
		meshes[key]=mesh
		models[key]=mesh
	models.air1=meshes.air0

func prop(parent,key,at,yaw=0.,distance=24.):
	var n=MeshInstance3D.new()
	n.mesh=meshes[key]
	n.position=at
	n.rotation.y=yaw
	n.visibility_range_end=maxf(24.,distance) if key in ["panel","drain","lantern","coil","incubator"] else maxf(42.,distance)
	n.visibility_range_end_margin=1.4
	n.lod_bias=.26
	n.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(n)
	return n

func shop(outside,style,lot):
	# Keep the authored upper floors attached to the camera cutaway.
	var h=5.+style*1.2
	for item in lot.get_children():
		if !item.has_meta("module"):continue
		var upper=prop(outside,item.get_meta("module"),item.position,0.,51.)
		upper.transform=item.transform
		h=maxf(h,upper.position.y+upper.mesh.get_aabb().size.y*upper.scale.y)
	outside.set_meta("height",h)
	prop(outside,"panel",Vector3(-3.5,1.48,5.12),0.,18.)

# Preserve the edited transforms. Reuse the mobile materials and meshes for each GLB.
func bind_scene(root,alloy):
	for item in root.get_children():
		if item.has_meta("liga"):item.material_override=alloy
		if !item.has_meta("module"):continue
		var key=item.get_meta("module")
		var model=item.find_children("*","MeshInstance3D",true,false)
		if model.is_empty() or !meshes.has(key):continue
		var n=model[0]
		n.mesh=meshes[key]
		n.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		n.lod_bias=.26
		n.visibility_range_end=24. if key in ["panel","drain","lantern","coil","incubator"] else 42.
		n.visibility_range_end_margin=1.4

func machines(sector):
	for i in sector.props.size():
		var n=sector.props[i]
		if sector.kind<0:continue
		var key=[["reactor","coil"],["incubator","cabinet"],["coil","reactor"]][sector.kind][i%2]
		n.mesh=meshes[key]
		n.material_override=null
		n.lod_bias=.26
