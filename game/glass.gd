extends RefCounted
const ART=preload("res://instruments.svg")
const CYAN=Color("70eaff")
func panel(h,r):
	h.draw_texture_rect_region(ART,r.grow(5),Rect2(0,0,512,160))
func stick(h,p,delta):
	h.draw_texture_rect_region(ART,Rect2(p-Vector2.ONE*85,Vector2.ONE*170),Rect2(248,162,372,372))
	h.draw_texture_rect_region(ART,Rect2(p+delta-Vector2.ONE*32,Vector2.ONE*64),Rect2(644,180,160,160))
func control(h,p,ready,high):
	h.draw_texture_rect_region(ART,Rect2(p-Vector2.ONE*48,Vector2.ONE*96),Rect2(0,180,240,240),Color.WHITE if ready>=1. else Color("728c9f"))
	if high or ready<1.:
		h.draw_arc(p,40,-PI*.5,-PI*.5+TAU*maxf(ready,.001),48,Color("ffc675"),3.,true)
func radar(w,r):
	var h=w.hud
	var m=r.get_center()
	panel(h,r.grow(12))
	var pitch=20. if w.state!="map" else 36.
	var col=Color(.31,.85,1.,.21)
	for axis in [Vector2.RIGHT,Vector2.DOWN]:
		var step=axis*pitch
		var span=absf(r.size.dot(axis.orthogonal()))*.5
		var count=floori(r.size.dot(axis)*.5/pitch)
		for j in range(-count,count+1):
			h.draw_line(m+step*j-axis.orthogonal()*span,m+step*j+axis.orthogonal()*span,col,1.)
	var radius=r.size.y*.45
	for ring in [.5,1.]:h.draw_arc(m,radius*ring,0.,TAU,48,Color(.25,.85,1.,.34),1.)
	var angle=w.clock*1.65
	var dir=Vector2.from_angle(angle)
	h.draw_colored_polygon(PackedVector2Array([m,m+dir*radius,m+dir.rotated(-.44)*radius]),Color(.18,.85,1.,.115))
	h.draw_line(m,m+dir*radius,Color(.33,.94,1.,.48),1.5)
