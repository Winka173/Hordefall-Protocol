# Four-legged bodies: one smooth skin round the frames of game/beast_rig.gd.
#   uv run --no-project --with numpy,scikit-image,fast-simplification python tools/bodies/beast.py [names]
# A body is a set of soft shapes, each held by one bone; how near a point is to
# the shapes also gives the weights. Teeth, claws, horns and eyes are laid on.
import sys,os,json,struct,numpy as np
H=os.path.dirname(os.path.abspath(__file__))
BONES="chest rump neck head jaw tail0 tail1 tail2 up0 low0 paw0 up1 low1 paw1 thigh0 calf0 foot0 toe0 thigh1 calf1 foot1 toe1".split()
ID={k:i for i,k in enumerate(BONES)}
HOCK=.45
V3=lambda *a:np.array(a,float)
def rx(a):c,s=np.cos(a),np.sin(a);return np.array([[1,0,0],[0,c,-s],[0,s,c]])
def lin(h):
    if not isinstance(h,str):return np.array(h,float)
    c=np.array([int(h[i:i+2],16)/255 for i in(0,2,4)]);return np.where(c<=.04045,c/12.92,((c+.055)/1.055)**2.4)
# ---- noise
_r=np.random.RandomState(5).rand(64,64,64)
def noise(p,f=1.,seed=0):
    q=p*f+seed*7.31+100;i=np.floor(q).astype(int);t=q-i;t=t*t*(3-2*t);o=0
    for a in(0,1):
        for b in(0,1):
            for c in(0,1):o=o+_r[(i[:,0]+a)%64,(i[:,1]+b)%64,(i[:,2]+c)%64]*np.where(a,t[:,0],1-t[:,0])*np.where(b,t[:,1],1-t[:,1])*np.where(c,t[:,2],1-t[:,2])
    return o
def ridge(p,f,seed=0):return 1-np.abs(noise(p,f,seed)*2-1)
# ---- soft shapes: distance from points
def cone(a,b,ra,rb,sx=1.):
    """Round cone from a to b, flattened sideways by sx."""
    a,b=np.array(a,float),np.array(b,float)
    def f(p):
        k=np.array([1/sx,1,1]);q=(p-a)*k;d=(b-a)*k;t=np.clip(q@d/max(d@d,1e-9),0,1);r=ra+(rb-ra)*t
        return (np.linalg.norm(q-t[:,None]*d,axis=1)-r)*min(sx,1.)
    return f
def ball(c,size,turn=None):
    c=np.array(c,float);s=np.array(size,float)/2
    def f(p):
        q=p-c
        if turn is not None:q=q@turn
        k=np.linalg.norm(q/s,axis=1);g=np.linalg.norm(q/(s*s),axis=1);return np.where(k<1e-6,-s.min(),k*(k-1)/np.maximum(g,1e-6))
    return f
def loft(rows,at=(0,0,0),pitch=0.):
    """Rings along z: z, width, height, y — the same rows as spine() in the game."""
    R=np.array([list(r[:4]) for r in rows],float);at=np.array(at,float);M=rx(pitch)
    from numpy import interp
    z=R[:,0];zz=np.linspace(z[0],z[-1],80);k=np.ones(9)/9
    sm=lambda v:np.convolve(np.pad(interp(zz,z,v),4,'edge'),k,'valid')
    w,h,y=sm(R[:,1])/2,sm(R[:,2])/2,sm(R[:,3])
    def f(p):
        q=(p-at)@M;t=np.clip(q[:,2],z[0],z[-1]);a,b,c=interp(t,zz,w),interp(t,zz,h),interp(t,zz,y)
        x,v=q[:,0],q[:,1]-c;k_=np.sqrt((x/a)**2+(v/b)**2);g=np.sqrt((x/a**2)**2+(v/b**2)**2)
        d=np.where(k_<1e-5,-np.minimum(a,b),k_*(k_-1)/np.maximum(g,1e-6));o=np.abs(q[:,2]-t)
        return np.where(o>0,np.sqrt(np.maximum(d,0)**2+(o*1.)**2)+np.minimum(d,0)*0,d)
    return f
