extends RefCounted
# Geometry is built at load and shared by the actor and both inspection screens.
var guns={}
var armor={}
var modules={}
var k
var p
const RUBBER=Color("171f2a")
const NICKEL=Color("acb6bf")
const BRASS=Color("bd7536")
const PAINT=[Color("68727b"),Color("2078b5"),Color("8240bc"),Color("d08c38"),Color("236e77")]

func begin(kit):
	k=kit
	p=k.pilot

func setup(w):
	var body=w.actors[0].parts[0]
	var weapon=w.actors[0].parts[3]
	weapon.material_override=k.suit
	guns[0]=weapon.mesh
	for id in [1,2,9,11,13,15,17]:
		firearm(id)
		guns[id]=k.bake("frame%d"%id)
	# Heavy weapons carry their own barrel and moving mechanism.
	p.pad(Vector3(.35,1.22,.35),Vector3(.53,.23,.2),RUBBER,Basis.IDENTITY,24)
	k.part(.54,1.091,.35,.144,.306,.154,RUBBER,0,0,Basis(Vector3.BACK,.23))
	var stock=k.bake("heavy_stock")
	for id in range(19,23):guns[id]=stock
	for id in [3,4,5,10,12,14,16,18]:
		vest(id)
		armor[id]=mount(body,"armor%d"%id)
	for id in [6,7,8]:
		module(id)
		modules[id]=mount(weapon if id==6 else body,"mod%d"%id)
	for n in w.attachments+w.arsenal.weapons+w.arsenal.moving:n.material_override=k.suit

func release_builder():
	k=null
	p=null

func mount(parent,key):
	var n=k.finish(parent,key)
	n.material_override=k.suit
	n.hide()
	return n

func dress(w,slots,mods,copies=null):
	for i in 4:
		var add_on=w.attachments[i] if copies==null else copies[w.attachments[i]]
		add_on.visible=slots[0]==i+1 if i<2 else slots[1]==i+2
	var receiver=w.actors[0].parts[3]
	if copies!=null:receiver=copies[receiver]
	receiver.mesh=guns[slots[0]]
	for id in armor:
		var n=armor[id] if copies==null else copies[armor[id]]
		n.visible=id==slots[1]
	for id in modules:
		var n=modules[id] if copies==null else copies[modules[id]]
		n.visible=id in mods

# Lathed barrel with bevels at each diameter change.
func barrel(x,end,y,z,r,color,segments=32):
	var d=end-x
	var b=minf(.019,d*.21)
	p.contour([[0.,.001,.001,0],[0.,r*.86,r*.86,0],[b,r,r,0],[d-b,r,r,0],[d,r*.86,r*.86,0],[d,.001,.001,0]],color,Vector3(x,y,z),Basis(Vector3.FORWARD,PI*.5),segments)

