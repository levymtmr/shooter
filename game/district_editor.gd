@tool
extends Node3D

# Only the editor needs to validate the plan. Recheck after a drag or undo.
func _ready():
	if !Engine.is_editor_hint():return
	var timer=Timer.new()
	timer.wait_time=.75
	timer.timeout.connect(_check_plan)
	add_child(timer)
	timer.start()

var last_plan=[]
func _check_plan():
	var plan=[]
	for group in [$Quadras,$RuaNorte]:
		plan.append(group.transform)
		for lot in group.get_children():
			if lot is Node3D:plan.append([lot.name,lot.transform])
	if plan!=last_plan:
		last_plan=plan
		update_configuration_warnings()

func _get_configuration_warnings() -> PackedStringArray:
	var issues=PackedStringArray()
	if !has_node("Quadras") or !has_node("RuaNorte"):return issues
	var occupied={}
	var street=Rect2(-109,-41,218,82)
	for group in [$Quadras,$RuaNorte]:
		for lot in group.get_children():
			if !lot is Node3D:continue
			var transform3=group.transform*lot.transform
			var origin=transform3.origin
			var p=Vector2(origin.x,origin.z)
			if !transform3.basis.is_equal_approx(Basis.IDENTITY) or !is_zero_approx(origin.y):
				issues.append("%s • Mova só em X e Z. Mantenha Y em zero, sem girar ou redimensionar." % lot.name)
			var area=Rect2(p-Vector2(5.5,5),Vector2(11,10))
			if group==$RuaNorte:
				area=Rect2(p-Vector2(4,6),Vector2(8,6))
			elif lot.get_meta("style",0)<0:
				area=Rect2(p-Vector2(2.26,.8),Vector2(6.3,2.2))
			if !street.encloses(area):
				issues.append("%s • Fora dos limites da cidade." % lot.name)
			for other in occupied:
				if area.intersects(occupied[other]):
					issues.append("%s e %s • Lotes sobrepostos." % [other,lot.name])
			occupied[lot.name]=area
	return issues
