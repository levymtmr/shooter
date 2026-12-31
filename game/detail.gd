extends RefCounted
# Bake trim into the same indexed surface. Actors share both versions.
var pairs={}
var streets=[]
var units=[]
var works=[]
var works_base
var elapsed=0.
const GASKET=Color("19252b")
const BRONZE=Color("ac6136")
const ALLOY=Color("88989c")
const WHITE=Color("c0ccbe")
const MOSS=Color("306962")

func combine(k,key):
 var base=k.models[key]
 var extra=k.bake(key+"_trim")
 var a=base.surface_get_arrays(0)
 var b=extra.surface_get_arrays(0)
 var indices=b[Mesh.ARRAY_INDEX]
 var offset=a[Mesh.ARRAY_VERTEX].size()
 for i in indices.size():indices[i]+=offset
 b[Mesh.ARRAY_INDEX]=indices
 for i in Mesh.ARRAY_MAX:
  if a[i]!=null:a[i]=a[i]+b[i]
 var mesh=ArrayMesh.new()
 mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,a)
 mesh.surface_set_material(0,base.surface_get_material(0))
 pairs[base]=mesh

func register(group,node,radius):
 var base=node.mesh
 group.append([node,base,pairs.get(base),radius])

func setup(w,k):
 for i in 3:
  var base="walker"+str(i)
  if !k.models.has("full_body"):
   civilian(k,i)
   combine(k,base)
  for prefix in ["tower","car"]:
   var key=prefix+str(i)
   if k.metropolis.meshes.has(key):continue
   if k.models.has(key+"_near"):pairs[k.models[key]]=k.models[key+"_near"]
   else:
    if prefix=="tower":facade(k,i)
    else:chassis(k,i)
    combine(k,key)
 for i in range(1,6):
  var base="body"+str(i)
  if !k.models.has("full_body"):
   soldier(k,i)
   combine(k,base)
  var gun=k.models["gun"+str(i)]
  gun.surface_set_material(0,k.suit)
 for n in w.city.people+w.city.vendors:
  register(streets,n,9.)
  shadow_proxy(k,n,"street_shadow")
 for n in w.city.avenue.cars:register(streets,n,12.)
 for block in w.blocks:
  register(streets,block[0],15.)
  shadow_proxy(k,block[0],"roof_shadow"+str(roundi((block[2]-5.)/1.2)))
  register(streets,block[4].get_child(0),10.)
 for i in range(1,16):
  var parts=w.actors[i].parts
  register(units,parts[0],18. if i==15 else 8.)
  if i<15:
   for n in parts:n.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
   shadow_proxy(k,parts[0],"squad_shadow")
 if k.models.has("works_near"):pairs[k.models.works]=k.models.works_near
 else:
  plant(k)
  combine(k,"works")
 works_base=k.models["works"]
 for room in w.dungeon.rooms:
  for child in room.node.get_children():
   if child is MeshInstance3D and child.mesh==k.models["works"]:works.append(child)
 for mode in 3:
  if k.models.has("regalia"+str(mode)):
   for s in ([-1,0,1] if mode==2 else [-1,1]):
    w.encounter.rig.joint(w,k,mode,s,Vector3(-.38,1.13,.33*s) if mode==2 else Vector3(-.18,1.4,s*.34))
  else:boss(w,k,mode)
  var node=k.finish(w.actors[15].parts[0],"regalia"+str(mode))
  node.material_override=k.suit
  w.encounter.armor.append(node)

func update(w,pos,dt):
 elapsed-=dt
 if elapsed>0.:return
 elapsed=.18
 var city=w.dungeon.index<0
 for row in streets if city else units:
  var n=row[0]
  if !n.is_visible_in_tree():continue
  var offset=n.global_position
  if row[2]==null:
   n.lod_bias=.34 if w.eco else (.57 if pos.distance_squared_to(Vector2(offset.x,offset.z))>row[3]*row[3] else 1.)
   continue
  var near=n.mesh==row[2]
  var range_m=row[3]+(1.6 if near else 0.)
  var wanted=!w.eco and pos.distance_squared_to(Vector2(offset.x,offset.z))<range_m*range_m
  if near!=wanted:n.mesh=row[2] if wanted else row[1]
 if !city:
  for n in works:
   if n.is_visible_in_tree():
    var base=works_base
    var target=base if w.eco else pairs[base]
    if n.mesh!=target:n.mesh=target

