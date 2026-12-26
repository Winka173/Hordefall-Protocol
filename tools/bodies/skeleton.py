# One skeleton of 22 joints, every clip on it, written as a single glb.
import json,struct,numpy as np,glob,os,sys
from loops import q_of,m_of
H=os.path.dirname(os.path.abspath(__file__));B=H+"/../dl/base/Universal Base Characters[Standard]/Base Characters/Godot - UE/Superhero_Male_FullBody.gltf"
KEEP="root pelvis spine_01 spine_02 spine_03 neck_01 Head clavicle_l upperarm_l lowerarm_l hand_l clavicle_r upperarm_r lowerarm_r hand_r thigh_l calf_l foot_l ball_l thigh_r calf_r foot_r ball_r".split()
class Rig:
    def __init__(s,path):
        if path.endswith('.glb'):
            b=open(path,'rb').read();n=struct.unpack('<I',b[12:16])[0];s.j=json.loads(b[20:20+n]);s.bin=b[28+n:]
        else:s.j=json.load(open(path));s.bin=open(os.path.dirname(path)+'/'+s.j['buffers'][0]['uri'],'rb').read()
        N=s.j['nodes'];s.name={x.get('name'):i for i,x in enumerate(N)};s.par=[-1]*len(N)
        for i,x in enumerate(N):
            for c in x.get('children',[]):s.par[c]=i
        s.t=np.array([x.get('translation',[0,0,0]) for x in N],float);s.r=np.array([(lambda q:[q[3],*q[:3]])(x.get('rotation',[0,0,0,1])) for x in N],float);s.k=np.array([x.get('scale',[1,1,1]) for x in N],float)
        s.order=[];st=[i for i,p in enumerate(s.par) if p<0]
        while st:
            i=st.pop();s.order.append(i);st+=N[i].get('children',[])
    def acc(s,i):
        a=s.j['accessors'][i];v=s.j['bufferViews'][a['bufferView']];w={'SCALAR':1,'VEC3':3,'VEC4':4,'VEC2':2,'MAT4':16}[a['type']];o=v.get('byteOffset',0)+a.get('byteOffset',0)
        assert a['componentType']==5126;return np.frombuffer(s.bin,'<f4',a['count']*w,o).reshape(a['count'],w).astype(float)
    def world(s,t,r):
        F=len(t);G=np.zeros((F,len(s.par),3,3));P=np.zeros((F,len(s.par),3));M=m_of(r)
        for i in s.order:
            p=s.par[i]
            if p<0:G[:,i]=M[:,i];P[:,i]=t[:,i]
            else:G[:,i]=G[:,p]@M[:,i];P[:,i]=P[:,p]+np.einsum('fab,fb->fa',G[:,p],t[:,i]*s.k[p])
        return G,P
    def rest(s):return s.world(s.t[None],s.r[None])
    def clip(s,name):
        a=[x for x in s.j['animations'] if x['name']==name][0];dur=max(s.acc(m['input'])[-1,0] for m in a['samplers']);F=int(round(dur*30))+1;tt=np.arange(F)/30
        t=np.repeat(s.t[None],F,0);r=np.repeat(s.r[None],F,0)
        for c in a['channels']:
            m=a['samplers'][c['sampler']];x=s.acc(m['input'])[:,0];y=s.acc(m['output']);n=c['target'].get('node')
            if n is None or c['target']['path']=='scale':continue
            if c['target']['path']=='rotation':
                y=y[:,[3,0,1,2]].copy()
                for f in range(1,len(y)):y[f]*=-1 if (y[f]*y[f-1]).sum()<0 else 1
            v=np.stack([np.interp(tt,x,y[:,k]) for k in range(y.shape[1])],-1)
            if c['target']['path']=='rotation':r[:,n]=v/np.linalg.norm(v,axis=1,keepdims=True)
            else:t[:,n]=v
        return s.world(t,r)
