extends RefCounted
const ATTR=[["VIGOR","+5 vida"],["REFLEXOS","+2% movimento"],["TÉCNICA","−2% recarga"]]
const NODES=[
	["BALÍSTICA","+1 dano por tiro"],["SOBRECARGA","+3 dano da nova"],["RECUPERAÇÃO","+2 vida por abate"],
	["GATILHO","10% menos intervalo"],["PULSO","EMP dura 4 s"],["PROPULSÃO","−20% tempo do dash"],
	["PERFURAÇÃO","+2 dano por tiro"],["DETONADOR","+5 dano da granada"],["FORTALEZA","+25 vida máxima"]]
var extra_life=0
var level=1
var xp=0
var stats=[0,0,0]
var skills=[]
var points=0
var tokens=0
var alert=0.
var hint=""
func threshold():
	return level*40+60
func life():
	return 100+extra_life+stats[0]*5+(25 if 8 in skills else 0)
func snapshot():
	return [level,xp,stats,skills,points,tokens]
func restore(data):
	if data.size()!=6:return
	level=data[0]
	xp=data[1]
	stats=data[2]
	skills=data[3]
	points=data[4]
	tokens=data[5]
func gain(w,n):
	xp+=n
	w.gear.dirty=true
	while xp>=threshold():
		xp-=threshold()
		level+=1
		points+=3
		tokens+=1
		alert=3.
		w.mixer.cue("cash",-12.,1.32)
func spend(w,i):
	var old=life()
	if i<3:
		if points<=0 or stats[i]>=20:
			hint="Sem pontos de atributo" if points<=0 else "Atributo no limite"
			return
		points-=1
		stats[i]+=1
	else:
		var id=i-3
		if id in skills:return
		if id>=3 and id-3 not in skills:
			hint="Requer "+NODES[id-3][0]
			return
		if tokens<=0:
			hint="Ganhe um nível para desbloquear outra habilidade"
			return
		skills.append(id)
		tokens-=1
	w.hp+=life()-old
	hint="Melhoria aplicada"
	w.gear.apply(w)
	w.gear.dirty=true
	w.gear.flush()
	w.mixer.cue("cash",-13.)
func rect(mid,i):
	return Rect2(mid+Vector2(-465+315*(i%3),-145+int(i/3)*100),Vector2(300,74))
func paint(w):
	var m=w.size*.5
	var h=w.hud
	w.label(m+Vector2(0,-172),"%d ATRIBUTOS   •   %d HABILIDADES   /   Siga cada coluna"%[points,tokens],18,w.Y)
	for i in 12:
		var r=rect(m,i)
		var id=i-3
		var learned=id in skills
		var available=points>0 and stats[i]<20 if i<3 else tokens>0 and (id<3 or id-3 in skills)
		var tint=w.C if learned else (w.Y if available else Color("829bb6"))
		if i>=6:h.draw_line(r.get_center()-Vector2(0,63),r.get_center()-Vector2(0,37),tint,3)
		h.draw_rect(r,Color("103744") if learned else Color("15253c"))
		h.draw_rect(r,tint,false,2.)
		var info=ATTR[i] if i<3 else NODES[id]
		var suffix="   %d/20"%stats[i] if i<3 else ("   ✓" if learned else "")
		w.label(r.get_center()-Vector2(0,13),info[0]+suffix,19,tint)
		w.label(r.get_center()+Vector2(0,14),info[1],16)
		if w.pad.active and w.pad.cursor==i:h.draw_rect(r.grow(4),Color.WHITE,false,3.)
	w.label(m+Vector2(0,269),hint if hint else "Cada nível concede 3 pontos de atributo e 1 de habilidade",17,w.Y)