# Turned housings, with the seam and chamfer modeled in cross section.
func collar(k,at,normal,r,h,color,segments=24):
 var axis=Basis(Quaternion(Vector3.UP,normal))
 k.pilot.contour([[-h*.5,.001,.001,0],[-h*.5,r*.87,r*.87,0],[-h*.31,r,r,0],[h*.29,r,r,0],[h*.5,r*.86,r*.86,0],[h*.5,.001,.001,0]],color,at,axis,segments)

func civilian(k,i):
 var p=k.pilot
 var tint=[Color("755d97"),MOSS,Color("a26736")][i]
 var led=[k.PINK,k.ICE,k.GOLD][i]
 for s in [-1,1]:
  var normal=Vector3.BACK*s
  collar(k,Vector3(.018,1.516,.179*s),normal,.094,.055,GASKET)
  collar(k,Vector3(.018,1.516,.212*s),normal,.065,.026,ALLOY)
  collar(k,Vector3(.018,1.516,.229*s),normal,.032,.012,led)
  p.sleeve(Vector3(-.121,1.29,.21*s),Vector3(.089,1.169,.272*s),.032,.025,BRONZE)
  p.pad(Vector3(.006,1.245,s*.296),Vector3(.284,.206,.216),tint,Basis(Vector3.RIGHT,s*.38),22)
  k.joint=3
  for j in 4:
   k.part(.03,1.191+j*.025,.392*s,.103,.011,.014,WHITE if j==0 else GASKET)
   p.pad(Vector3(.192,.707+j*.026,.318*s),Vector3(.066,.034,.094),GASKET,Basis.IDENTITY,8)
  k.joint=0
  k.part(.044,.765,.241*s,.161,.136,.083,GASKET)
  k.part(.044,.806,.288*s,.167,.056,.026,tint)
  k.part(.044,.797,.305*s,.037,.029,.016,ALLOY)
  if i==0:
   p.sleeve(Vector3(-.105,1.63,.104*s),Vector3(.113,1.685,.096*s),.046,.025,tint)
   p.sleeve(Vector3(.053,1.364,.193*s),Vector3(.208,1.019,.124*s),.014,.01,WHITE)
  elif i==1:
   p.sleeve(Vector3(-.281,.871,.159*s),Vector3(-.281,1.334,.159*s),.082,.065,WHITE)
   for j in 3:k.part(-.281,1.+j*.12,.159*s,.176,.035,.171,led if j==1 else GASKET,1)
  else:
   p.pad(Vector3(-.273,1.163,.152*s),Vector3(.326,.379,.216),tint,Basis.IDENTITY,18)
   k.part(-.417,1.155,.152*s,.05,.309,.064,GASKET)
 if i==0:
  p.contour([[-.156,.15,.187,0],[-.054,.202,.217,0],[.05,.227,.209,0],[.133,.16,.158,0],[.164,.003,.003,0]],tint,Vector3(-.051,1.558,0),Basis.IDENTITY,32)
 elif i==1:
  p.pad(Vector3(.151,1.601,0),Vector3(.202,.048,.357),WHITE,Basis.IDENTITY,24)
  for dims in [Vector2(.115,.036),Vector2(.036,.115)]:k.part(-.351,1.096,0,.025,dims.x,dims.y,led)
 else:
  p.pad(Vector3(.031,1.615,0),Vector3(.414,.194,.396),tint,Basis.IDENTITY,32)
  p.pad(Vector3(.145,1.589,0),Vector3(.349,.045,.445),ALLOY,Basis.IDENTITY,24)
  collar(k,Vector3(.199,1.629,0),Vector3.RIGHT,.054,.089,GASKET)
  collar(k,Vector3(.247,1.629,0),Vector3.RIGHT,.041,.014,led)
 for j in 4:k.part(.24,1.413+j*.015,0,.022,.007,.134,ALLOY)
 k.part(.239,1.52,0,.014,.016,.188,led)

