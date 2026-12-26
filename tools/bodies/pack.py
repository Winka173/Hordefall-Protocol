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
print('left hand x',RP['hand_l'].round(2),'leg',leg.round(3),'hip',RP['thigh_l'].round(3),'pelvis',RP['pelvis'].round(3),'head',RP['Head'].round(3))
def align(a,b):
    a=a/np.linalg.norm(a);b=b/np.linalg.norm(b);v=np.cross(a,b);c=a@b;K=np.array([[0,-v[2],v[1]],[v[2],0,-v[0]],[-v[1],v[0],0]]);return np.eye(3)+K+K@K/(1+c)
CLIPS={}
# ---- motion capture
MAP=dict(pelvis='Hips',spine_01='Chest',spine_02='Chest3',spine_03='Chest4',neck_01='Neck',Head='Head')
for s,L in(('l','Left'),('r','Right')):MAP.update({'clavicle_'+s:L+'Collar','upperarm_'+s:L+'Shoulder','lowerarm_'+s:L+'Elbow','hand_'+s:L+'Wrist','thigh_'+s:L+'Hip','calf_'+s:L+'Knee','foot_'+s:L+'Ankle','ball_'+s:L+'Toe'})
fix={}
for s,x in(('l',1),('r',-1)):
    for a,b in(('upperarm','lowerarm'),('lowerarm','hand')):fix[a+'_'+s]=align(RP[b+'_'+s]-RP[a+'_'+s],np.array([x,0,0.]))
    fix['hand_'+s]=fix['lowerarm_'+s]
    for a,b in(('thigh','calf'),('calf','foot')):fix[a+'_'+s]=align(RP[b+'_'+s]-RP[a+'_'+s],np.array([0,-1.,0]))
for p in sorted(glob.glob(H+'/loops/*.npz')):
    z=np.load(p);n=list(z['names']);G=z['G'];F=len(G);W={}
    for k,v in MAP.items():W[k]=G[:,n.index(v)]@fix.get(k,np.eye(3))@RG[k]
    r=z['root'];pos=np.stack([r[:,0]*leg,RP['pelvis'][1]+(r[:,1]-(43.744+43.214+9.7-.14)/86.957)*leg,r[:,2]*leg],-1)
    CLIPS[os.path.basename(p)[:-4]]=(W,pos,float(z['speed'])*leg)
# ---- drawn clips
U2=Rig(H+"/../dl/ual2/Universal Animation Library 2 [Standard]/Unreal-Godot/UAL2_Standard.glb");U1=Rig(H+"/../dl/ual1/Animation Library[Standard]/Godot/AnimationLibrary_Godot_Standard.glb")
RIGI=dict(pelvis='DEF-hips',spine_01='DEF-spine.001',spine_02='DEF-spine.002',spine_03='DEF-spine.003',neck_01='DEF-neck',Head='DEF-head')
for s,L in(('l','.L'),('r','.R')):RIGI.update({a+'_'+s:'DEF-'+b+L for a,b in dict(clavicle='shoulder',upperarm='upper_arm',lowerarm='forearm',hand='hand',thigh='thigh',calf='shin',foot='foot',ball='toe').items()})
def drawn(rig,name,mp,out):
    g0,p0=rig.rest();G,P=rig.clip(name);W={}
    for k in KEEP[1:]:
        i=rig.name[mp.get(k,k)];W[k]=G[:,i]@np.swapaxes(g0[0,i],0,1)@RG[k]
    i=rig.name[mp.get('pelvis','pelvis')];rat=RP['pelvis'][1]/p0[0,i,1];CLIPS[out]=(W,P[:,i]*rat,0.)
