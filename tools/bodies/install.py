# install.py GAMEBODIES name ... : copies bodies and clips into the game. Colours
# are stored as sRGB in eight bits there, weights in eight bits too. New bodies
# get import settings without LODs (far shadows lost their legs) .
import json,struct,numpy as np,sys,os
H=os.path.dirname(os.path.abspath(__file__));G=sys.argv[1]
SET='\n[params]\n\n'+'\n'.join('meshes/ensure_tangents=false meshes/generate_lods=false meshes/create_shadow_meshes=false meshes/light_baking=0 animation/import=false'.split())+'\n'
for n in sys.argv[2:]:
    b=open(f'{H}/{n}.glb','rb').read();k=struct.unpack('<I',b[12:16])[0];j=json.loads(b[20:20+k]);o=28+k;at=j['meshes'][0]['primitives'][0]['attributes'];new=bytearray();V=j['bufferViews'];A=j['accessors']
    for i,a in enumerate(A):
        v=V[a['bufferView']];x=b[o+v.get('byteOffset',0):o+v.get('byteOffset',0)+v['byteLength']]
        if i==at['COLOR_0']:
            c=np.frombuffer(x,'<u2').reshape(-1,4)/65535.;d=c.copy();y=c[:,:3];d[:,:3]=np.where(y<=.0031308,y*12.92,1.055*np.maximum(y,1e-9)**(1/2.4)-.055);x=(d*255+.5).astype('u1').tobytes();a['componentType']=5121
        if i==at['WEIGHTS_0'] and a['componentType']==5126:
            w=np.floor(np.frombuffer(x,'<f4').reshape(-1,4)*255+.5);w[:,0]+=255-w.sum(1);x=w.astype('u1').tobytes();a['componentType']=5121;a['normalized']=True
        v['byteOffset']=len(new);v['byteLength']=len(x);new+=x
        while len(new)%4:new.append(0)
    j['buffers']=[dict(byteLength=len(new))];J=json.dumps(j).encode();J+=b' '*(-len(J)%4)
    open(f'{G}/{n}.glb','wb').write(struct.pack('<III',0x46546C67,2,28+len(J)+len(new))+struct.pack('<II',len(J),0x4E4F534A)+J+struct.pack('<II',len(new),0x4E4942)+bytes(new))
    if not os.path.exists(f'{G}/{n}.glb.import'):open(f'{G}/{n}.glb.import','w',newline='\n').write('[remap]\n\nimporter="scene"\ntype="PackedScene"\n'+SET)
    print(n,(len(new)+len(J))//1024,'KB')
if os.path.exists(f'{H}/moves.glb'):
    open(f'{G}/moves.glb','wb').write(open(f'{H}/moves.glb','rb').read())
    m=json.load(open(f'{H}/moves.json'));t='extends RefCounted\n# Metres per second, seconds, and where in the loop the left foot is ahead.\nconst ROW={\n'+',\n'.join(f'\t"{k}":[{v["speed"]},{v["len"]},{v.get("ahead",0.)}]' for k,v in m.items())+'}\n';open(f'{G}/moves.gd','w',newline='\n').write(t)
