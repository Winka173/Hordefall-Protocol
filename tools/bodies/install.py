# Copies bodies and clips into the game. Colours are stored as sRGB there,
# because Godot keeps vertex colours in eight bits.
import json,struct,numpy as np,sys,os
H=os.path.dirname(os.path.abspath(__file__));G=sys.argv[1]
for n in sys.argv[2:]:
    b=bytearray(open(f'{H}/{n}.glb','rb').read());k=struct.unpack('<I',b[12:16])[0];j=json.loads(bytes(b[20:20+k]));o=28+k
    a=j['accessors'][j['meshes'][0]['primitives'][0]['attributes']['COLOR_0']];v=j['bufferViews'][a['bufferView']];s=o+v.get('byteOffset',0)
    c=np.frombuffer(bytes(b[s:s+a['count']*8]),'<u2').reshape(-1,4)/65535.;d=c.copy();x=c[:,:3];d[:,:3]=np.where(x<=.0031308,x*12.92,1.055*np.maximum(x,1e-9)**(1/2.4)-.055)
    b[s:s+a['count']*8]=(d*65535+.5).astype('<u2').tobytes();open(f'{G}/{n}.glb','wb').write(b);print(n,len(b)//1024,'KB')
open(f'{G}/moves.glb','wb').write(open(f'{H}/moves.glb','rb').read())
m=json.load(open(f'{H}/moves.json'));t='extends RefCounted\n# Metres per second, seconds, and where in the loop the left foot is ahead.\nconst ROW={\n'+',\n'.join(f'\t"{k}":[{v["speed"]},{v["len"]},{v.get("ahead",0.)}]' for k,v in m.items())+'}\n';open(f'{G}/moves.gd','w',newline='\n').write(t)