func firearm(id):
	var index=[1,2,9,11,13,15,17].find(id)
	var paint=[Color("145f72"),Color("bd5430"),PAINT[0],PAINT[1],PAINT[2],PAINT[3],PAINT[4]][index]
	var glow=[k.PINK,k.GOLD,k.EDGE,k.ICE,k.PINK,k.GOLD,k.ICE][index]
	var tip=[1.96,2.25,2.25,1.96,1.96,2.25,1.96][index]
	var radius=[.093,.16,.066,.108,.122,.181,.078][index]
	p.pad(Vector3(.396,1.218,.35),Vector3(.57,.239,.198),RUBBER,Basis.IDENTITY,28)
	p.pad(Vector3(.842,1.18,.35),Vector3(.938,.276,.248),paint,Basis.IDENTITY,32)
	k.part(.61,1.018,.35,.125,.31,.152,RUBBER,0,0,Basis(Vector3.BACK,.24))
	barrel(1.,tip-.04,1.19,.35,radius*.68,NICKEL)
	barrel(tip-.23,tip-.023,1.19,.35,radius,RUBBER)
	barrel(tip-.102,tip-.067,1.19,.35,radius+.007,glow)
	barrel(tip-.023,tip,1.19,.35,radius*.61,k.BLACK)
	for side in [-1,1]:
		k.part(.878,1.2,.35+side*.124,.557,.092,.026,RUBBER)
		for j in 6:
			k.part(.682+j*.078,1.2,.35+side*.141,.046,.056,.014,glow if j<=index%4 else NICKEL)
		for x in [.55,1.17]:k.part(x,1.22,.35+side*.119,.041,.029,.041,NICKEL,1,2)
	match id:
		1: # Pulse: radial capacitor stack
			for j in 6:barrel(1.17+j*.091,1.24+j*.091,1.19,.35,.158-j*.008,paint if j%2 else BRASS)
			p.pad(Vector3(.733,1.355,.35),Vector3(.442,.116,.16),glow)
		2: # Orbital: heavy chamber and raised optic
			barrel(.99,1.61,1.19,.35,.196,paint)
			for i in 3:barrel(1.026+i*.206,1.079+i*.206,1.19,.35,.203,RUBBER)
		9: # Iron: exposed gas line and slotted shroud
			barrel(.94,1.82,1.301,.35,.038,BRASS)
			for j in 8:k.part(1.15+j*.08,1.19,.35,.051,.188,.212,RUBBER)
			k.part(.702,1.347,.35,.081,.151,.117,NICKEL)
		11: # Arc: two curved conductor rails
			for s in [-1,1]:
				for j in 7:
					var a=Vector3(1.04+j*.1,1.19,.35+s*(.121+.108*sin(PI*j/7.)))
					p.sleeve(a,Vector3(a.x+.105,1.19,.35+s*(.121+.108*sin(PI*(j+1)/7.))),.039,.039,paint)
				barrel(1.07,1.71,1.19,.35+s*.113,.022,glow)
		13:
			barrel(.66,1.39,1.443,.35,.112,RUBBER)
			barrel(1.36,1.456,1.443,.35,.131,paint)
			barrel(1.45,1.467,1.443,.35,.088,glow)
			for j in 4:barrel(1.212+j*.13,1.303+j*.13,1.19,.35,.149-j*.011,paint)
		15:
			barrel(1.11,1.905,1.19,.35,.229,paint,48)
			for j in 5:barrel(1.171+j*.146,1.213+j*.146,1.19,.35,.242,RUBBER,40)
			for s in [-1,1]:
				barrel(1.12,1.81,1.19,.35+s*.234,.031,glow)
				k.part(.878,1.064,.35+s*.149,.395,.396,.135,paint,1,2)
				k.part(.878,1.064,.35+s*.223,.277,.277,.023,RUBBER,1,2)
		17:
			for s in [-1,1]:
				for j in 4:
					var a=Vector3(.87+j*.192,1.262,.35+s*.122)
					p.sleeve(a,a+Vector3(.331,.151-j*.024,s*.058),.072,.01,paint)
					barrel(a.x,a.x+.12,1.191,a.z,.021,glow,16)
			barrel(.502,.994,1.414,.35,.081,NICKEL)
			barrel(.989,1.031,1.414,.35,.068,glow)

func vest(id):
	var index=[3,4,5,10,12,14,16,18].find(id)
	var shell=[Color("343f48"),Color("2e4b59"),NICKEL,PAINT[0],PAINT[1],PAINT[2],PAINT[3],PAINT[4]][index]
	var led=[k.EDGE,k.ICE,k.GOLD,k.EDGE,k.ICE,k.PINK,k.GOLD,k.ICE][index]
	for s in [-1,1]:
		var rot=Basis(Vector3.RIGHT,s*.34)
		var pos=Vector3(.278,1.348,s*.13)
		p.pad(pos,Vector3(.115,.259,.244),shell,rot,28)
		if id==3:
			p.sleeve(Vector3(.14,1.511,s*.248),Vector3(.322,1.229,s*.141),.037,.032,BRASS)
		elif id in [4,10]:
			for j in 3:
				var a=Vector3(.126,1.486-j*.09,s*.257)
				p.sleeve(a,a+Vector3(.107,-.082,s*.048),.047,.043,shell)
				if id==10:k.part(.277,1.244+j*.068,s*.22,.118,.048,.068,BRASS)
		elif id==5:
			p.pad(Vector3(-.341,1.385,s*.264),Vector3(.29,.548,.194),shell,rot,24)
		else:
			var count=2+index-4
			for j in count:
				var center=Vector3(-.041,1.568-.063*j,s*(.414+.035*j))
				if id==18:
					p.sleeve(center,center+Vector3(-.323,.284-j*.052,s*.169),.097,.013,shell)
					p.sleeve(center,center+Vector3(-.263,.292-j*.052,s*.18),.019,.009,led)
				else:
					p.pad(center,Vector3(.484-j*.031,.171,.404),shell,rot,24)
					k.part(.02,center.y-.039,center.z+s*.184,.206,.023,.021,led if j%2 else RUBBER)
			if id==16:
				p.sleeve(Vector3(-.297,1.09,s*.318),Vector3(-.329,1.781,s*.318),.133,.091,BRASS)
				for j in 4:k.part(-.33,1.53+j*.058,s*.318,.24,.037,.239,RUBBER,1)
			if id==14:p.pad(Vector3(-.299,1.32,s*.218),Vector3(.384,.708,.287),shell,rot,28)
		for j in 3:
			k.part(.334,1.412-j*.043,s*.131,.018,.022,.149,led if j==index%3 else RUBBER)
	for j in 3:
		p.pad(Vector3(.247,1.023+j*.068,0),Vector3(.104,.096,.446+j*.023),shell,Basis.IDENTITY,24)
		k.part(.303,1.026+j*.068,0,.017,.029,.092,RUBBER)