class Beast:
    def __init__(s,name,row,head,nod=.1,tail=(0,.05,-.58),grid=.0125,tris=5200,melt=.035):
        s.name,s.grid,s.tris,s.melt=name,grid,tris,melt;s.soft=[];s.hard=[];s.T=T=V3(0,row[0],0);sh,hp,w=np.array(row[1],float),np.array(row[2],float),row[3];s.w=w
        s.fore=(row[0]+sh[1])*.523;s.hind=hp[1]*.543;s.at={};s.turn={}
        def put(k,p,a=0.):s.at[k]=np.array(p,float);s.turn[k]=a
        put('chest',T);put('rump',T+V3(0,hp[1]-row[0],hp[2]));put('head',T+np.array(head),nod);h=s.at['head'];put('neck',T+V3(0,(head[1]*.35),head[2]*.62));put('jaw',h,nod)
        t=T+np.array(tail)
        for i in range(3):put(f'tail{i}',t-V3(0,0,.17*i))
        for i in(0,1):
            m=V3(i*2-1,1,1);p=T+sh*m;put(f'up{i}',p,.3);p=p+rx(.3)@V3(0,-s.fore,0);put(f'low{i}',p,-.3);p=p+rx(-.3)@V3(0,-s.fore*.93,0);put(f'paw{i}',p)
            p=hp*m;put(f'thigh{i}',p,-.45);p=p+rx(-.45)@V3(0,-s.hind,0);put(f'calf{i}',p,.35+HOCK);L=s.hind*.94/(2*np.cos(HOCK));p=p+rx(.35+HOCK)@V3(0,-L,0);put(f'foot{i}',p,.35-HOCK);p=p+rx(.35-HOCK)@V3(0,-L*.95,0);put(f'toe{i}',p);s.meta=L
    def to(s,bone,p):return s.at[bone]+rx(s.turn[bone])@np.array(p,float)
    def add(s,bone,f,color,k=None,bump=None):s.soft.append((bone,f,color,s.melt if k is None else k,bump))
    def loft(s,bone,rows,color,k=None,bump=None,at=(0,0,0)):s.add(bone,loft(rows,s.to(bone,at),s.turn[bone]),color,k,bump)
    def ball(s,bone,c,size,color,k=None,turn=None,bump=None):
        R=rx(s.turn[bone]);s.add(bone,ball(s.to(bone,c),size,R if turn is None else R@turn),color,k,bump)
    def cone(s,bone,a,b,ra,rb,color,k=None,sx=1.):s.add(bone,cone(s.to(bone,a),s.to(bone,b),ra,rb,sx),color,k)
    def both(s,fn):
        for i in(0,1):fn(i,i*2-1)
    # hard things, straight in the frame of a bone
    def mesh(s,bone,V,F,color,rough=.6):s.hard.append((bone,np.array([s.to(bone,v) for v in V]),np.array(F),lin(color),rough))
    def rod(s,bone,pts,r,color,sides=5,rough=.6):
        pts=[np.array(p,float) for p in pts];V=[];F=[];n=len(pts)
        for i,p in enumerate(pts):
            d=pts[min(i+1,n-1)]-pts[max(i-1,0)];d/=np.linalg.norm(d);a=np.cross(d,[0,1,0] if abs(d[1])<.9 else [1,0,0]);a/=np.linalg.norm(a);b=np.cross(d,a);q=r[i] if hasattr(r,'__len__') else r
            V+=[p+(a*np.cos(j*2*np.pi/sides)+b*np.sin(j*2*np.pi/sides))*q for j in range(sides)]
        for i in range(n-1):
            for j in range(sides):a,b,c,d=i*sides+j,i*sides+(j+1)%sides,(i+1)*sides+(j+1)%sides,(i+1)*sides+j;F+=[[a,b,c],[a,c,d]]
        for j in range(1,sides-1):F+=[[0,j+1,j],[(n-1)*sides,(n-1)*sides+j,(n-1)*sides+j+1]]
        s.mesh(bone,V,F,color,rough)
    def gem(s,bone,c,size,color,rough=.6,turn=None):
        t=(1+5**.5)/2;V=np.array([[-1,t,0],[1,t,0],[-1,-t,0],[1,-t,0],[0,-1,t],[0,1,t],[0,-1,-t],[0,1,-t],[t,0,-1],[t,0,1],[-t,0,-1],[-t,0,1]],float);V/=np.linalg.norm(V[0])
        F=[[0,11,5],[0,5,1],[0,1,7],[0,7,10],[0,10,11],[1,5,9],[5,11,4],[11,10,2],[10,7,6],[7,1,8],[3,9,4],[3,4,2],[3,2,6],[3,6,8],[3,8,9],[4,9,5],[2,4,11],[6,2,10],[8,6,7],[9,8,1]]
        V=V*np.array(size)/2
        if turn is not None:V=V@np.array(turn).T
        s.mesh(bone,V+np.array(c,float),F,color,rough)
    def ear(s,bone,at,tip,wide,color,inner):
        a,t=np.array(at,float),np.array(tip,float);x=np.array(wide,float);n=np.cross(x,t-a);n/=np.linalg.norm(n);m=a+(t-a)*.45
        V=[a-x,a+x,m+x*.95,t,m-x*.95,a+n*.018,m+n*.03];s.mesh(bone,V,[[0,1,5],[1,2,6],[1,6,5],[2,3,6],[3,4,6],[4,0,5],[4,5,6]],inner,.7);s.mesh(bone,[v-n*.012 for v in V[:5]],[[1,0,4],[1,4,2],[2,4,3]],color,.8);s.mesh(bone,V[:5]+[v-n*.012 for v in V[:5]],[[a_,b_,c_] for i in range(5) for a_,b_,c_ in([i,(i+1)%5,(i+1)%5+5],[i,(i+1)%5+5,i+5])],color,.8)
    def eye(s,at,r,color):
        for x in(-1,1):s.gem('head',V3(at[0]*x,at[1],at[2]),[r*2.6]*3,"1a1312");s.gem('head',V3((at[0]+r*.5)*x,at[1]+r*.15,at[2]+r*.62),[r*1.7]*3,color,.02)
    def teeth(s,bone,c,wide,deep,n,length,up,color="d9cda6"):
        for i in range(n):
            a=-1.45+2.9*i/(n-1);at=np.array(c,float)+V3(np.sin(a)*wide,0,np.cos(a)*deep);l=length*(1.6 if abs(abs(a)-.62)<.24 else .75+.2*np.sin(i*2.3));s.rod(bone,[at-V3(0,up*.012,0),at+V3(np.sin(a)*.01,up*l,.012)],[.008+l*.12,.0015],color,4)
    # ---- legs, for all of them: muscle on top, sinew and bone below
    def legs(s,skin,meat,claw=.05,hoof=False,bone="cfc19a",thick=1.,low=None):
        w=s.w*thick;f=s.fore;h=s.hind;L=s.meta;low=low or skin
        def fore(i,x):
            u,l,p=f'up{i}',f'low{i}',f'paw{i}'
            s.ball(u,(-.015*x*w,.03,-.015),V3(.15,.34,.27)*w,skin,.05*w);s.cone(u,(0,0,0),(0,-f*.6,-.01),.088*w,.062*w,skin,.05,.8)
            s.ball(u,(.02*x*w,-f*.35,-.055*w),V3(.09,.24,.12)*w,meat);s.ball(u,(.02*x*w,-f*.28,.05*w),V3(.09,.25,.1)*w,skin)
            s.cone(u,(0,-f*.55,0),(0,-f,0),.056*w,.047*w,low,.03);s.ball(u,(0,-f,-.025*w),V3(.075,.09,.095)*w,low,.02)
            s.cone(l,(0,0,0),(0,-f*.4,.004),.05*w,.036*w,low,.02);s.cone(l,(0,-f*.4,.004),(0,-f*.92,0),.034*w,.029*w,meat if s.name in('beast90',) else low,.02);s.ball(l,(0,-f*.93,.004),V3(.07,.07,.075)*w,low,.02)
            foot(p,w)
        def rear(i,x):
            t,c,m,p=f'thigh{i}',f'calf{i}',f'foot{i}',f'toe{i}'
            s.ball(t,(-.02*x*w,-.03,-.03*w),V3(.17,.38,.36)*w,skin,.05*w);s.cone(t,(0,-.04,0),(0,-h*.95,.01),.108*w,.06*w,skin,.05,.8);s.ball(t,(.03*x*w,-h*.4,-.07*w),V3(.1,.3,.15)*w,meat)
            s.ball(t,(0,-h,.015*w),V3(.09,.1,.1)*w,low,.025)
            s.cone(c,(0,0,0),(0,-L*.55,-.01),.058*w,.038*w,skin,.03);s.ball(c,(0,-L*.3,-.03*w),V3(.09,.24,.12)*w,meat);s.cone(c,(0,-L*.5,-.005),(0,-L,0),.034*w,.028*w,low,.02);s.ball(c,(0,-L,-.02*w),V3(.055,.09,.085)*w,low,.015)
            s.cone(m,(0,0,0),(0,-L*.92,0),.031*w,.028*w,low,.02);s.rod(c,[(0,-L*.45,-.05*w),(0,-L*.98,-.052*w)],.009*w,bone)
            foot(p,w)
        def foot(p,w):
            y=-s.at[p][1]
            if hoof:
                s.cone(p,(0,0,0),(0,y+.07*w,.02*w),.032*w,.036*w,low,.02)
                for q in(-1,1):s.mesh(p,[V3(q*.004+q*a*.052,b,c)*w+V3(0,y,0) for b,o in((.0,1.),(.085,.72)) for a,c in((0,-.045*o+.02),(1,-.03*o+.02),(.85,.06*o+.03),(0,.085*o+.02))],[[0,1,2],[0,2,3],[4,6,5],[4,7,6],[0,5,1],[0,4,5],[1,6,2],[1,5,6],[2,7,3],[2,6,7],[3,4,0],[3,7,4]],"2a2320",.4)
                return
            s.ball(p,(0,y+.038*w,.035*w),V3(.125,.085,.17)*w,low,.02)
            for j in range(4):
                q=j-1.5;at=V3(q*.032*w,y+.026*w,(.105-.012*abs(q))*w);s.ball(p,at,V3(.036,.052,.075)*w,low,.006);s.rod(p,[at+V3(0,.006,.03)*w,at+V3(0,.004,.03+claw*.6)*w,at+V3(0,-.018,.03+claw)*w],[.0105*w,.008*w,.0015],"cfc7ae",4,.4)
        s.both(fore);s.both(rear)
    # ---- skin, colour, file
    def field(s,p,all_=False):
        d=np.full(len(p),9.);W=np.full((len(p),len(BONES)),9.);C=np.zeros((len(p),3));best=np.full(len(p),9.);S=[]
        for bone,f,color,k,bump in s.soft:
            e=f(p)
            if bump is not None:
                m=np.abs(e)<.08
                if m.any():e=e.copy();e[m]-=bump(p[m])
            i=ID[bone];W[:,i]=np.minimum(W[:,i],e)
            if all_:S.append(e)
            h=np.maximum(k-np.abs(d-e),0)/max(k,1e-6);d=np.minimum(d,e)-h*h*k*.25
        return (d,W,S) if all_ else d
    def build(s,paint,relief=None,ground=True):
        from skimage.measure import marching_cubes
        import fast_simplification as fs
        g=s.grid;lo=np.array([-.75,-.02,-1.35]);hi=np.array([.75,2.2,1.75]);a=[np.arange(l,h,g*4) for l,h in zip(lo,hi)];P=np.stack(np.meshgrid(*a,indexing='ij'),-1);d=s.field(P.reshape(-1,3)).reshape(P.shape[:3])
        near=P[np.abs(d)<g*9];lo=near.min(0)-g*4;hi=near.max(0)+g*4;a=[np.arange(l,h,g) for l,h in zip(lo,hi)];sh=[len(x) for x in a];D=np.full(sh,.2)
        c=np.stack(np.meshgrid(*[np.arange(0,n,8) for n in sh],indexing='ij'),-1).reshape(-1,3)
        mid=np.stack([a[k][np.minimum(c[:,k]+4,sh[k]-1)] for k in range(3)],-1);dm=s.field(mid);use=c[np.abs(dm)<g*4*1.75+.08]
        for i,j,k in use:
            q=np.stack(np.meshgrid(a[0][i:i+8],a[1][j:j+8],a[2][k:k+8],indexing='ij'),-1);e=s.field(q.reshape(-1,3))
            if relief is not None:
                m=np.abs(e)<.05
                if m.any():e[m]-=relief(q.reshape(-1,3)[m])
            D[i:i+8,j:j+8,k:k+8]=e.reshape(q.shape[:3])
        for i,j,k in c[(np.abs(dm)>=g*4*1.75+.08)&(dm<0)]:D[i:i+8,j:j+8,k:k+8]=-.2
        V,F,_,_=marching_cubes(D,0.);V=V*g+np.array([x[0] for x in a]);F=F[:,::-1]
        full=len(F);V,F=fs.simplify(V.astype('f4'),F.astype('i4'),target_count=s.tris);V=V.astype(float)
        mid=V[F].mean(1);n=np.cross(V[F[:,1]]-V[F[:,0]],V[F[:,2]]-V[F[:,0]]);n/=np.maximum(np.linalg.norm(n,axis=1,keepdims=True),1e-12)
        if (s.field(mid+n*.02)<s.field(mid-n*.02)).mean()>.5:F=F[:,::-1];n=-n
        _,W,S=s.field(V,True);w=np.exp(-(W-W.min(1,keepdims=True))/.02);w[w<.02]=0;w/=w.sum(1,keepdims=True)
        _,Wf,S=s.field(mid,True);S=np.array(S).T;k=np.exp(-(S-S.min(1,keepdims=True))/.012);k/=k.sum(1,keepdims=True);C=k@np.array([lin(c) for _,_,c,_,_ in s.soft]);part=np.array(BONES)[Wf.argmin(1)]
        C,R=paint(mid,n,C,part);P_=[V[F].reshape(-1,3)];N=[np.repeat(n,3,0)];Q=[np.concatenate([C,np.broadcast_to(R,(len(C),))[:,None]],1)];K=[w[F].reshape(-1,len(BONES))];M=[mid];NN=[n]
        for bone,v,f,c,r in s.hard:
            m=v[f].mean(1);q=np.cross(v[f[:,1]]-v[f[:,0]],v[f[:,2]]-v[f[:,0]]);q/=np.maximum(np.linalg.norm(q,axis=1,keepdims=True),1e-12);jit=1+.09*(np.random.RandomState(len(M)).rand(len(f),1)-.5)*2
            P_.append(v[f].reshape(-1,3));N.append(np.repeat(q,3,0));Q.append(np.concatenate([np.clip(c[None]*(jit if r>.05 else jit*0+1),0,1),np.full((len(f),1),r)],1));x=np.zeros((len(f)*3,len(BONES)));x[:,ID[bone]]=1;K.append(x);M.append(m);NN.append(q)
        M,NN,Q=map(np.concatenate,(M,NN,Q));ao=np.ones(len(M))
        for h in(.02,.05,.1,.18):ao*=1-.34*np.clip(1-s.field(M+NN*h)/h,0,1)
        glow=Q[:,3]<.05;sh_=ao*(.76+.24*np.clip(M[:,1]/(s.T[1]*1.15),0,1))*(1+.09*NN[:,1]);Q[:,:3]=np.where(glow[:,None],Q[:,:3],np.clip(np.clip(Q[:,:3],0,1)**.74*sh_[:,None],0,1)) # dark hides need lifting: the world has a dim sun
        write(f'{H}/{s.name}.glb',np.concatenate(P_),np.concatenate(N),np.repeat(Q,3,0),np.concatenate(K),s)
        print(s.name,'skin',full,'to',len(F),'all',len(M),'low',round(float(V[:,1].min()),3),flush=True)
