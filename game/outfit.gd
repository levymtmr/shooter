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
    match slot:
     0:
      k.part(.025,1.81,0,.79,.43,.8,shell,2)
      k.part(.05,1.965,0,.44,.11,.46,k.BLACK)
      k.part(.05,2.03,0,.38,.045,.11,c)
      k.part(.389,1.68,0,.14,.18,.68,k.BLACK)
      k.part(.47,1.7,0,.04,.076,.63,c)
      for s in [-1,1]:
       k.part(-.06,1.68,.386*s,.37,.35,.14,shell)
       k.part(-.05,1.71,.465*s,.18,.18,.05,c,1,2)
       if tier>=2:k.part(-.16,1.99,.32*s,.12,.42,.09,c)
     1:
      for s in [-1,1]:
       k.part(.566,1.045,.457*s,.36,.36,.36,shell,2)
       k.part(.55,1.05,.46*s,.11,.38,.38,c,1,1)
       for l in 3:k.part(.68,1.15,.38*s+l*.08*s,.12,.11,.053,k.EDGE)
     2:
      k.part(.1,.16,0,.67,.31,.405,shell)
      k.part(.1,.045,0,.69,.08,.43,k.BLACK)
      k.part(.414,.2,0,.08,.12,.38,c)
      k.part(-.23,.27,0,.1,.17,.34,c)
     3:
      k.part(0,.57,0,.436,.48,.417,shell,1)
      k.part(.207,.47,0,.15,.29,.33,k.BLACK)
      k.part(.292,.5,0,.042,.072,.26,c)
      k.part(0,.62,side*.2,.29,.18,.1,k.EDGE)
     4,6:
      var s=-1 if slot==4 else 1
      k.part(.726,1.065,s*.46,.084,.25,.29,c,1,1)
      k.part(.74,1.18,s*.548,.14,.14,.14,c,2)
      k.part(.74,1.26,s*.548,.083,.055,.083,Color.WHITE)
     5:
      for j in 12:
       var angle=TAU*j/12
       k.part(.348*cos(angle),1.382,.396*sin(angle),.104,.077,.104,c,1)
      k.part(.43,1.29,0,.15,.28,.23,shell,2)
      k.part(.51,1.3,0,.079,.185,.142,c,2)
      k.part(-.38,1.38,0,.14,.29,.21,c,2)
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
