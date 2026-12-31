"""Adapt Mint CC0 arthropods to the Y-up, +X forward combat frame."""
import json, struct, sys
from pathlib import Path
root=Path('game/art/cast')
for name in ('wolf-spider','stag-beetle','desert-scorpion'):
    src=Path(sys.argv[1])/(name+'.glb')
    b=src.read_bytes()
    n=struct.unpack_from('<I',b,12)[0]
    doc=json.loads(b[20:20+n])
    raw=bytearray(b[n+28:])
    attr=doc['meshes'][0]['primitives'][0]['attributes']
    for k in ('POSITION','NORMAL'):
        a=doc['accessors'][attr[k]]
        view=doc['bufferViews'][a['bufferView']]
        assert a['componentType']==5126 and 'byteStride' not in view
        base=view.get('byteOffset',0)+a.get('byteOffset',0)
        origin=a['min'][1] if k=='POSITION' else 0.
        array=[]
        for i in range(a['count']):
            x,y,z=struct.unpack_from('<3f',raw,base+i*12)
            array.append((z,y-origin,-x))
            struct.pack_into('<3f',raw,base+i*12,*array[-1])
        a.update(min=list(map(min,zip(*array))),max=list(map(max,zip(*array))))
    for i,im in enumerate(doc['images']):im['name']='channel'+str(i)
    meta=json.dumps(doc,separators=(',',':')).encode()
    meta+=b' '*(-len(meta)%4)
    f=root/(name+'.glb')
    f.write_bytes(struct.pack('<4sIII4s',b'glTF',2,28+len(meta)+len(raw),len(meta),b'JSON')+meta+struct.pack('<I4s',len(raw),b'BIN\0')+raw)
    settings=(root/'sci-fi-soldier-character.glb.import').read_text().split('[params]')[1]
    if not Path(str(f)+'.import').exists():
        Path(str(f)+'.import').write_text('[remap]\nimporter="scene"\ntype="PackedScene"\n\n[params]'+settings)