def write(path,P,N,C,W,s):
    ix=np.argsort(-W,1)[:,:4];w=np.take_along_axis(W,ix,1);w/=w.sum(1,keepdims=True);b=bytearray();views=[];accs=[]
    def put(a,t,ct,norm=False,mm=False):
        views.append(dict(buffer=0,byteOffset=len(b),byteLength=a.nbytes));b.extend(a.tobytes())
        while len(b)%4:b.append(0)
        d=dict(bufferView=len(views)-1,componentType=ct,count=len(a),type=t)
        if norm:d['normalized']=True
        if mm:d['min']=a.min(0).tolist();d['max']=a.max(0).tolist()
        accs.append(d);return len(accs)-1
    # a flat skeleton: every bone hangs on the root, so a pose is a place
    nodes=[dict(name='root',children=list(range(1,len(BONES)+1)))];ibm=[np.eye(4).T.flatten()]
    for k in BONES:
        a=s.turn[k]/2;nodes.append(dict(name=k,translation=s.at[k].tolist(),rotation=[float(np.sin(a)),0.,0.,float(np.cos(a))]));m=np.eye(4);R=rx(s.turn[k]);m[:3,:3]=R.T;m[:3,3]=-R.T@s.at[k];ibm.append(m.T.flatten())
    at=dict(POSITION=put(P.astype('<f4'),'VEC3',5126,mm=True),NORMAL=put(N.astype('<f4'),'VEC3',5126),COLOR_0=put((np.clip(C,0,1)*65535).astype('<u2'),'VEC4',5123,True),JOINTS_0=put((ix+1).astype('u1'),'VEC4',5121),WEIGHTS_0=put(w.astype('<f4'),'VEC4',5126))
    M=len(nodes);sk=dict(joints=list(range(M)),skeleton=0,inverseBindMatrices=put(np.array(ibm).astype('<f4'),'MAT4',5126));nodes+=[dict(name='body',mesh=0,skin=0),dict(name='Rig',children=[0,M])]
    j=dict(asset=dict(version='2.0'),scene=0,scenes=[dict(nodes=[M+1])],nodes=nodes,skins=[sk],materials=[dict(name='body',pbrMetallicRoughness=dict(metallicFactor=0,roughnessFactor=.8))],meshes=[dict(name='body',primitives=[dict(attributes=at,material=0)])],accessors=accs,bufferViews=views,buffers=[dict(byteLength=len(b))])
    J=json.dumps(j).encode();J+=b' '*(-len(J)%4);open(path,'wb').write(struct.pack('<III',0x46546C67,2,28+len(J)+len(b))+struct.pack('<II',len(J),0x4E4F534A)+J+struct.pack('<II',len(b),0x4E4942)+bytes(b))
