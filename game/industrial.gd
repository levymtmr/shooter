extends RefCounted
# Shared by the four layouts. Keep the traversable floor and stair thresholds clear.
static func install(w,k):
 var rng=RandomNumberGenerator.new()
 rng.seed=1803
 var rust=Color("834e35")
 var pipe=Color("47545a")
 for s in [-1,1]:
  for t in [-1,1]:
   var z=4.85*t
   # Vent housings, fasteners, and corrugated guards
   for j in 3:
    var y=z+(j-1)*1.88
    k.part(s*8.46,.87,y,.16,1.36,1.73,k.BLACK)
    k.part(s*8.35,.87,y,.08,1.13,1.51,pipe)
    for rib in 5:k.part(s*8.29,.49+rib*.17,y,.09,.08,1.36,k.BLACK)
    for u in [-1,1]:
     k.part(s*8.39,1.4,y+u*.8,.25,2.83,.11,k.STEEL)
     k.part(s*8.27,1.91,y+u*.8,.04,.19,.13,k.EDGE)
     k.part(s*8.43,2.82,y+u*.78,.24,.23,.18,pipe)
   for j in 3:
    k.part(s*8.3,2.14+j*.19,z,.18,.18,5.99,rust if j==1 else pipe,1,2)
    for u in [-1,1]:k.part(s*8.3,2.14+j*.19,z+2.75*u,.23,.23,.17,k.EDGE,1,2)
   for u in [-1,1]:
    k.part(s*10.5,1.55,z+u*3.06,3.83,2.62,.11,k.STEEL)
    k.part(s*10.5,1.4,z+u*3.13,3.6,2.33,.12,k.BLACK)
    for l in 8:k.part(s*(8.98+.43*l),1.4,z+u*3.21,.22,2.31,.11,pipe)
   # Bundled service leads hanging from the outer wall.
   for line in 3:
    var start=Vector3(s*1.2,3.+line*.12,t*11.45)
    for i in range(1,13):
     var f=i/12.
     var end=Vector3(s*(1.2+f*12.6),3.+line*.12-(1.32+.18*line)*sin(f*PI),t*(11.45-.54*sin(f*PI)))
     k.segment(start,end,.066,k.BLACK if line!=1 else pipe)
     start=end
   # Junction box and insulated conduit loops beside each generator.
   var x=7.88*s
   var y=6.12*t
   k.part(x,.57,y,.77,1.14,1.18,k.STEEL)
   k.part(x,1.16,y,.85,.09,1.24,k.EDGE)
   k.part(x,1.23,y,.69,.08,1.07,k.BLACK)
   for j in 6:k.part(x,1.29,y-.39+j*.15,.52,.046,.07,pipe)
   for line in 2:
    var start=Vector3(x,.45,y)
    for j in range(1,14):
     var angle=j*.46
     var end=Vector3(s*(7.35+.49*cos(angle)+line*.11),.075,t*(5.86+.72*sin(angle)+line*.11))
     k.segment(start,end,.077,rust if line else k.BLACK)
     start=end
   for j in 12:
    var a=Vector3(s*rng.randf_range(2.,7.7),.048,t*rng.randf_range(7.9,10.6))
    k.segment(a,a+Vector3(rng.randf_range(-.34,.34),0,.18),rng.randf_range(.045,.134),pipe if j%2 else rust)
   # Tiered compressors over the lower void.
   for j in 2:
    var px=s*(4.8+j*6.5)
    k.part(px,-1.6,t*14.6,5.,4.,3.8,k.BLACK)
    k.part(px,.42,t*14.6,4.94,.18,3.76,pipe)
    for u in [-1,1]:
     k.part(px+u*1.15,.89,t*14.6,2.,.83,3.3,k.STEEL)
     k.part(px+u*1.15,1.31,t*14.6,1.86,.18,3.1,k.BLACK)
     for rib in 9:k.part(px+u*1.15,1.42,t*14.6-1.3+rib*.32,1.77,.055,.105,pipe)
     k.part(px+u*1.15,.83,t*12.91,1.6,.12,.07,k.GOLD)
  for j in range(-12,13):
   k.part(j*1.2,1.52,s*12,.09,.83,.09,k.EDGE)
   k.part(j*1.2,.58,s*11.38,1.12,.56,.16,k.BLACK)
  for h in [1.52,1.94]:k.part(0,h,s*12,30,.075,.09,pipe)
  for j in 3:
   k.part(s*6,.21+j*.14,0,.95,.054,.95,k.STEEL,1)
  for j in 12:
   var angle=j*TAU/12.
   k.part(s*6+.421*cos(angle),.68,.421*sin(angle),.075,.12,.075,k.EDGE)
 for spot in w.levels.SITES:
  for j in 10:
   var angle=TAU*j/10
   k.part(spot.x+cos(angle)*1.025,.103,spot.y+sin(angle)*1.025,.092,.075,.092,k.EDGE,1)
  for side in [-1,1]:
   k.part(spot.x+side*.92,.094,spot.y,.07,.071,1.07,k.STEEL)
 for i in w.dungeon.rooms.size():
  var node=k.finish(w.dungeon.rooms[i].node,"works")
  node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