base=Rig(B);bG,bP=base.rest();bG,bP=bG[0],bP[0];bi=[base.name[k] for k in KEEP]
RG={k:bG[i] for k,i in zip(KEEP,bi)};RP={k:bP[i] for k,i in zip(KEEP,bi)}
PAR=[]
for k,i in zip(KEEP,bi):
    p=base.par[i]
    while p>=0 and p not in bi:p=base.par[p]
    PAR.append(bi.index(p) if p>=0 else -1)
leg=np.linalg.norm(RP['thigh_l']-RP['calf_l'])+np.linalg.norm(RP['calf_l']-RP['foot_l'])
0 and print('left hand x',RP['hand_l'].round(2),'leg',leg.round(3),'hip',RP['thigh_l'].round(3),'pelvis',RP['pelvis'].round(3),'head',RP['Head'].round(3))
def align(a,b):
    a=a/np.linalg.norm(a);b=b/np.linalg.norm(b);v=np.cross(a,b);c=a@b;K=np.array([[0,-v[2],v[1]],[v[2],0,-v[0]],[-v[1],v[0],0]]);return np.eye(3)+K+K@K/(1+c)

def skeleton():
    nodes=[]
    for i,k in enumerate(KEEP):
        p=PAR[i];g=RG[k] if p<0 else RG[KEEP[p]].T@RG[k];t=RP[k] if p<0 else RG[KEEP[p]].T@(RP[k]-RP[KEEP[p]])
        q=q_of(g[None])[0];nodes.append(dict(name=k,translation=t.tolist(),rotation=[q[1],q[2],q[3],q[0]]));c=[j for j,x in enumerate(PAR) if x==i]
        if c:nodes[-1]["children"]=c
    ibm=[]
    for k in KEEP:
        m=np.eye(4);m[:3,:3]=RG[k].T;m[:3,3]=-RG[k].T@RP[k];ibm.append(m.T.flatten())
    return nodes,np.array(ibm)
def write(path,P,N,C,I,W,U=None):
    nodes,ibm=skeleton();b=bytearray();views=[];accs=[]
    def put(a,t,ct,norm=False,mm=False,target=None):
        views.append(dict(buffer=0,byteOffset=len(b),byteLength=a.nbytes));b.extend(a.tobytes())
        while len(b)%4:b.append(0)
        d=dict(bufferView=len(views)-1,componentType=ct,count=len(a),type=t)
        if norm:d["normalized"]=True
        if mm:d["min"]=a.min(0).tolist();d["max"]=a.max(0).tolist()
        accs.append(d);return len(accs)-1
    at=dict(POSITION=put(P.astype("<f4"),"VEC3",5126,mm=True),NORMAL=put(N.astype("<f4"),"VEC3",5126),COLOR_0=put((C*65535).astype("<u2"),"VEC4",5123,True),JOINTS_0=put(I.astype("u1"),"VEC4",5121),WEIGHTS_0=put(W.astype("<f4"),"VEC4",5126))
    if U is not None:at["TEXCOORD_0"]=put(U.astype("<f4"),"VEC2",5126)
    sk=dict(joints=list(range(len(KEEP))),skeleton=0,inverseBindMatrices=put(ibm.astype("<f4"),"MAT4",5126));M=len(KEEP)
    nodes+= [dict(name="body",mesh=0,skin=0),dict(name="Rig",children=[0,M])]
    j=dict(asset=dict(version="2.0"),scene=0,scenes=[dict(nodes=[M+1])],nodes=nodes,skins=[sk],materials=[dict(name="body",pbrMetallicRoughness=dict(metallicFactor=0,roughnessFactor=.8))],meshes=[dict(name="body",primitives=[dict(attributes=at,material=0)])],accessors=accs,bufferViews=views,buffers=[dict(byteLength=len(b))])
    J=json.dumps(j).encode();J+=b" "*(-len(J)%4);open(path,"wb").write(struct.pack("<III",0x46546C67,2,28+len(J)+len(b))+struct.pack("<II",len(J),0x4E4F534A)+J+struct.pack("<II",len(b),0x4E4942)+bytes(b))