# ---- what lies on the skin
def mix(a,b,t):
    t=np.clip(t,0,1)[:,None];return a*(1-t)+(lin(b) if isinstance(b,str) else b)*t
def coat(hide,under,wet="6d1712",cover=.5,seed=1,top=.0,legs=True,mange=None):
    """Hide over the back, torn: what shows below is raw. Returns relief and paint."""
    def torn(p):
        n=noise(p,5.,seed)*.6+noise(p,13.,seed+3)*.3+noise(p,27.,seed+5)*.12
        return n-.51+(cover-.5)*1.4+top*(p[:,1]-.6)
    def relief(p):
        t=torn(p);r=np.where(t>0,.006+.007*ridge(p*np.array([1.4,1.,.45]),24.,seed),0)
        return r-np.where(t<=0,.004*ridge(p*np.array([1.,1.4,.4]),30.,seed+9),0)
    def paint(m,n,C,part):
        t=torn(m);C=C*(.82+.36*noise(m,9.,seed+2))[:,None];body=~np.isin(part,['paw0','paw1','toe0','toe1'])
        raw=mix(C,wet,np.clip(-t*7,0,.75));raw=mix(raw,"c9a58e",.5*(ridge(m*np.array([1.,1.6,.4]),19.,seed+4)>.93))
        h=lin(hide)[None]*(.62+.76*noise(m*np.array([1.,1.,.5]),17.,seed+6))[:,None];h=mix(h,under,np.clip(-n[:,1]*1.1-.1,0,.8))
        if mange:h=mix(h,mange,np.clip((noise(m,6.,seed+8)-.55)*6,0,.8))
        out=np.where(((t>0)&body)[:,None],h,raw);edge=np.abs(t)<.022;out[edge&body]=lin("3a1210")*1.2
        out*=np.random.RandomState(seed).uniform(.9,1.1,(len(m),1));return out,np.where(t>0,.95,.6)
    return relief,paint
