"""Bake periodic paint wear, field camouflage and pitted cuticle into linear RGB."""
from PIL import Image, ImageChops, ImageDraw, ImageFilter
from pathlib import Path
from random import Random
r=Random(403)
size=512
def band(n):
    data=Image.frombytes('L',(n,n),r.randbytes(n*n))
    # Pad one period in each direction before filtering to avoid a seam.
    tiled=Image.new('L',(n*3,n*3))
    for i in range(3):
        for j in range(3):
            tiled.paste(data,(i*n,j*n))
    return tiled.resize((3*size,3*size),Image.Resampling.BICUBIC).crop((size,size,size*2,size*2))
noise=ImageChops.blend(band(18),band(73),.39)
fine=band(256)
camo=ImageChops.blend(noise,band(8),.47).point(lambda x: 48 if x<96 else 115 if x<140 else 195 if x<163 else 240)
wear=ImageChops.blend(noise,fine,.44)
cuticle=ImageChops.blend(noise,band(44),.49)
for layer,count in [(wear,440),(cuticle,2700)]:
    d=ImageDraw.Draw(layer)
    for i in range(count):
        x,y=r.randrange(9,493),r.randrange(6,499)
        if layer is wear:
            d.line((x,y,x+r.randrange(3,18),y+r.randrange(-4,7)),r.randrange(205,256),r.choice([1,1,2]))
        else:
            a=r.choice([1,1,2,3])
            d.ellipse((x-a,y-a,x+a,y+a),r.randrange(40,101),200)
path=Path('game/art/pbr/actors/patina.png')
Image.merge('RGB',(wear,camo,cuticle.filter(ImageFilter.GaussianBlur(.55)))).save(path)
meta=Path(str(path)+'.import')
if not meta.exists():
    settings=Path('game/plates.png.import').read_text().split('[params]')[1]
    meta.write_text('[remap]\nimporter="texture"\ntype="CompressedTexture2D"\n\n[params]'+settings)
