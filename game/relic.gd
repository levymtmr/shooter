extends RefCounted
# Store the actual rolls in the item ID so drops survive saves without a side table.
# Bits 0..2 type, 3..4 tier, 5..34 six 5-bit stats, 35..61 unique roll.
const SIGNATURE=1<<62
const TROPHIES={1:"Punhos da Forja",5:"Olho Espectral",2:"Passos da Hidra"}
static func trophy(theme):
	var slot=[1,5,2][theme]
	var shift=5+5*PRIMARY[slot]
	return (roll(slot,3)&~(31<<shift)) | (13<<shift) | SIGNATURE

const MIN_ID=1<<35
const EMPTY=[-1,-1,-1,-1,-1,-1,-1]
const NAMES=["Capacete","Luvas","Botas","Calças","Anel","Amuleto"]
const SERIES=["Carbono","Neon","Vórtice","Aurora"]
const LABELS=["+%d vida","+%d%% crítico","+%d%% movimento","−%d%% recarga","+%d%% cadência","−%d%% espera do dash"]
const PRIMARY=[0,4,2,5,1,3]
const SLOTS=["ARMA","COLETE","CABEÇA","MÃOS","PÉS","PERNAS","ANEL I","PESCOÇO","ANEL II"]
const ICONS=preload("res://relics.svg")

static func roll(kind,tier):
	var id=(randi_range(1,134217727)<<35)|(tier<<3)|kind
	var pool=[0,1,2,3,4,5]
	for j in range(tier+1):
		var stat=PRIMARY[kind] if !j else pool.pick_random()
		pool.erase(stat)
		var value=randi_range(tier*2+1,tier*2+2)
		if stat==0:value*=3
		id|=value<<(5+5*stat)
	return id

static func kind(id):
	return id&7
static func tier(id):
	return (id>>3)&3
static func valid(id):
	return id>=MIN_ID and kind(id)<6
static func bonuses(id):
	var result=[]
	for i in 6:result.append((id>>(5+i*5))&31)
	return result
static func lines(id):
	var values=bonuses(id)
	var text=[]
	for i in 6:
		if values[i]>0:text.append(LABELS[i]%values[i])
	return text
static func icon(h,id,r,tint):
	var size=Vector2.ONE*minf(r.size.x,r.size.y)
	h.draw_texture_rect_region(ICONS,Rect2(r.get_center()-size*.5,size),Rect2(kind(id)*160,0,160,160),tint)