def rib_bump(s,z0,z1,n,deep=.009,y0=-.2,y1=.16):
    """Ribs press through, slanting back as they go down."""
    T=s.T
    def f(p):
        q=p-T;t=(q[:,2]+q[:,1]*.35-z0)/(z1-z0);inside=np.clip(np.minimum(t,1-t)*12,0,1)*np.clip((q[:,1]-y0)*14,0,1)*np.clip((y1-q[:,1])*14,0,1);return deep*inside*np.cos(t*n*2*np.pi)
    return f
def dog():
    """The stray that turned: starved, half its coat left."""
    s=Beast('beast8',[.6,(.125,-.04,.32),(.115,.565,-.37),.72],(0,.235,.6),.08,(0,.06,-.5),tris=4600)
    sk="6e4a3c";me="8a3a2c"
    s.loft('chest',[[-.22,.21,.27,.03],[-.02,.25,.34,.0],[.18,.29,.42,-.02],[.34,.27,.38,.01],[.44,.19,.26,.06]],sk,.05,rib_bump(s,-.18,.2,5,.01));s.loft('rump',[[-.12,.19,.2,.05],[.02,.23,.26,.05],[.14,.19,.23,.06]],sk,.09,at=(0,0,-.02));s.cone('rump',(0,.045,.05),(0,.05,.26),.09,.105,sk,.08)
    s.cone('neck',(0,-.06,-.1),(0,.06,.08),.125,.1,sk,.07,.8);s.cone('neck',(0,.03,.02),(0,.12,.17),.095,.085,sk,.05,.85)
    skull(s,sk,me,.92,"ffb431");s.ear('head',(-.075,.09,-.05),(-.13,.24,-.09),(.04,.012,.0),"3b2b22","7d4a40");s.ear('head',(.075,.09,-.05),(.15,.16,-.1),(.04,-.018,.0),"3b2b22","7d4a40")
    s.legs(sk,me,.045,thick=1.)
    tailing(s,sk,"3b2b22",.03,.55)
    knobs(s,-.42,.36,8,.028,lambda z:.165+.012*np.sin(z*9))
    r,p=coat("4a372a","7a6047",cover=.53,seed=3,top=.4,mange="8a6a58");s.build(p,r)
def skull(s,sk,me,k,glow,wide=1.,long=1.,gum="6d1f22",jawcol=None):
    """Long head with an open mouth."""
    K=np.array([wide,1,long])*k
    s.loft('head',[[z*k*long,w*k*wide,h*k,y*k] for z,w,h,y in([-.13,.17,.19,-.02],[-.03,.225,.235,.015],[.06,.215,.205,.022],[.14,.155,.145,.005],[.22,.115,.105,-.01],[.34,.1,.085,-.018],[.385,.075,.06,-.02])],sk,.03)
    for x in(-1,1):s.ball('head',(.075*x*k*wide,-.02*k,.03*k),V3(.075,.14,.15)*k,me,.02);s.ball('head',(.055*x*k*wide,.075*k,.11*k),V3(.06,.035,.09)*k,sk,.02)
    s.gem('head',V3(0,-.0,.392)*K,V3(.06,.045,.04)*k,"171213",.3)
    s.loft('jaw',[[z*k*long,w*k*wide,h*k,y*k] for z,w,h,y in([-.05,.13,.08,-.07],[.06,.12,.06,-.095],[.18,.085,.042,-.105],[.31,.066,.032,-.1])],jawcol or sk,.012)
    for z in np.linspace(.12,.32,5):s.gem('head',V3(0,-.062,z)*K,V3(.085-.1*(z-.12),.014,.06)*k,gum,.5);s.gem('jaw',V3(0,-.075,z-.02)*K,V3(.08-.1*(z-.12),.014,.06)*k,"8f2f31",.5)
    s.rod('jaw',[V3(0,-.07,.08)*K,V3(.008,-.058,.2)*K,V3(.02,-.064,.33)*K],[.024*k,.026*k,.012*k],"b3484a",6,.4)
    s.teeth('head',V3(0,-.055,.17)*K,.05*k*wide,.2*k*long,13,.05*k,-1.);s.teeth('jaw',V3(0,-.082,.14)*K,.043*k*wide,.175*k*long,11,.042*k,1.)
    s.eye((.082*k*wide,.05*k,.125*k),.02*k,glow)
def tailing(s,sk,tip,r,up):
    p=V3(0,0,.05);q=V3(0,.0,-.0)
    for i in range(3):s.cone(f'tail{i}',(0,0,.03 if i==0 else 0),(0,0,-.17),r*(1.25-.28*i),r*(.97-.28*i),sk if i<2 else tip,.02)
def knobs(s,z0,z1,n,size,y,color="cdbf98",bone=None):
    for i in range(n):
        z=z0+(z1-z0)*i/(n-1);b=bone or('rump' if z<-.2 else 'chest');s.gem(b,s.T+V3(0,y(z),z)-s.at[b],V3(size,size*1.8,size*1.5),color,.6,rx(-.35))
def spikes(s,rows,r=.012,color="1c1614"):
    for b,p,d in rows:s.rod(b,[s.T+V3(*p)-s.at[b],s.T+V3(*p)+V3(*d)-s.at[b]],[r,.002],color,4)
