"""Build seamless 8 m plate data. RG = tangent slope, B = oxide and albedo, A = cavity."""
from PIL import Image,ImageDraw,ImageFilter,ImageChops
from random import Random
rng=Random(71)
n=1024
def noise(d):
    raw=Image.frombytes('L',(d,d),rng.randbytes(d*d))
    tile=Image.new('L',(d+4,d+4))
    for i in (-1,0,1):
        for j in (-1,0,1):
            tile.paste(raw,(2+i*d,2+j*d))
    return tile.resize((n,n),Image.Resampling.BICUBIC,box=(2,2,d+2,d+2))
grain=noise(n)
oxide=Image.blend(noise(21),noise(56),.37)
for d in [160,512,1024]:oxide=Image.blend(oxide,noise(d),.24)
height=Image.new('L',(n,n),23)
draw=ImageDraw.Draw(height)
for y in range(0,n,256):
    for x in range(0,n,256):
        v=rng.randint(153,181)
        draw.rounded_rectangle((x+2,y+2,x+254,y+254),6,v,outline=112,width=2)
        for i in (14,242):
            for j in (14,242):
                for r,b in [(6,110),(4,49),(3,172)]:
                    draw.ellipse((x+i-r,y+j-r,x+i+r,y+j+r),b)
                draw.line((x+i-2,y+j-1,x+i+2,y+j+1),68)
        if rng.random()<.33:
            draw.rounded_rectangle((x+69,y+14,x+187,y+31),5,96)
            for i in range(74,184,10):draw.rectangle((x+i,y+17,x+i+6,y+28),155)
        if (x//256+y//256)%4==0:
            for i in range(36,223,14):
                draw.rounded_rectangle((x+i,y+41,x+i+7,y+236),3,v-26)
                draw.line((x+i+1,y+44,x+i+1,y+233),v+12)
for j in range(28):
    x,y=rng.randrange(n),rng.randrange(n)
    dx,dy=rng.randint(-5,5),rng.randint(-4,4)
    for i in range(rng.randint(6,34)):
        a,b=x+dx+rng.randint(-4,4),y+dy+rng.randint(-5,5)
        draw.line((x,y,a,b),65,1+(i<7))
        x,y=a,b
for i in range(3400):
    x,y=rng.randrange(n),rng.randrange(n)
    draw.line((x,y,x+rng.randint(-9,8),y+rng.randint(0,16)),rng.randint(104,204))
height=Image.blend(height.filter(ImageFilter.GaussianBlur(.7)),grain,.09)
def slope(x,y):
    return ImageChops.subtract(ImageChops.offset(height,x,y),ImageChops.offset(height,-x,-y),1.35,128)
Image.merge('RGBA',(slope(1,0),slope(0,-1),oxide,height)).save('game/plates.png')

# Packed maintenance strips: paint, oil, roughness and live conduit mask.
paint=Image.new("L",(n,n))
wire=paint.copy()
for x,y in [(0,256),(512,768)]:
    for i in range(0,469,52):
        ImageDraw.Draw(paint).polygon([(x+i,y+8),(x+i+26,y+8),(x+i+48,y+39),(x+i+22,y+39)],255)
    for i in range(4):
        ImageDraw.Draw(wire).rounded_rectangle((x+16+i*57,y+248,x+60+i*57,y+252),2,224)
paint=ImageChops.multiply(paint,oxide.point(lambda v:max(0,min(255,(v-96)*6))))
oil=Image.blend(noise(8),oxide,.31).point(lambda v:max(0,min(255,(v-162)*6)))
rough=ImageChops.subtract(oxide.point(lambda v:round(166+(v-128)*.62)),oil.point(lambda v:v//3))
Image.merge("RGBA",(paint,oil,rough,wire)).save("game/service.png")
