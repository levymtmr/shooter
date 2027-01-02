extends RefCounted
const Relic=preload("res://relic.gd")
var pieces=[]
func setup(w,k):
	var actor=w.actors[0]
	for slot in 7:
		var variants=[]
		for tier in 4:
			var c=[k.EDGE,k.ICE,k.PINK,k.GOLD][tier]
			var shell=[k.STEEL,Color("235789"),Color("784195"),Color("be6721")][tier]
			var nodes=[]
			for side in [-1,1]:
				var parent=actor.parts[0]
				if slot in [2,3]:parent=actor.parts[1 if side<0 else 2]
				elif side<0:continue
				k.joint=4 if slot in [2,3] else (1 if slot==4 else (2 if slot==6 else 0))
				k.pilot.attachment(slot,side,shell,c)
				w.forge.trim(slot,side,tier,shell,c)
				k.joint=0
				var n=k.finish(parent,"relic_%d_%d_%d"%[slot,tier,side])
				n.hide()
				nodes.append(n)
			variants.append(nodes)
		pieces.append(variants)
func refresh(worn):
	for slot in pieces.size():
		var active=Relic.tier(worn[slot]) if worn[slot]>=0 else -1
		for tier in 4:
			for node in pieces[slot][tier]:node.visible=tier==active