def hound():
    """Blood hound: no skin at all, wet red muscle over a bone frame."""
    s=Beast('beast90',[.76,(.15,-.05,.36),(.13,.74,-.44),.8],(0,.25,.7),.1,(0,.05,-.58),tris=5400)
    sk="7d221e";me="a03a2e"
    s.loft('chest',[[-.3,.2,.27,.03],[-.12,.215,.27,.05],[.06,.3,.38,.0],[.26,.35,.48,-.04],[.42,.31,.42,.02],[.52,.22,.28,.08]],sk,.05,rib_bump(s,-.2,.26,6,.014,-.24,.14));s.loft('rump',[[-.15,.15,.18,.04],[.0,.25,.28,.03],[.14,.22,.26,.05]],sk,.09);s.cone('rump',(0,.055,.05),(0,.07,.3),.1,.1,sk,.08,.9)
    s.cone('neck',(0,-.06,-.12),(0,.07,.1),.14,.11,sk,.07,.78);s.cone('neck',(0,.04,.04),(0,.14,.23),.105,.09,sk,.05,.85)
    for x in(-1,1):s.ball('neck',(.07*x,.02,.03),(.07,.16,.3),me,.02,rx(-.5));s.ball('chest',(.13*x,.02,.4),(.09,.3,.2),me,.03,rx(-.4))
    skull(s,sk,me,1.06,"ff9a2e")
    for x in(-1,1):s.ear('head',(.085*x,.1,-.07),(.15*x,.27,-.17),(.035,.0,.02),"3a1a18","702a25")
    s.legs(sk,me,.06);tailing(s,sk,"b9a888",.034,.8)
    knobs(s,-.52,.5,11,.034,lambda z:.185+.11*max(0,z)*z*2+.03*max(0,z));spikes(s,[('chest',(x*.03,.22+.1*z,z),(x*.05,.14,-.1)) for z in np.linspace(.12,.42,5) for x in(-1,0,1)])
    fib=lambda m:ridge(m*np.array([1.5,1.5,.42]),23.,4)
    def paint(m,n,C,part):
        f=fib(m);C=C*(.7+.6*noise(m,8.,2))[:,None];C=mix(C,"c08a76",np.clip((f-.88)*5,0,.3));C=mix(C,"4a0f0d",np.clip((.42-f)*3,0,.7));y=m-s.T
        rib=np.clip((np.cos(((y[:,2]+y[:,1]*.35+.2)/.46)*6*2*np.pi)-.45)*2,0,1)*(np.abs(y[:,0])>.09)*(y[:,1]<.13)*(y[:,1]>-.23)*(y[:,2]>-.24)*(y[:,2]<.3)*(part=='chest');C=mix(C,"cbb48e",rib*.85)
        low=np.isin(part,['paw0','paw1','toe0','toe1','low0','low1','foot0','foot1']);C[low]=mix(C[low],"4b1a17",np.full(low.sum(),.45));return C*np.random.RandomState(2).uniform(.9,1.1,(len(m),1)),.45
    s.build(paint,lambda p:.0055*(fib(p)-.5)*2)
def mastiff():
    """Guard dog grown into its spiked collar."""
    s=Beast('beast91',[.84,(.25,-.06,.42),(.2,.76,-.5),1.32],(0,.17,.84),.1,(0,.08,-.62),tris=6000,grid=.015,melt=.045)
    sk="6b463f";me="8d5348"
    s.loft('chest',[[-.34,.36,.4,.0],[-.1,.44,.48,-.02],[.14,.56,.62,-.01],[.36,.62,.68,.02],[.54,.52,.56,.08],[.64,.4,.44,.1]],sk,.06,rib_bump(s,-.24,.16,4,.014,-.24,.1));s.loft('rump',[[-.18,.26,.28,.08],[.0,.42,.42,.06],[.16,.38,.4,.07]],sk,.12);s.cone('rump',(0,.07,.05),(0,.06,.35),.17,.18,sk,.12,1.05)
    s.cone('neck',(0,-.02,-.1),(0,.1,.2),.235,.2,sk,.08,.95)
    for x in(-1,1):s.ball('chest',(.2*x,.17,.34),(.26,.36,.38),me,.05,rx(-.4));s.ball('chest',(.13*x,-.16,.45),(.24,.3,.24),me,.05);s.ball('neck',(.13*x,.07,.04),(.14,.26,.36),me,.04,rx(-.4))
    k=1.38;skull(s,sk,me,k,"ffdf7a",1.25,.82)
    for x in(-1,1):s.ball('head',(.135*x,-.03,.05),(.16,.27,.22),me,.04);s.ball('head',(.085*x,-.07,.32),(.13,.15,.14),sk,.03);s.ear('head',(.13*x,.13,-.04),(.24*x,.19,-.1),(.0,.03,.04),"3f2522","7d3d36")
    s.legs(sk,me,.05);s.cone('tail0',(0,0,.04),(0,.05,-.13),.06,.035,sk)
    knobs(s,-.56,.5,10,.05,lambda z:.225+.13*max(0,z)+.0*z)
    # collar, chain and spikes
    c=V3(0,.055,.07);R=rx(-.35);ring=lambda r,z,n=14:[c+R@V3(np.cos(a)*r*1.0,np.sin(a)*r*1.04,z) for a in np.linspace(0,2*np.pi,n,endpoint=False)];a,b=ring(.262,-.045),ring(.262,.045);a2,b2=ring(.232,-.045),ring(.232,.045);n=14;V=a+b+a2+b2;F=[]
    for i in range(n):j=(i+1)%n;F+=[[i,j,n+j],[i,n+j,n+i],[n+i,n+j,3*n+j],[n+i,3*n+j,3*n+i],[2*n+i,j,i],[2*n+i,2*n+j,j]]
    s.mesh('neck',V,F,"2b2522",.6)
    for i in range(11):t=i*2*np.pi/11+.2;s.rod('neck',[c+R@V3(np.cos(t)*.25,np.sin(t)*.26,0),c+R@V3(np.cos(t)*.36,np.sin(t)*.37,.01)],[.028,.002],"9a9a92",5,.4)
    for i in range(5):s.rod('neck',[c+V3(.02+.012*i,-.27-.055*i,.06-.01*i),c+V3(.03+.012*i,-.335-.055*i,.06-.01*i)],.018 if i%2 else .026,"77776f",5,.4)
    r,p=coat("54403a","7d5a4e",cover=.5,seed=11,top=.3,mange="8d6257");s.build(p,r)