func soldier(k,i):
 var p=k.pilot
 var shell=[Color("964742"),BRONZE,MOSS,Color("674b8e"),Color("9c3830")][i-1]
 var led=[k.PINK,k.GOLD,k.ICE,k.PINK,k.GOLD][i-1]
 for s in [-1,1]:
  var normal=Vector3.BACK*s
  var shoulder=Vector3(-.023,1.449,(.614 if i in [2,5] else .548)*s)
  for layer in 3:
   collar(k,shoulder+normal*.024*layer,normal,.117-layer*.027,.035,[GASKET,ALLOY,led][layer])
  for j in 5:
   var a=TAU*j/5
   k.part(shoulder.x+.092*cos(a),1.449+.092*sin(a),shoulder.z+s*.024,.023,.023,.028,BRONZE)
  for j in 3:
   var x=-.134+j*.112
   p.pad(Vector3(x,.986,.292*s),Vector3(.109,.218,.098),shell,Basis.IDENTITY,14)
   k.part(x,1.027,.338*s,.098,.047,.017,GASKET)
   k.part(x,1.019,.351*s,.031,.028,.014,ALLOY)
  p.sleeve(Vector3(.028,1.505,.269*s),Vector3(.286,1.326,.209*s),.041,.028,GASKET)
  if i==1:
   p.sleeve(Vector3(.096,1.829,.123*s),Vector3(.258,1.761,.139*s),.044,.022,shell)
   k.part(.212,1.718,.147*s,.091,.024,.034,led)
  elif i in [2,5]:
   p.sleeve(Vector3(-.291,1.112,.315*s),Vector3(-.294,1.685,.315*s),.103,.086,shell)
   for j in 5:k.part(-.294,1.374+j*.056,.315*s,.207,.036,.206,GASKET if j%2 else ALLOY,1)
   for j in 4:
    p.pad(Vector3(-.065,1.388-j*.072,s*(.554-.018*j)),Vector3(.33,.136,.183),shell,Basis(Vector3.RIGHT,s*.45),18)
  elif i==3:
   for j in 3:
    p.sleeve(Vector3(-.263,1.171+j*.099,.254*s),Vector3(-.524,1.382+j*.117,.319*s),.056,.023,ALLOY if j==1 else shell)
   p.pad(Vector3(.103,1.823,.095*s),Vector3(.254,.068,.147),shell)
  else:
   p.sleeve(Vector3(-.146,1.76,.079*s),Vector3(-.372,2.023,.126*s),.038,.009,ALLOY)
   collar(k,Vector3(.257,1.765,.103*s),Vector3.RIGHT,.066,.109,GASKET)
   collar(k,Vector3(.313,1.765,.103*s),Vector3.RIGHT,.02,.017,led)
 for j in 5:k.part(.313,1.622+j*.019,0,.033,.012,.09+j*.01,ALLOY if j%2 else GASKET)