func module(id):
	match id:
		6:
			k.part(.853,.956,.35,.187,.483,.191,RUBBER,0,0,Basis(Vector3.BACK,.19))
			for j in 3:k.part(.864+j*.01,.766+j*.064,.35,.213,.036,.207,BRASS)
		7:
			p.sleeve(Vector3(-.301,1.163,.317),Vector3(-.283,1.541,.327),.07,.083,NICKEL)
			for j in 4:k.part(-.29,1.22+j*.072,.329,.164,.033,.169,k.ICE if j==2 else RUBBER,1)
		8:
			for s in [-1,1]:
				barrel(-.612,-.331,1.192,s*.192,.108,RUBBER)
				barrel(-.639,-.611,1.192,s*.192,.079,k.ICE)

func trim(slot,side,tier,shell,glow):
	var count=tier+1
	match slot:
		0:
			for s in [-1,1]:
				for j in count:
					var a=Vector3(.149-.055*j,1.854,s*(.109+.011*j))
					p.sleeve(a,a+Vector3(-.074-.019*tier,.014+.019*tier,s*.023),.024,.011,shell if j%2 else NICKEL)
				if tier>=2:
					p.sleeve(Vector3(-.009,1.737,s*.189),Vector3(-.119,1.884+.056*tier,s*.174),.042,.008,shell)
					k.part(-.113,1.864+.056*tier,s*.176,.019,.049,.019,glow,1)
			if tier==3:
				for j in 5:
					p.pad(Vector3(.208,1.69,.045*(j-2)),Vector3(.098,.115,.033),BRASS)
		1:
			for s in [-1,1]:
				k.joint=1 if s<0 else 2
				var hand=p.hand_pos(s)
				var elbow=Vector3(.203 if s<0 else .046,1.092,s*.438)
				for j in count:
					var t=.33+j*.105
					p.sleeve(elbow.lerp(hand,t),elbow.lerp(hand,t+.085),.126-j*.006,.116-j*.006,shell if j%2==0 else NICKEL)
				if tier>=2:p.pad(hand+Vector3(-.039,.097,0),Vector3(.138,.069,.158),shell,Basis.IDENTITY,24)
		2:
			for j in count:
				k.part(.046+j*.052,.079,side*.119,.036,.052,.044,glow if j==3 else NICKEL)
				p.pad(Vector3(-.04,.25+j*.049,0),Vector3(.282,.069,.281),shell if j%2==0 else RUBBER,Basis.IDENTITY,20)
			if tier>=2:barrel(-.238,-.109,.181,0,.082,shell)
		3:
			for j in count:
				p.pad(Vector3(.143,.398+j*.055,0),Vector3(.219,.081,.289),shell if j%2==0 else NICKEL,Basis.IDENTITY,20)
				k.part(-.081+j*.047,.709,side*.161,.028,.128,.052,shell if j!=3 else glow)
			if tier==3:k.part(0,.768,side*.187,.236,.031,.026,glow)
		4,6:
			var s=-1 if slot==4 else 1
			var center=p.hand_pos(s)+Vector3(.041,.105,.032*s)
			k.part(center.x,center.y,center.z,.082,.039,.082,shell,1)
			for j in count:
				var a=TAU*j/count
				p.pad(center+Vector3(.033*cos(a),.024,.033*sin(a)),Vector3(.036,.039,.036),glow)
		5:
			for s in [-1,1]:
				for j in count:
					var a=Vector3(.19+.047*j,1.524-.038*j,s*(.198-.046*j))
					p.pad(a,Vector3(.065,.058,.061),shell if j%2==0 else glow)
			p.pad(Vector3(.354,1.36,0),Vector3(.067,.104+tier*.028,.109+tier*.019),shell,Basis.IDENTITY,24)
			p.pad(Vector3(.389,1.36,0),Vector3(.041,.066+tier*.022,.058),glow)