def tusker():
    s=Beast('beast93',[.74,(.23,-.1,.36),(.2,.62,-.5),1.12],(0,-.02,.68),.22,(0,.1,-.68),tris=6200,grid=.0145,melt=.045)
    sk="5d463b";me="7d4c3c"
    s.loft('chest',[[-.4,.46,.54,-.02],[-.1,.54,.64,-.01],[.16,.58,.74,.04],[.36,.56,.76,.07],[.54,.46,.6,.03],[.64,.36,.44,.0]],sk,.07);s.loft('rump',[[-.18,.24,.26,.1],[.0,.42,.46,.08],[.2,.46,.52,.08]],sk,.12)
    s.cone('neck',(0,0,-.1),(0,-.02,.2),.24,.2,sk,.08);s.loft('head',[[-.12,.36,.46,.02],[.04,.38,.44,.0],[.2,.28,.32,-.06],[.36,.2,.21,-.12],[.48,.17,.17,-.14],[.53,.15,.15,-.14]],sk,.04)
    for x in(-1,1):s.ball('head',(.13*x,-.05,.12),(.13,.24,.24),me,.04);s.ball('chest',(.2*x,.12,.34),(.2,.5,.4),me,.06)
    s.gem('head',(0,-.14,.545),(.16,.155,.05),"8c5b4e",.4)
    for x in(-1,1):
        s.gem('head',(.035*x,-.14,.57),(.035,.05,.02),"1f1514",.4);s.ear('head',(.15*x,.17,-.02),(.3*x,.32,-.1),(.05,-.03*x,.03),"352a26","7b4d43")
        s.rod('head',[(.09*x,-.2,.34),(.2*x,-.2,.46),(.27*x,-.09,.56),(.27*x,.04,.6),(.23*x,.15,.57)],[.045,.044,.036,.024,.003],"d8caa0",6,.4);s.rod('head',[(.09*x,-.18,.26),(.17*x,-.12,.33),(.19*x,-.03,.34)],[.028,.022,.002],"cfc198",5,.4)
    s.eye((.145,.055,.2),.02,"ff7a3a")
    s.loft('jaw',[[-.04,.22,.13,-.21],[.16,.17,.09,-.235],[.36,.12,.06,-.24]],"3f2f29",.02);s.teeth('jaw',(0,-.2,.2),.06,.17,8,.045,1.)
    s.legs(sk,me,.03,True,thick=1.);
    for i in range(3):s.cone(f'tail{i}',(0,0,.03),(0,-.02,-.1),.018,.013,sk)
    for x in(-1,1):
        for i in range(3):s.rod('rump',[(.19*x,.17-.02*i,.1+.1*i),(.25*x,.05,.1+.1*i),(.235*x,-.09,.12+.1*i)],[.016,.018,.012],"cdbf98",5)
    spikes(s,[('chest' if z>-.25 else 'rump',(x*.05,.26+.36*(z+.5)*.55-.28*max(0,z-.2)*2*max(0,z-.2),z),(x*.05,.2,-.1)) for z in np.linspace(-.52,.46,13) for x in(-1,-.35,.35,1)],.015,"1f1917")
    for i in range(7):
        p=s.T+V3(.17*np.sin(i*2.4),.3+.02*np.cos(i*1.7),-.5+.05*(i%4))-s.at['rump'];s.rod('rump',[p-V3(0,.05,0),p+V3(.02,.07,0)],.014,"c9bd98");s.gem('rump',p+V3(.02,.085,0),(.13,.055,.13),"a8703f" if i%2 else "8f944c",.8)
    r,p=coat("41332d","6b5243",cover=.57,seed=21,top=.3,mange="6d5a48");s.build(p,r)
def bear():
    s=Beast('beast94',[.98,(.31,-.08,.5),(.27,.84,-.56),1.75],(0,.14,.98),.16,(0,.12,-.76),tris=7000,grid=.018,melt=.06)
    sk="4d3b30";me="6a4a3a"
    s.loft('chest',[[-.46,.66,.7,-.02],[-.1,.74,.8,-.01],[.2,.78,.9,.04],[.48,.76,.9,.1],[.7,.6,.7,.12],[.8,.46,.54,.12]],sk,.09);s.loft('rump',[[-.24,.36,.4,.1],[-.04,.6,.6,.09],[.2,.68,.72,.1]],sk,.16)
    s.cone('neck',(0,0,-.1),(0,.05,.3),.32,.25,sk,.1);s.loft('head',[[-.16,.42,.44,.0],[.0,.5,.47,.03],[.14,.42,.39,.02],[.25,.28,.25,-.03],[.4,.23,.18,-.05],[.47,.17,.12,-.05]],sk,.05)
    for x in(-1,1):s.ball('chest',(.29*x,.16,.5),(.3,.62,.5),sk,.08);s.ball('head',(.17*x,-.06,.03),(.2,.3,.28),me,.05);s.ball('head',(.19*x,.22,-.02),(.16,.16,.09),sk,.02)
    s.gem('head',(0,-.02,.485),(.12,.085,.06),"17110f",.3);s.eye((.15,.085,.215),.026,"ffb84a")
    # half of the face is bare skull
    s.ball('head',(-.1,.075,.1),(.27,.27,.36),"b3a27c",.03);s.ball('head',(-.05,-.005,.34),(.12,.11,.27),"a8966f",.02);s.ball('head',(-.17,-.0,.13),(.07,.06,.26),"b3a27c",.015);s.gem('head',(-.185,.085,.245),(.12,.12,.11),"150f0e",.4);s.gem('head',(-.205,.088,.295),(.045,.045,.045),"ff5d34",.02)
    s.loft('jaw',[[-.06,.32,.15,-.17],[.16,.24,.11,-.19],[.41,.16,.07,-.18]],"3a2d26",.02);s.teeth('head',(0,-.12,.22),.1,.23,13,.085,-1.);s.teeth('jaw',(0,-.145,.2),.082,.215,11,.08,1.);s.rod('jaw',[(0,-.12,.1),(.01,-.1,.26),(.03,-.12,.42)],[.04,.045,.02],"9f4548",6,.4)
    for z in np.linspace(.14,.38,5):s.gem('head',(0,-.115,z),(.19-.12*(z-.14),.02,.08),"6d1f22",.5)
    s.legs(sk,me,.11,thick=.92);s.ball('tail0',(0,0,-.02),(.16,.16,.18),sk)
    for i in range(6):z=-.12+.095*i;s.rod('chest',[(.3,.24,z),(.39,.08,z+.01),(.385,-.08,z+.02),(.32,-.24,z+.05)],[.022,.026,.024,.016],"cdbf98",5)
    s.ball('chest',(.345,-.02,.12),(.1,.42,.56),"5b1717",.02)
    for i in range(3):
        a=V3(-.2+.13*i,.36,-.05+.2*i);b=a+V3(-.07+.05*i,.45,-.19);s.rod('chest',[a,b],.012,"8a6b43",5)
        for d in(-1,1):s.mesh('chest',[b+V3(0,-.13,.055),b+V3(.045*d,-.1,.04),b+V3(.045*d,.0,-.005),b+V3(0,-.0,.0)],[[0,1,2],[0,2,3],[2,1,0],[3,2,0]],"c04a32",.8)
    r,p=coat("46352b","6e5746",cover=.6,seed=31,top=.15,mange="5d4a3c")
    def paint(m,n,C,part):
        out,R=p(m,n,C,part);q=(m-s.at['head'])@rx(s.turn['head']);bare=(part=='head')&(q[:,0]<.015)&(q[:,2]>.0)&(q[:,1]>-.08);out[bare]=mix(lin("a8966f")*(.7+.6*noise(m[bare],14.,3))[:,None],"4a2a20",np.clip((ridge(m[bare],11.,8)-.9)*9,0,.8));w=m-s.T;hole=(part=='chest')&(w[:,0]>.27)&(np.abs(w[:,1]+.02)<.23)&(w[:,2]>-.16)&(w[:,2]<.4);out[hole]=lin("641816")*(.7+.6*noise(m[hole],12.,5))[:,None];return out,R
    s.build(paint,r)