func boss(w,k,mode):
 var p=k.pilot
 var led=[k.GOLD,k.ICE,Color("95ff45")][mode]
 p.head=true
 p.pad(Vector3(.06,1.9,0),Vector3(.53,.24,.49),[BRONZE,WHITE,MOSS][mode],Basis.IDENTITY,24)
 if mode==1:
  p.pad(Vector3(.31,1.774,0),Vector3(.16,.24,.45),GASKET)
  p.pad(Vector3(.39,1.78,0),Vector3(.045,.19,.041),led)
 elif mode==2:
  for s in [-1,1]:
   collar(k,Vector3(.32,1.65,.142*s),Vector3.RIGHT,.105,.18,GASKET)
   collar(k,Vector3(.41,1.65,.142*s),Vector3.RIGHT,.067,.027,led)
 else:
  p.pad(Vector3(.323,1.777,0),Vector3(.103,.122,.406),GASKET)
  p.pad(Vector3(.376,1.776,0),Vector3(.018,.017,.348),led)
  for i in 5:p.pad(Vector3(.343,1.664,(i-2)*.05),Vector3(.079,.108,.029),BRONZE)
 p.head=false
 if mode!=2:
  for j in 3:
   collar(k,Vector3(.327+j*.03,1.37,0),Vector3.RIGHT,.158-.044*j,.059,[GASKET,ALLOY,led][j],36)
 k.bake("regalia"+str(mode))
 if mode==2:
  # Three segmented necks with independent jaw plates and intake filters.
  for s in [-1,0,1]:
   var base=Vector3(-.38,1.13,.33*s)
   var tip=Vector3(.17,2.41-.43*abs(s),.87*s)
   for j in 8:
    var t=(j+1.)/8.
    var pt=Vector3(-.38,1.13,.33*s).lerp(tip,t)+Vector3(-.47,.16,.14*s)*sin(t*PI)
    p.sleeve(base,pt,.147,.139,MOSS)
    collar(k,pt,(pt-base).normalized(),.157,.065,BRONZE if j%2 else GASKET,16)
    base=pt
   p.pad(tip,Vector3(.69,.36,.42),MOSS,Basis.IDENTITY,24)
   p.pad(tip+Vector3(.07,-.21,0),Vector3(.56,.15,.32),ALLOY,Basis.IDENTITY,20)
   collar(k,tip+Vector3(.35,0,0),Vector3.RIGHT,.124,.13,GASKET)
   collar(k,tip+Vector3(.42,0,0),Vector3.RIGHT,.047,.035,led)
   for z in [-1,1]:
    collar(k,tip+Vector3(.17,.06,.185*z),Vector3.BACK,.05,.07,ALLOY)
    p.sleeve(tip+Vector3(-.15,.08,z*.11),tip+Vector3(-.43,.34,z*.28),.095,.009,BRONZE)
   w.encounter.rig.joint(w,k,mode,s,Vector3(-.38,1.13,.33*s))
  return
 for s in [-1,1]:
  if mode==0:
   for i in 5:
    var pt=Vector3(-.13,1.32+i*.13,.78*s)
    p.pad(pt,Vector3(.61,.095,.16),BRONZE,Basis(Vector3.BACK,.26),16)
    collar(k,pt+Vector3(.29,.07,0),Vector3.RIGHT,.034,.061,k.GOLD if i==4 else GASKET,16)
   # Twin exhaust stacks and hydraulic shoulder yokes.
   var pos=Vector3(-.285,1.801,.512*s)
   collar(k,pos,Vector3.UP,.169,.752,BRONZE,40)
   for j in 6:collar(k,pos+Vector3.UP*(.04+j*.066),Vector3.UP,.194,.044,GASKET,32)
   collar(k,pos+Vector3.UP*.382,Vector3.UP,.122,.021,led)
   for j in 4:
    p.pad(Vector3(-.021,1.606-j*.087,(.56+.033*j)*s),Vector3(.599,.24,.378),Color("923d2d") if j%2 else BRONZE,Basis(Vector3.RIGHT,s*.37),28)
   for j in 3:
    p.sleeve(Vector3(-.212+j*.105,1.697,.633*s),Vector3(-.25+j*.105,1.88,.727*s),.069,.031,ALLOY)
   # Shoulder pistons follow the yoke. The visor stays on the helmet.
   p.sleeve(Vector3(.135,1.288,.646*s),Vector3(.23,1.553,.595*s),.047,.036,GASKET)
   p.sleeve(Vector3(.226,1.548,.595*s),Vector3(.204,1.665,.533*s),.023,.021,ALLOY)
  else:
   for j in 12:
    var theta=(j+.5)*PI/12
    var pt=Vector3(-.49,1.89+.65*cos(theta),.65*s*sin(theta))
    collar(k,pt,Vector3.RIGHT,.072,.11,k.ICE if j%3 else ALLOY,16)
   for j in 5:
    var root=Vector3(-.254,1.174+j*.081,.362*s)
    var end=Vector3(-.558,1.438+j*.203,(1.162-.107*j)*s)
    p.sleeve(root,end,.114,.018,Color("31607f"))
    p.sleeve(root+Vector3(.069,0,0),end,.036,.008,led)
   p.sleeve(Vector3(-.04,1.735,.137*s),Vector3(-.18,2.128,.284*s),.082,.014,ALLOY)
   for j in 4:
    p.pad(Vector3(-.084,1.461-j*.121,.563*s),Vector3(.38,.188,.137),GASKET,Basis(Vector3.BACK,.43),24)
  w.encounter.rig.joint(w,k,mode,s,Vector3(-.18,1.4,s*.34))