for n in "Zombie_Idle_Loop Zombie_Scratch Zombie_Walk_Fwd_Loop Hit_Knockback LayToIdle Melee_Hook OverhandThrow Chest_Open Slide_Start Slide_Loop Slide_Exit".split():drawn(U2,n,{},'U_'+n)
for n in "Crouch_Fwd_Loop Death01 Hit_Chest Hit_Head Idle_Loop Jog_Fwd_Loop Sprint_Loop Walk_Loop Roll Pistol_Idle_Loop Pistol_Shoot Pistol_Reload Interact PickUp_Table Punch_Cross".split():drawn(U1,n,RIGI,'U_'+n)
# ---- write
def build(path,names):
    bin_=bytearray();views=[];accs=[]
    def put(a,t,mm=False):
        a=np.asarray(a,'<f4' if t!='J' else 'u1');views.append(dict(buffer=0,byteOffset=len(bin_),byteLength=a.nbytes));bin_.extend(a.tobytes())
        while len(bin_)%4:bin_.append(0)
        d=dict(bufferView=len(views)-1,componentType=5126 if t!='J' else 5121,count=len(a),type={'S':'SCALAR','V':'VEC3','Q':'VEC4','M':'MAT4','J':'VEC4'}[t])
        if mm:d['min']=np.atleast_1d(a.min(0)).tolist();d['max']=np.atleast_1d(a.max(0)).tolist()
        accs.append(d);return len(accs)-1
    nodes=[];T0=[]
    for i,k in enumerate(KEEP):
        p=PAR[i];g=RG[k] if p<0 else RG[KEEP[p]].T@RG[k];t=RP[k] if p<0 else RG[KEEP[p]].T@(RP[k]-RP[KEEP[p]])
        q=q_of(g[None])[0];nodes.append(dict(name=k,translation=t.tolist(),rotation=[q[1],q[2],q[3],q[0]]));T0.append((g,t))
        c=[j for j,x in enumerate(PAR) if x==i]
        if c:nodes[-1]['children']=c
    ibm=[]
    for k in KEEP:
        m=np.eye(4);m[:3,:3]=RG[k].T;m[:3,3]=-RG[k].T@RP[k];ibm.append(m.T.flatten())
    sk=dict(joints=list(range(len(KEEP))),skeleton=0,inverseBindMatrices=put(ibm,'M'))
    pv=put([[0,0,0],[.001,0,0],[0,.001,0]],'V',True);jv=put([[1,0,0,0]]*3,'J');wv=put([[1,0,0,0]]*3,'Q')
    anims=[];meta={}
    for n in names:
        W,pos,sp=CLIPS[n];F=len(pos);ti=put(np.arange(F)/30,'S',True);sm=[];chn=[]
        for i,k in enumerate(KEEP):
            if k=='root':continue
            p=KEEP[PAR[i]];g=W[k] if p in W else W[k]
            g=(np.swapaxes(W[p],1,2) if p in W else RG[p].T[None])@W[k];q=q_of(g)
            for f in range(1,F):q[f]*=-1 if (q[f]*q[f-1]).sum()<0 else 1
            q/=np.linalg.norm(q,axis=1,keepdims=True)
            sm.append(dict(input=ti,output=put(q[:,[1,2,3,0]],'Q')));chn.append(dict(sampler=len(sm)-1,target=dict(node=i,path='rotation')))
        i=KEEP.index('pelvis');v=(pos-RP['root'])@RG['root'];sm.append(dict(input=ti,output=put(v,'V')));chn.append(dict(sampler=len(sm)-1,target=dict(node=i,path='translation')))
        anims.append(dict(name=n,samplers=sm,channels=chn));meta[n]=dict(speed=round(sp,3),len=round((F-1)/30,3))
    M=len(KEEP);nodes.append(dict(name='probe',mesh=0,skin=0));nodes.append(dict(name='Rig',children=[0,M]))
    j=dict(asset=dict(version='2.0'),scene=0,scenes=[dict(nodes=[M+1])],nodes=nodes,skins=[sk],meshes=[dict(name='probe',primitives=[dict(attributes=dict(POSITION=pv,JOINTS_0=jv,WEIGHTS_0=wv))])],animations=anims,accessors=accs,bufferViews=views,buffers=[dict(byteLength=len(bin_))])
    J=json.dumps(j).encode();J+=b' '*(-len(J)%4);open(path,'wb').write(struct.pack('<III',0x46546C67,2,28+len(J)+len(bin_))+struct.pack('<II',len(J),0x4E4F534A)+J+struct.pack('<II',len(bin_),0x4E4942)+bytes(bin_))
    json.dump(meta,open(path[:-4]+'.json','w'),indent=0);print(path,len(names),round((len(J)+len(bin_))/1e6,2),'MB')
if __name__=='__main__':
    build(H+'/all.glb',sorted(CLIPS))
