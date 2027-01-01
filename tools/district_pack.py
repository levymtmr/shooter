"""Prepare CC0 Mint GLBs for the district. Run with a folder of original downloads."""
import json, struct, sys
from pathlib import Path
from io import BytesIO
from PIL import Image

root=Path('game/art/metropolis')
root.mkdir(exist_ok=True)
# Output dimensions in metres, rotation to +X for moving vehicles.
sizes={
 'cyberpunk-city-building':(8.1,15.7,7.6),
 'futuristic-skyscraper':(7.65,13.6,7.2),
 'industrial-factory-building':(10.52,6.1,7.84),
 'cyberpunk-sports-car':(3.79,1.11,1.68),
 'futuristic-concept-car':(3.56,1.35,1.72),
 'futuristic-police-car':(3.78,1.21,1.74),
 'futuristic-flying-car':(4.33,1.12,3.57),
 'outdoor-vending-machine':(1.16,2.04,1.02),
 'sci-fi-computer-terminal':(.86,1.38,.71),
 'sci-fi-server-rack':(1.32,2.53,1.27),
 'sci-fi-power-generator':(1.83,2.37,1.56),
 'sci-fi-control-panel':(1.24,1.04,.29),
 'electrical-transformer-model':(1.82,1.61,1.89),
 'laboratory-incubator':(1.29,1.75,1.12),
 'modern-led-street-light':(.67,4.86,2.24),
 'three-lamp-traffic-light':(.42,1.26,.46),
 'japanese-ramen-shop':(9.4,5.34,6.55),
 'asphalt-road-segment':(10.,.295,6.73),
 'cast-iron-manhole-cover':(1.16,.033,1.16)
}
def merge_lamp(doc,raw):
    # Bake the translations of bulb and switch into the shared atlas mesh.
    vertices,indices=bytearray(),bytearray()
    def offset(a):
        return doc['bufferViews'][a['bufferView']].get('byteOffset',0)+a.get('byteOffset',0)
    for node in doc['nodes']:
        part=doc['meshes'][node['mesh']]['primitives'][0]
        a=doc['accessors'][part['attributes']['POSITION']]
        b=doc['accessors'][part['indices']]
        base=len(vertices)//32
        for i in range(a['count']):
            v=list(struct.unpack_from('<8f',raw,offset(a)+32*i))
            for j,x in enumerate(node['translation']):
                v[j]+=x
            vertices.extend(struct.pack('<8f',*v))
        for i in range(b['count']):
            index=struct.unpack_from('<H',raw,offset(b)+2*i)[0]
            indices.extend(struct.pack('<H',index+base))
    doc['nodes']=[dict(mesh=0)]
    doc['scenes'][0]['nodes']=[0]
    doc['meshes']=doc['meshes'][:1]
    doc['accessors']=doc['accessors'][:4]
    for i,a in enumerate(doc['accessors']):
        data=vertices if i<3 else indices
        a['count']=len(data)//(32 if i<3 else 2)
        a.pop('min',None)
        a.pop('max',None)
        if i in (0,3):
            view=doc['bufferViews'][a['bufferView']]
            view.update(byteOffset=len(raw),byteLength=len(data))
            raw.extend(data)

def make(name,dims):
    data=(Path(sys.argv[1])/(name+'.glb')).read_bytes()
    n=struct.unpack_from('<I',data,12)[0]
    doc=json.loads(data[20:20+n])
    raw=bytearray(data[n+28:])
    if name=='industrial-pipe-lamp':merge_lamp(doc,raw)
    prim=doc['meshes'][0]['primitives'][0]
    def rotate(x,y,z):
        return (z,y,-x) if name.endswith('-car') else (x,y,z)
    for key in ('POSITION','NORMAL'):
        a=doc['accessors'][prim['attributes'][key]]
        v=doc['bufferViews'][a['bufferView']]
        assert a['componentType']==5126
        stride=v.get('byteStride',12)
        start=v.get('byteOffset',0)+a.get('byteOffset',0)
        points=[rotate(*struct.unpack_from('<3f',raw,start+i*stride)) for i in range(a['count'])]
        if key=='POSITION':
            low=list(map(min,zip(*points)))
            high=list(map(max,zip(*points)))
            scale=[d/(h-l) for d,h,l in zip(dims,high,low)]
            origin=[(h+l)*.5 for h,l in zip(high,low)]
            origin[1]=low[1]
            points=[tuple((x-o)*s for x,o,s in zip(p,origin,scale)) for p in points]
        else:
            points=[tuple(x/s for x,s in zip(p,scale)) for p in points]
            points=[tuple(x/sum(y*y for y in p)**.5 for x in p) for p in points]
        for i,p in enumerate(points):struct.pack_into('<3f',raw,start+stride*i,*p)
        a.update(min=list(map(min,zip(*points))),max=list(map(max,zip(*points))))
    images={im['bufferView']:i for i,im in enumerate(doc['images'])}
    out=bytearray()
    for i,v in enumerate(doc['bufferViews']):
        offset=v.get('byteOffset',0)
        chunk=raw[offset:offset+v['byteLength']]
        if i in images:
            idx=images[i]
            doc['images'][idx]['name']='map'+str(idx)
            image=Image.open(BytesIO(chunk)).convert('RGB')
            dim=512 if idx==0 else 256
            if name in ('modern-led-street-light','three-lamp-traffic-light','cast-iron-manhole-cover'):dim//=2
            image.thumbnail((dim,dim),Image.Resampling.LANCZOS)
            buf=BytesIO()
            image.save(buf,'JPEG',quality=94)
            chunk=buf.getvalue()
            doc['images'][idx]['mimeType']='image/jpeg'
        out.extend(bytes(-len(out)%4))
        v.update(byteOffset=len(out),byteLength=len(chunk))
        out.extend(chunk)
    out.extend(bytes(-len(out)%4))
    doc['buffers']=[dict(byteLength=len(out))]
    doc['materials'][0]['doubleSided']=False
    doc['materials'][0]['name']=name
    meta=json.dumps(doc,separators=(',',':')).encode()
    meta+=b' '*(-len(meta)%4)
    f=root/(name+'.glb')
    f.write_bytes(struct.pack('<4sIII4s',b'glTF',2,28+len(meta)+len(out),len(meta),b'JSON')+meta+struct.pack('<I4s',len(out),b'BIN\0')+out)
    settings=Path('game/art/cast/sci-fi-soldier-character.glb.import').read_text().split('[params]')[1].replace('force_disable_compression=true','force_disable_compression=false')
    if not Path(str(f)+'.import').exists():
        Path(str(f)+'.import').write_text('[remap]\nimporter="scene"\ntype="PackedScene"\n\n[params]'+settings)
if __name__=="__main__":
    for key,dims in sizes.items():make(key,dims)
