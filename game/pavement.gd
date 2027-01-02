extends MeshInstance3D

func _init():
	name="Avenue"
	gi_mode=GeometryInstance3D.GI_MODE_STATIC
	cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var surface=SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	for uv in [Vector2.ZERO,Vector2.RIGHT,Vector2.ONE,Vector2.ZERO,Vector2.ONE,Vector2.DOWN]:
		surface.set_uv(uv)
		surface.set_uv2(uv)
		surface.set_normal(Vector3.UP)
		surface.set_tangent(Plane(Vector3.RIGHT,-1.))
		surface.add_vertex(Vector3((uv.x-.5)*248.,0.,(uv.y-.5)*112.))
	mesh=surface.commit()
	mesh.lightmap_size_hint=Vector2i(992,448)
