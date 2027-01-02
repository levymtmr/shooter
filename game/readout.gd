extends RefCounted
var bars=true
var damage=true
var events=[]
var next=0
func setup(w):
	bars=w.record.get_value("hud","bars",true)
	damage=w.record.get_value("hud","damage",true)
	for i in 24:events.append({life=0.,pos=Vector3.ZERO,text=""})
func add(w,a,amount):
	if !damage:return
	var e=events[next]
	next=(next+1)%events.size()
	e.pos=w.at(a.p,2.1*a.n.scale.y)
	e.life=.66
	e.text=str(mini(amount,a.hp))
func draw(w):
	if !damage:return
	for e in events:
		if e.life<=0.:continue
		var point=w.cam.unproject_position(e.pos)-Vector2(0,30.+(.66-e.life)*83.)
		w.label(point+Vector2(1,2),e.text,21,w.D)
		w.label(point,e.text,21,Color(1.,.83,.41,minf(1.,e.life*5.)))
func tick(dt):
	for e in events:e.life=maxf(0.,e.life-dt)
func bar(w,a):
	if !bars:return
	var pt=w.cam.unproject_position(w.at(a.p,2.1*a.n.scale.y))
	w.hud.draw_rect(Rect2(pt-Vector2(24,5),Vector2(48,8)),w.D)
	w.hud.draw_rect(Rect2(pt-Vector2(22,3),Vector2(44.*a.hp/maxi(a.max_hp,1),4)),w.R)