func fan(k,center,radius,axis,led):
 var rot=Basis(Quaternion(Vector3.UP,axis))
 for j in 3:
  collar(k,center+axis*radius*j*.067,axis,radius*(1.-j*.092),radius*.109,[GASKET,ALLOY,GASKET][j],36)
 for j in 10:
  var turn=rot*Basis(Vector3.UP,j*TAU/10.)
  var pt=center+turn*Vector3(.465,.213,0)*radius
  k.part(pt.x,pt.y,pt.z,.604*radius,.061*radius,.195*radius,Color("46555a"),0,0,turn*Basis(Vector3.UP,.36))
  pt=center+turn*Vector3(.932,.117,0)*radius
  k.part(pt.x,pt.y,pt.z,.067*radius,.054*radius,.067*radius,BRONZE,0,0,turn)
 collar(k,center+axis*.227*radius,axis,radius*.258,radius*.104,ALLOY)
 collar(k,center+axis*.293*radius,axis,radius*.159,radius*.043,led)
 for j in range(-2,3):
  var pt=center+rot*Vector3(j*.294,.365,0)*radius
  k.part(pt.x,pt.y,pt.z,.042*radius,.051*radius,(1.66-.164*abs(j))*radius,GASKET,0,0,rot)

func facade(k,i):
 var led=[k.ICE,k.PINK,k.GOLD][i]
 var h=5.+1.2*i
 for s in [-1,1]:
  fan(k,Vector3(s*3.576,3.792,5.112),.591,Vector3.BACK,led)
  # Flanged risers, service hatches and cable loops on the side facing the street.
  for j in 2:
   var center=Vector3(5.584*s,1.665,-2.85+j*.52)
   collar(k,center,Vector3.UP,.172,3.16,BRONZE if j else GASKET)
   for y in [-1.26,-.88,.81,1.26]:
    collar(k,center+Vector3.UP*y,Vector3.UP,.207,.095,ALLOY,16)
  for j in 3:
   var z=1.012+j*1.31
   k.part(s*5.561,1.03,z,.154,1.778,1.161,GASKET)
   k.part(s*5.651,1.03,z,.062,1.563,1.012,Color("505e68"))
   for l in 7:k.part(s*5.696,.504+.107*l,z,.045,.056,.751,GASKET)
   k.part(s*5.694,1.567,z,.041,.064,.56,led)
  for j in 3:
   var prev=Vector3(1.362*s,3.177+j*.064,5.36)
   for m in range(1,11):
    var t=m*.1
    var next=Vector3(s*(1.362+2.705*t),3.177+j*.064-.53*sin(PI*t),5.36+.404*sin(PI*t))
    k.segment(prev,next,.041,BRONZE if j==2 else GASKET)
    prev=next
  for j in 6:
   k.part(s*(1.81+.47*j),2.835,5.79,.31,.056,.101,WHITE if j%2 else GASKET)
  # Roof service ladders and maintenance walkway.
  for j in 14:k.part(s*1.53,h+.264,-3.65+j*.553,.79,.093,.116,ALLOY)
  for j in 3:
   k.part(s*(1.13+j*.398),h+.227,0,.083,.072,8.26,GASKET)
  for j in 4:
   k.part(s*4.89,h+.625,-3.67+2.43*j,.073,.86,.073,ALLOY,1)
  for y in [.61,.974]:k.part(s*4.89,h+y,0,.067,.07,7.376,BRONZE,1,2)
 for j in 3:fan(k,Vector3(-3,h+1.137,j*2-2),.777,Vector3.UP,led)
 for j in 4:
  var x=-.84+j*.56
  collar(k,Vector3(x,h+.557,3.638),Vector3.UP,.238,.646,BRONZE if i==0 else ALLOY)
  collar(k,Vector3(x,h+.876,3.638),Vector3.UP,.209,.085,GASKET)

