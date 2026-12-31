"""Bind static CC0 Mint models to the Neon Rift carrier rig. Python 3 + Pillow.
Usage: python3 tools/retarget.py <directory containing Mint downloads>.
Calibrations are in metres in the source pose, before carrier scale.
"""
import io,json,struct,sys,math
from pathlib import Path
from PIL import Image

# shoulder, elbow, wrist (lateral + forward), inner arm thresholds at wrist/elbow/armpit
models={
 'sci-fi-soldier-character':(.236,-.032,.318,-.015,.371,.08,.285,.239,.204),
 'special-forces-soldier':(.245,-.042,.304,-.042,.35,.046,.277,.225,.202),
 'military-paratrooper':(.24,.016,.35,.032,.418,.08,.303,.244,.201),
 'soldier-in-snow-camouflage':(.251,-.008,.33,.019,.353,.105,.26,.246,.22),
 'robot-soldier':(.331,0,.434,.075,.511,.169,.358,.299,.257),
 'man-in-denim-jacket':(.209,-.029,.267,-.05,.264,.033,.213,.194,.17),
 'man-in-trench-coat':(.223,-.04,.267,-.04,.288,.047,.225,.192,.17),
 'realistic-female-character':(.18,-.041,.28,-.04,.334,.008,.235,.193,.162)
}
root=Path('game/art/cast')
root.mkdir(exist_ok=True)
def read(path):
    b=path.read_bytes()
    n=struct.unpack_from('<I',b,12)[0]
    return json.loads(b[20:20+n]),bytearray(b[28+n:])
def clamp(t):return max(0.,min(1.,t))
def smooth(a,b,t):
    t=clamp((t-a)/(b-a))
    return t*t*(3-2*t)
def add(a,b):return tuple(x+y for x,y in zip(a,b))
def sub(a,b):return tuple(x-y for x,y in zip(a,b))
def mul(a,t):return tuple(x*t for x in a)
def lerp(a,b,t):return add(a,mul(sub(b,a),t))
def dot(a,b):return sum(x*y for x,y in zip(a,b))
def unit(a):return mul(a,1/max(.000001,math.sqrt(dot(a,a))))
def cross(a,b):return (a[1]*b[2]-a[2]*b[1],a[2]*b[0]-a[0]*b[2],a[0]*b[1]-a[1]*b[0])
def align(v,u,w):
    axis=cross(u,w)
    return add(add(v,cross(axis,v)),mul(cross(axis,cross(axis,v)),1/(1+dot(u,w))))
def transplant(point,n,a,b,d,e):
    u,w=unit(sub(b,a)),unit(sub(e,d))
    along=dot(sub(point,a),u)
    off=sub(sub(point,a),mul(u,along))
    return add(lerp(d,e,along/math.dist(a,b)),align(off,u,w)),align(n,u,w)

