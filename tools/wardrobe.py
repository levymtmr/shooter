"""Bake a shared textile, alloy, leather and lacquer atlas for mobile."""
from PIL import Image,ImageDraw,ImageFilter,ImageChops
from pathlib import Path
import math,random

rng=random.Random(351)
N=1024
h,color,rough,m=[Image.new("L",(N,N)) for _ in range(4)]
for y in range(N):
    for x in range(N):
        k=(x//512)+2*(y//512)
        g=rng.randint(-9,9)
        weave=math.sin(x*.82)*math.cos(y*.82)*(-1 if (x//8+y//8)%2 else 1)
        rib=math.sin((x+y)*.29)
        relief=[24*weave,3*math.sin(y*1.6),g+6*rib,6*rib][k]
        h.putpixel((x,y),int(128+relief+g*.5))
        color.putpixel((x,y),int(211+relief*.76+g))
        rough.putpixel((x,y),int([202,95,156,73][k]+g-relief))
        m.putpixel((x,y),[4,202,12,103][k])
for canvas,base,edge,thread in [(h,68,166,173),(color,109,232,245),(rough,211,108,136),(m,20,179,20)]:
    d=ImageDraw.Draw(canvas)
    for x in (61,317):
        for y in (0,512):
            d.line((x,y,x,y+511),base,6)
            for j in range(y,y+505,15):
                for s in (-8,8):d.line((x+s,j,x+s,j+9),thread,3)
    for y in range(0,N,128):
        for x in (512,768):
            d.rounded_rectangle((x+3,y+3,x+252,y+124),13,outline=base,width=6)
            d.rounded_rectangle((x+9,y+9,x+246,y+118),9,outline=edge,width=2)
            for i in (x+22,x+234):
                d.ellipse((i-7,y+16,i+7,y+30),edge,base,3)
                d.line((i-3,y+26,i+3,y+20),base,2)
for _ in range(740):
    x,y=rng.randrange(516,991),rng.randrange(5,1010)
    for canvas,value in [(h,94),(rough,166),(color,243),(m,234)]:
        ImageDraw.Draw(canvas).line((x,y,x+24,y+7),value)
root=Path('game/art/pbr/actors')
root.mkdir(exist_ok=True,parents=True)
if __name__=="__main__":
    h=h.filter(ImageFilter.GaussianBlur(.75))
    def slope(u,v):
        return ImageChops.subtract(ImageChops.offset(h,u,v),ImageChops.offset(h,-u,-v),1.4,128)
    dx,dy=slope(1,0),slope(0,-1)
    dz=Image.frombytes("L",(N,N),bytes(round(128+math.sqrt(max(0,127**2-(x-128)**2-(y-128)**2))) for x,y in zip(dx.tobytes(),dy.tobytes())))
    cavity=ImageChops.subtract(h,h.filter(ImageFilter.GaussianBlur(5)),.83,243)
    dest=root
    dest.mkdir(exist_ok=True,parents=True)
    for key,im in [("albedo",color.convert("RGB")),("normal",Image.merge("RGB",(dx,dy,dz))),("orm",Image.merge("RGB",(cavity,rough,m)))]:
        path=dest/(key+".png")
        im.save(path)
        meta=Path(str(path)+".import")
        if not meta.exists():
            settings=Path("game/plates.png.import").read_text().split("[params]")[1]
            meta.write_text('[remap]\nimporter="texture"\ntype="CompressedTexture2D"\n\n[params]'+settings)