def stag():
    s=Beast('beast98',[1.2,(.15,-.08,.4),(.15,1.16,-.46),.78],(0,.68,.8),.24,(0,.1,-.58),tris=5600,grid=.0135)
    sk="6b5541";me="7d3a2e"
    s.at['neck']=s.T+V3(0,.26,.52)
    s.loft('chest',[[-.3,.29,.35,.0],[-.04,.31,.42,-.01],[.2,.36,.5,-.02],[.4,.32,.47,.03],[.5,.24,.36,.08]],sk,.05,rib_bump(s,-.24,.26,6,.013,-.22,.14));s.loft('rump',[[-.16,.18,.22,.06],[.0,.31,.35,.04],[.16,.28,.34,.04]],sk,.1);s.cone('rump',(0,.03,.05),(0,.03,.3),.13,.14,sk,.1)
    s.cone('chest',(0,.05,.4),(0,.24,.52),.16,.13,sk,.06,.8);s.cone('neck',(0,-.05,-.03),(0,.2,.14),.125,.095,sk,.05,.8);s.cone('neck',(0,.2,.14),(0,.4,.25),.095,.08,sk,.04,.85)
    bone="cdbf98";s.loft('head',[[-.12,.17,.18,-.01],[.0,.22,.21,.0],[.1,.18,.17,-.015],[.2,.12,.115,-.04],[.34,.095,.085,-.06],[.42,.075,.06,-.065]],bone,.02);s.ball('head',(0,.02,-.09),(.21,.2,.16),sk,.02)
    for x in(-1,1):
        s.gem('head',(.088*x,.03,.1),(.07,.085,.09),"15110f",.4);s.gem('head',(.1*x,.03,.118),(.036,.036,.036),"9dff6a",.02);s.gem('head',(.025*x,-.045,.415),(.025,.03,.03),"15110f",.4)
        s.ear('head',(.1*x,.05,-.1),(.28*x,.09,-.15),(.0,.035,.0),"59452f","9b6f5c")
        pts=[V3(.07*x,.1,-.04),V3(.2*x,.32,-.15),V3(.38*x,.5,-.15),V3(.5*x,.7,-.04),V3(.52*x,.9,.06),V3(.44*x,1.06,.14)];s.rod('head',pts,[.04,.034,.03,.026,.02,.004],"b19c70",6,.6)
        for i in range(1,5):p=pts[i];s.rod('head',[p,p+V3(-.01*x,.1,.13),p+V3(-.03*x,.23-.02*i,.2)],[.024,.017,.002],"c9b88c",5);s.rod('head',[p,p+V3(.1*x,.06,-.06),p+V3(.18*x,.17,-.09)],[.022,.015,.002],"c9b88c",5)
        s.mesh('head',[(.36*x,.5,-.14),(.44*x,.6,-.09),(.47*x,.38,-.06),(.41*x,.22,-.07),(.35*x,.3,-.1)],[[0,1,2],[0,2,3],[0,3,4],[2,1,0],[3,2,0],[4,3,0]],"8d3a30" if x>0 else "4c5a63",.9)
    s.loft('jaw',[[-.03,.12,.07,-.11],[.16,.085,.045,-.13],[.32,.06,.035,-.135]],"b8a77f",.01);s.teeth('head',(0,-.085,.16),.05,.2,9,.045,-1.);s.teeth('jaw',(0,-.105,.14),.04,.17,8,.04,1.)
    s.legs(sk,me,.03,True,thick=1.);s.ball('tail0',(0,-.05,-.03),(.09,.2,.08),"a08a68")
    rs=np.random.RandomState(4)
    # moss hangs from neck and back
    for i in range(34):
        z=rs.uniform(-.5,.55);x=rs.uniform(-1,1);b='rump' if z<-.24 else 'chest';y=.2+(.35*max(0,z-.35));p=s.T+V3(.15*x,y-.05*abs(x),z)-s.at[b];l=rs.uniform(.12,.3);o=np.sign(x)*(.04+.05*abs(x));s.rod(b,[p,p+V3(o*1.7,-l*.4,.01),p+V3(o*2.1,-l,.0)],[.024,.017,.002],["5f6f34","6b7338","4d5c2c"][i%3],4,.95)
    for i in range(9):z=-.45+.11*i;b='rump' if z<-.24 else 'chest';s.gem(b,s.T+V3(.05*np.sin(i*2.2),.205,z)-s.at[b],(.15,.05,.13),["5f6f34","75803f"][i%2],.95)
    r,p=coat("5f4a37","95805f",cover=.52,seed=41,top=.15,mange="75593f")
    def paint(m,n,C,part):
        out,R=p(m,n,C,part);q=(m-s.at['head'])@rx(s.turn['head']);bare=(part=='jaw')|(part=='head')&(q[:,2]>-.05);out[bare]=lin(bone)*(.72+.45*noise(m[bare],16.,3))[:,None];return out,R
    s.build(paint,r)
if __name__=='__main__':
    for k in sys.argv[1:] or ['dog','hound','mastiff','tusker','bear','stag']:globals()[k]()