def convert(name,cfg):
    npc=name in list(models)[5:]
    heavy=name=='robot-soldier'
    doc,raw=read(Path(sys.argv[1])/(name+'.glb'))
    assert len(doc['meshes'])==1 and len(doc['nodes'])==1
    attr=doc['meshes'][0]['primitives'][0]['attributes']
    def rows(key):
        a=doc['accessors'][attr[key]]
        v=doc['bufferViews'][a['bufferView']]
        assert a['componentType']==5126 and 'byteStride' not in v
        return list(struct.iter_unpack('<3f',raw[v.get('byteOffset',0):v.get('byteOffset',0)+a['count']*12]))
    points,normals=rows('POSITION'),rows('NORMAL')
    lo=min(v[1] for v in points)
    high=max(v[1] for v in points)
    scale=(1.76 if npc else 1.91)/(high-lo)
    sx,sz=(.74,.69) if npc else ((.78,.688) if heavy else (.73,.612))
    joints=[(0,0,0),(0,1,0),(.04,1.48 if npc else 1.56,0)]
    for s in (-1,1):
        if npc:joints.extend([(.01,1.31,.29*s),(-.055,1.034,.38*s),(.11,.808,.405*s)])
        else:joints.extend([(0,1.386,.345*s),(.203 if s<0 else .046,1.092,.438*s),(.797,1.227,.159) if s<0 else (.455,1.205,.277)])
    for s in (-1,1):
        z=s*(.148 if npc else .113/sz)
        joints.extend([(0,.81 if npc else .866,z),(.061,.462 if npc else .5,z),(0,.152,z)])
    parents=[-1,0,1,1,3,4,1,6,7,0,9,10,0,12,13]
    names='hips spine head arm_L forearm_L hand_L arm_R forearm_R hand_R thigh_L calf_L foot_L thigh_R calf_R foot_R'.split()
    doc['nodes']=[dict(name='Rift',children=[1,16])]
    doc['scenes']=[dict(nodes=[0])]
    doc['scene']=0
    binds=[]
    for i,q in enumerate(joints):
        node=dict(name=names[i],translation=sub(q,joints[parents[i]]) if i else q)
        children=[j+1 for j in range(15) if parents[j]==i]
        if children:node['children']=children
        doc['nodes'].append(node)
        binds.append((1,0,0,0,0,1,0,0,0,0,1,0,-q[0],-q[1],-q[2],1))
    doc['nodes'].append(dict(mesh=0,skin=0,name='Outrider'))
    positions=[];normal_out=[];indices=[];weights=[]
    shoulder,front,elbow,bend,wrist,palm,low,mid,top=cfg
    for (left,h,forward),(nx,ny,nz) in zip(points,normals):
        y=(h-lo)*scale
        x=forward*scale
        z=-left*scale
        s=1 if z>0 else -1
        point=(x,y,z)
        normal=(nz,ny,-nx)
        src_y=h-lo
        threshold=low+(mid-low)*smooth(.9,1.16,src_y)+(top-mid)*smooth(1.16,1.36,src_y)
        # Above the armpit, blend back onto the collar without moving the neck.
        arm=smooth(threshold-.022,threshold+.021,abs(left))*smooth(.73,.839,src_y)*(1-smooth(1.37,1.555,src_y))
        if name in ('soldier-in-snow-camouflage','military-paratrooper'):
            arm*=smooth(-.178,-.105,forward)
        if npc:arm*=.81
        if arm>.001:
            j=3 if s<0 else 6
            if not npc:
                a=(front,1.43,s*shoulder);b=(bend,1.148,s*elbow);c=(palm,.91,s*wrist)
                d,e,f=[(v[0]*sx,v[1],v[2]*sz) for v in joints[j:j+3]]
                u,un=transplant(point,normal,a,b,d,e)
                l,ln=transplant(point,normal,b,c,e,f)
                t=smooth(1.228,1.071,src_y)
                point=lerp(point,lerp(u,l,t),arm)
                normal=unit(lerp(normal,lerp(un,ln,t),arm))
            if src_y>1.044:
                i=j;t=smooth(1.235,1.045,src_y)
            else:i=j+1;t=smooth(1.03,.905,src_y)
            ids=(i,i+1,1,0);w=(arm*(1-t),arm*t,1-arm,0)
        elif y<joints[9][1]+.103:
            j=9 if s<0 else 12
            level=joints[j][1]
            t=smooth(level-.09,level+.103,y)
            if name=='man-in-trench-coat':t=max(t,smooth(.46,.73,y))
            knee=joints[j+1][1]
            i=j if y>knee-.116 else j+1
            blend=smooth(knee+.118,knee-.116,y) if i==j else smooth(.263,.121,y)
            ids=(i,i+1,0,0);w=((1-t)*(1-blend),(1-t)*blend,t,0)
            # Narrow the wide A-stance at the ankle to the game's boot socket.
            width=.112 if npc else .113
            org=(.307 if heavy else (.12 if npc else .181))
            point=(x,y,z-s*(org-width)*smooth(.81,.17,y)*smooth(0,.096,abs(z)))
        else:
            i=1 if y>1.32 else 0
            t=smooth(1.46,1.575,y) if i else smooth(.94,1.22,y)
            ids=(i,i+1,0,0);w=(1-t,t,0,0)
        positions.append((point[0]/sx,point[1],point[2]/sz))
        normal_out.append(unit((normal[0]*sx,normal[1],normal[2]*sz)))
        indices.append(ids);weights.append(w)
    out=bytearray()
    def append(data):
        out.extend(bytes(-len(out)%4))
        view=dict(buffer=0,byteOffset=len(out),byteLength=len(data))
        out.extend(data)
        return view
    imgs={im['bufferView']:i for i,im in enumerate(doc['images'])}
    for i,v in enumerate(doc['bufferViews']):
        offset=v.get('byteOffset',0)
        data=raw[offset:offset+v['byteLength']]
        if i in imgs:
            ix=imgs[i]
            im=Image.open(io.BytesIO(data))
            dim=1024 if ix==0 else 512
            im.thumbnail((dim,dim),Image.Resampling.LANCZOS)
            buf=io.BytesIO();im.convert('RGB').save(buf,format='JPEG',quality=94)
            data=buf.getvalue()
            doc['images'][ix]['name']=name+'_'+str(ix)
        if i in (doc['accessors'][attr['POSITION']]['bufferView'],doc['accessors'][attr['NORMAL']]['bufferView']):
            array=positions if i==doc['accessors'][attr['POSITION']]['bufferView'] else normal_out
            data=b''.join(struct.pack('<3f',*v) for v in array)
        v.update(append(data))
    for key,array in [('POSITION',positions),('NORMAL',normal_out)]:
        doc['accessors'][attr[key]].update(min=list(map(min,zip(*array))),max=list(map(max,zip(*array))))
    def new(array,fmt,kind,code):
        doc['bufferViews'].append(append(b''.join(struct.pack('<'+fmt,*v) for v in array)))
        doc['accessors'].append(dict(bufferView=len(doc['bufferViews'])-1,componentType=code,count=len(array),type=kind))
        return len(doc['accessors'])-1
    attr['JOINTS_0']=new(indices,'4H','VEC4',5123)
    attr['WEIGHTS_0']=new(weights,'4f','VEC4',5126)
    doc['skins']=[dict(joints=list(range(1,16)),inverseBindMatrices=new(binds,'16f','MAT4',5126))]
    doc['materials'][0]['doubleSided']=False
    doc['materials'][0]['name']=name
    doc['buffers']=[dict(byteLength=len(out))]
    meta=json.dumps(doc,separators=(',',':')).encode()
    meta+=b' '*(-len(meta)%4)
    (root/(name+'.glb')).write_bytes(struct.pack('<4sIII4s',b'glTF',2,28+len(meta)+len(out),len(meta),b'JSON')+meta+struct.pack('<I4s',len(out),b'BIN\0')+out)
    print(name,len(points))
for key,profile in models.items():convert(key,profile)
