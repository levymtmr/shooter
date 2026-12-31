"""Offline PBR authoring. Tangent normals and cavity/roughness/metalness share a height field."""
from pathlib import Path
from random import Random
from PIL import Image, ImageDraw, ImageFilter, ImageChops, ImageFont
import math
root=Path("game/art/pbr")
profiles={
 "floor":("#586674","#a7b1b1","#d19843","D07",4),
 "district":("#889fae","#b2c7c7","#e49947","RX",2),
 "factory":("#a59683","#c6ac8c","#ef953a","F3",2),
 "lab":("#aec2c6","#c8dcdc","#59b4bf","B2",2),
 "sewer":("#77908c","#a5b297","#cfaf44","H4",2)}
def tile(name,profile):
    metal,trim,paint,label,count=profile
    rng=Random(441+count+len(name))
    N=256*count
    maps=[Image.new("RGB",(N,N),"#191f28"),Image.new("L",(N,N),44),Image.new("L",(N,N),178),Image.new("L",(N,N),114)]
    color,h,rough,m=maps
    layers=[ImageDraw.Draw(i) for i in maps]
    def rect(box,values,r=0):
        for layer,value in zip(layers,values):
            layer.rounded_rectangle(box,r,value)
    def disc(x,y,r,values):
        for layer,v in zip(layers,values):
            layer.ellipse((x-r,y-r,x+r,y+r),v)
    def rivet(x,y,r):
        disc(x,y,r,("#30363d",77,174,88))
        disc(x,y,r-1,(trim,178,92,242))
        disc(x,y,r-3,("#34363a",126,164,121))
        disc(x,y,r-4,(metal,155,98,224))
    for j in range(count):
      for i in range(count):
        x,y=i*256,j*256
        rect((x+2,y+2,x+253,y+253),(trim,150,108,203),8)
        rect((x+4,y+4,x+251,y+251),(metal,145,rng.randint(123,168),173),6)
        for u in (14,241):
            for v in (14,241):rivet(x+u,y+v,6)
        def panel(a,b,w,d):
            rect((x+a,y+b,x+a+w,y+b+d),("#2a333c",90,160,117),6)
            rect((x+a+2,y+b+2,x+a+w-2,y+b+d-2),(trim,134,96,216),5)
            rect((x+a+4,y+b+4,x+a+w-4,y+b+d-4),(metal,131,154,172),4)
        if name=="floor":
            if (i+j)%3==1:
                panel(37,28,182,200)
                for k in range(8):
                    rect((x+54,y+49+k*21,x+201,y+53+k*21),("#414d56",119,158,181),2)
            for a in [32,192]:
                rect((x+a,y+11,x+a+31,y+18),("#293946",106,201,136),2)
            if (i+j)%4==0:
                for side in (0,1):
                    for k in range(7):
                        rect((x+11+side*225,y+67+k*17,x+19+side*225,y+75+k*17),(paint,148,182,49),1)
        elif name=="lab":
            panel(21,46,214,171)
            rect((x+30,y+64,x+224,y+72),(paint,136,117,45),2)
            for a,b in [(112,106),(94,124)]:
                rect((x+a,y+b,x+a+(28 if a==112 else 64),y+b+(64 if a==112 else 28)),(trim,137,156,20),3)
            for k in range(6):rect((x+188,y+114+k*9,x+209,y+117+k*9),("#334851",113,165,180),1)
        elif name=="sewer":
            panel(18,42,220,191)
            for r,tone,height in [(78,"#364845",103),(74,trim,149),(63,"#38524f",110),(56,metal,134)]:
                disc(x+128,y+137,r,(tone,height,128,156))
            for k in range(10):
                a=k*math.tau/10
                rivet(x+128+round(68*math.cos(a)),y+137+round(68*math.sin(a)),5)
            for k in range(-3,4):
                d=round(math.sqrt(51**2-(k*13)**2))
                rect((x+128-d,y+134+k*13,x+128+d,y+140+k*13),("#20302f",99,194,62),2)
        else:
            panel(22,41,212,183)
            if (i+j)%2:
                for k in range(12):
                    rect((x+38,y+57+k*13,x+217,y+64+k*13),("#3c484f",101,178,127),3)
                    rect((x+40,y+61+k*13,x+214,y+65+k*13),(trim,150,82,236),2)
            else:
                for k in (37,193):
                    rect((x+k,y+51,x+k+23,y+213),(trim,157,104,195),5)
                    for a in (70,195):rivet(x+k+11,y+a,6)
                for k in range(5):rect((x+81+k*20,y+80,x+92+k*20,y+192),(metal,138,137,183),3)
            if name=="factory":
                for k in range(8):
                    x0=x+33+k*23
                    layers[0].polygon([(x0,y+230),(x0+12,y+230),(x0+22,y+245),(x0+10,y+245)],paint)
        if name!="floor" or (i%2==0 and j==1):
            yy=y+(29 if name=="floor" else 12)
            layers[0].text((x+66,yy),label+" / %02d"%(j*count+i+1),fill="#dad6c5",font=ImageFont.load_default(size=14))
            for k in range(23):
                a=x+143+k*3
                layers[0].rectangle((a,yy+3,a+rng.randint(0,2),yy+11),"#2b3538")
    # Fine tool marks follow the rolled metal. Chips cluster on panel lips.
    for i in range(N*2):
        x,y=rng.randrange(N),rng.randrange(N)
        if rng.random()<.6:y=(y//256)*256+rng.choice([4,5,250,251])
        line=(x,y,x+rng.randint(1,14),y+rng.randint(-2,2))
        for layer,value in zip(layers,(trim,139,94,235)):layer.line(line,value)
    grain=Image.frombytes("L",(N,N),rng.randbytes(N*N))
    scratch=grain.resize((N//16,N)).resize((N,N))
    grain=Image.blend(grain,scratch,.57)
    color=ImageChops.add(color,Image.merge("RGB",[grain.point(lambda x:x*.115)]*3),offset=-15)
    rough=ImageChops.add(rough,grain.point(lambda x:x*.32),offset=-40)
    h=h.filter(ImageFilter.GaussianBlur(.75))
    def slope(u,v):
        return ImageChops.subtract(ImageChops.offset(h,u,v),ImageChops.offset(h,-u,-v),1.4,128)
    dx,dy=slope(1,0),slope(0,-1)
    dz=Image.frombytes("L",(N,N),bytes(round(128+math.sqrt(max(0,127**2-(x-128)**2-(y-128)**2))) for x,y in zip(dx.tobytes(),dy.tobytes())))
    cavity=ImageChops.subtract(h,h.filter(ImageFilter.GaussianBlur(5)),.83,243)
    dest=root/name
    dest.mkdir(exist_ok=True,parents=True)
    for key,im in [("albedo",color),("normal",Image.merge("RGB",(dx,dy,dz))),("orm",Image.merge("RGB",(cavity,rough,m)))]:
        path=dest/(key+".png")
        im.save(path)
        meta=Path(str(path)+".import")
        if not meta.exists():
            settings=Path("game/plates.png.import").read_text().split("[params]")[1]
            meta.write_text('[remap]\nimporter="texture"\ntype="CompressedTexture2D"\n\n[params]'+settings)
for key,data in profiles.items():tile(key,data)
