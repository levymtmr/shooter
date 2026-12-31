extends RefCounted
# Each half is a straight, a smooth lane split and a semicircular turnaround.
# The opposite half is exactly the same curve rotated by 180 degrees.
const RADIUS=4.7
const HALF_LENGTH=97.
const HALF=2.*HALF_LENGTH+PI*RADIUS
const LENGTH=2.*HALF
const COUNT=7
var cars=[]
var distances=[]
var speeds=[]
var chart=PackedVector2Array()

func point(d):
 d=fposmod(d,LENGTH)
 var signum=1. if d<HALF else -1.
 d=fposmod(d,HALF)
 if d<2.*HALF_LENGTH:
  var x=d-HALF_LENGTH
  return signum*Vector2(x,lerpf(1.92,RADIUS,smoothstep(44.,59.,abs(x))))
 var theta=(d-2.*HALF_LENGTH)/RADIUS
 return signum*Vector2(HALF_LENGTH+RADIUS*sin(theta),RADIUS*cos(theta))

func setup(w,k):
 for i in COUNT:
  cars.append(k.vehicle(w,i%3))
  distances.append(i*LENGTH/COUNT)
  speeds.append(6.)
 for i in 421:chart.append(point(LENGTH*i/420.))
 # Baked lane edges follow the same centreline used by steering.
 if !k.models.has("lane_marks"):
  for i in 420:
   var a=chart[i]
   var b=chart[i+1]
   if maxf(absf(a.x),absf(b.x))<42.:continue
   var normal=(b-a).normalized().orthogonal()
   for side in [-1,1]:
    var offset=normal*side*1.38
    k.segment(w.xyz(a+offset,.026),w.xyz(b+offset,.026),.056,k.EDGE if i%5 else k.GOLD)
   if i%6==0:
    var v=(b-a).normalized()
    for s in [-1,1]:
     k.segment(w.xyz(a+normal*.38*s,.035),w.xyz(a+v*.49,.035),.076,k.EDGE)
 k.finish(w,"lane_marks").cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

func drive(dt,p,raised):
 for i in COUNT:
  var d=distances[i]
  var here=point(d)
  var dir=here.direction_to(point(d+.25))
  var gap=fposmod(distances[(i+1)%COUNT]-d,LENGTH)-5.
  var delta=p-here
  if !raised and delta.length_squared()<100.:
   var ahead=delta.dot(dir)
   if ahead>0. and absf(delta.cross(dir))<1.5:gap=minf(gap,ahead-2.65)
   # Look around the bend as well as along the current heading.
   for n in range(2,10):
    if point(d+n).distance_squared_to(p)<2.1:
     gap=minf(gap,n-2.1)
     break
  var desired=5. if abs(here.x)>HALF_LENGTH-2. else 7.
  speeds[i]=move_toward(speeds[i],minf(desired,maxf(0.,gap*1.6)),dt*8.)
  d=fposmod(d+minf(speeds[i]*dt,maxf(0.,gap)),LENGTH)
  if !raised and here.distance_squared_to(p)<16.:
   var rel=(p-point(d)).rotated(-(point(d+.15)-point(d-.15)).angle())
   if absf(rel.x)<2.35 and absf(rel.y)<1.37:d=distances[i]
  distances[i]=d
  var pos=point(d)
  cars[i].position=Vector3(pos.x,0.,pos.y)
  cars[i].rotation.y=-(point(d+.15)-point(d-.15)).angle()

# Oriented body plus clearance for the player's radius. Sweep the dash as well.
const BODY=AABB(Vector3(-2.34,-1.,-1.36),Vector3(4.68,2.,2.72))
func blocks(start,end):
 for car in cars:
  var origin=Vector2(car.position.x,car.position.z)
  if origin.distance_to(start)>3.+start.distance_to(end):continue
  var a=(start-origin).rotated(car.rotation.y)
  var b=(end-origin).rotated(car.rotation.y)
  if BODY.intersects_segment(Vector3(a.x,0,a.y),Vector3(b.x,0,b.y))!=null:
   if absf(a.x)<=2.34 and absf(a.y)<=1.36 and b.length_squared()>a.length_squared():continue
   return true
 return false