func chassis(k,i):
 var shell=[Color("225476"),Color("753352"),Color("bf702a")][i]
 for s in [-1,1]:
  for u in [-1,1]:
   var pos=Vector3(u*1.18,.286,.798*s)
   collar(k,pos,Vector3.BACK*s,.272,.066,GASKET,32)
   collar(k,pos+Vector3.BACK*s*.044,Vector3.BACK*s,.184,.038,ALLOY)
   for j in 7:
    var a=TAU*j/7.
    k.part(pos.x+.108*cos(a),pos.y+.108*sin(a),.868*s,.117,.036,.023,GASKET,0,0,Basis(Vector3.BACK,a+.16))
   collar(k,pos+Vector3.BACK*s*.08,Vector3.BACK*s,.054,.024,shell)
  k.part(-.284,.568,.722*s,.348,.045,.04,ALLOY)
  k.part(-.371,.917,.393*s,1.08,.045,.051,GASKET,1,1)
  for j in 4:k.part(.975+.133*j,.64,.32*s,.073,.048,.08,ALLOY)
  collar(k,Vector3(-1.86,.25,.526*s),Vector3.LEFT,.09,.143,ALLOY)
  collar(k,Vector3(-1.932,.25,.526*s),Vector3.LEFT,.057,.032,GASKET)
 for j in 7:k.part(1.843,.39,-.258+.086*j,.064,.192,.04,GASKET)
 if i==1:
  k.part(-1.563,.802,0,.28,.082,1.46,shell)
  for s in [-1,1]:k.part(-1.56,.683,s*.471,.096,.232,.079,GASKET)

func plant(k):
 # Recessed impellers, pressure couplings and inspection windows.
 for s in [-1,1]:
  for t in [-1,1]:
   var pos=Vector3(8.17*s,.914,4.85*t)
   fan(k,pos,.581,Vector3.LEFT*s,k.ICE)
   for j in 3:
    var axis=Vector3.BACK
    var center=Vector3(8.276*s,2.14+j*.19,4.85*t)
    for l in [-1,1]:
     collar(k,center+axis*1.896*l,axis,.14,.12,ALLOY,16)
   for j in 2:
    var at=Vector3(s*(3.61+j*2.28),1.042,11.409*t)
    collar(k,at,Vector3.FORWARD*t,.444,.242,BRONZE)
    collar(k,at+Vector3.FORWARD*t*.13,Vector3.FORWARD*t,.336,.069,GASKET)
    for rib in range(-2,3):
     k.part(at.x+rib*.107,at.y,at.z-.184*t,.042,.456,.055,ALLOY)
    k.part(at.x,at.y+.227,at.z-.191*t,.364,.051,.046,k.GOLD)
  for j in 2:
   var center=Vector3(s*23.8,4.29,-3.6)
   collar(k,center+Vector3.UP*.156*j,Vector3.UP,.91-.12*j,.192,ALLOY if j==0 else GASKET,36)
  fan(k,Vector3(23.8*s,4.557,-3.6),.702,Vector3.UP,k.ICE)
  for j in 12:
   var a=TAU*j/12.
   k.part(s*6+.356*cos(a),.773,.356*sin(a),.068,.076,.13,ALLOY,0,0,Basis(Vector3.UP,-a))

# Shadow-only silhouettes follow the torso during movement, recoil and collapse.
func shadow_proxy(k,root,key):
 if !k.models.has(key):
  if key=="street_shadow":
   k.part(0,.963,0,.408,.736,.575,GASKET,1)
   k.part(.036,1.523,0,.357,.398,.354,GASKET,1)
   for s in [-1,1]:k.part(0,.323,.14*s,.185,.638,.176,GASKET)
  elif key=="squad_shadow":
   k.part(0,1.158,0,.59,.847,.716,GASKET,1)
   k.part(.06,1.721,0,.353,.394,.353,GASKET,1)
   k.part(.015,1.348,0,.436,.364,1.06,GASKET)
   k.part(.928,1.271,.236,1.369,.187,.185,GASKET)
   for s in [-1,1]:k.part(.023,.432,s*.152,.298,.864,.237,GASKET)
  else:
   var h=float(key.right(1))*1.2+5.
   k.part(0,h*.5,0,10.99,h,9.98,GASKET)
   k.part(-3,h+.422,0,2,.833,5.83,GASKET)
   k.part(3,h+.367,0,2.45,.674,8.91,GASKET)
   k.part(0,2.886,5.449,8.75,.153,.92,GASKET)
 root.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
 var proxy=k.finish(root,key)
 proxy.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY
