# Tools to dress the plain body: cloth cut from the skin itself, straps and
# pouches laid on its surface, colour with baked shade, one glb on 22 joints.
import bpy,bmesh,sys,os,math,json,struct,random
import numpy as np
from mathutils import Vector,Matrix,noise,Quaternion
from mathutils.bvhtree import BVHTree
H=os.path.dirname(os.path.abspath(__file__));sys.path.insert(0,H)
KEEP="root pelvis spine_01 spine_02 spine_03 neck_01 Head clavicle_l upperarm_l lowerarm_l hand_l clavicle_r upperarm_r lowerarm_r hand_r thigh_l calf_l foot_l ball_l thigh_r calf_r foot_r ball_r".split()
ID={k:i for i,k in enumerate(KEEP)}
def lin(h):
    c=np.array([int(h[i:i+2],16)/255 for i in(0,2,4)]);return np.where(c<=.04045,c/12.92,((c+.055)/1.055)**2.4)
class Body:
    def __init__(s,slim={},curl=(62,62),female=False,sub=1,seed=1):
        s.rng=random.Random(seed);s.parts=[]
        bpy.ops.wm.read_factory_settings(use_empty=True)
        bpy.ops.import_scene.gltf(filepath=H+"/../dl/base/Universal Base Characters[Standard]/Base Characters/Godot - UE/Superhero_"+("Female" if female else "Male")+"_FullBody.gltf")
        arm=[o for o in bpy.data.objects if o.type=='ARMATURE'][0];s.J={b.name:np.array(arm.matrix_world@b.head_local) for b in arm.data.bones}
        meshes=[o for o in bpy.data.objects if o.type=='MESH' and o.find_armature()]
        big=max(meshes,key=lambda o:len(o.data.vertices))
        s.skin=s.take(big,sub);s.eyes=[s.take(o,0) for o in meshes if o!=big]
        for m in [s.skin]+s.eyes:s.shape(m,slim,curl)
        s.near=BVHTree.FromPolygons(s.skin['V'].tolist(),s.skin['F'].tolist())
    def take(s,o,sub):
        for m in list(o.modifiers):o.modifiers.remove(m)
        bpy.context.view_layer.objects.active=o
        bm=bmesh.new();bm.from_mesh(o.data);bmesh.ops.remove_doubles(bm,verts=bm.verts,dist=1e-5);bmesh.ops.triangulate(bm,faces=bm.faces);bm.to_mesh(o.data);bm.free()
        if sub:
            m=o.modifiers.new("s",'SUBSURF');m.levels=sub;m.subdivision_type='CATMULL_CLARK'
        me=bpy.data.meshes.new_from_object(o.evaluated_get(bpy.context.evaluated_depsgraph_get()),preserve_all_data_layers=True,depsgraph=bpy.context.evaluated_depsgraph_get())
        bm=bmesh.new();bm.from_mesh(me);bmesh.ops.triangulate(bm,faces=bm.faces);bm.transform(o.matrix_world);bm.to_mesh(me);bm.free();me.update()
        n=len(me.vertices);V=np.empty(n*3);me.vertices.foreach_get('co',V);N=np.empty(n*3);me.vertices.foreach_get('normal',N);F=np.empty(len(me.polygons)*3,int);me.polygons.foreach_get('vertices',F)
        g=[x.name for x in o.vertex_groups];W=np.zeros((n,len(g)))
        for v in me.vertices:
            for e in v.groups:W[v.index,e.group]=e.weight
        W/=np.maximum(W.sum(1,keepdims=True),1e-9)
        return dict(V=V.reshape(-1,3),N=N.reshape(-1,3),F=F.reshape(-1,3),W=W,g=g)
    def shape(s,m,slim,curl):
        V=m['V'];W=m['W'];g=m['g'];J=s.J;out=np.zeros_like(V)
        nxt=dict(pelvis='spine_01',spine_01='spine_02',spine_02='spine_03',spine_03='neck_01',neck_01='Head')
        for t in 'lr':nxt.update({'clavicle_'+t:'upperarm_'+t,'upperarm_'+t:'lowerarm_'+t,'lowerarm_'+t:'hand_'+t,'thigh_'+t:'calf_'+t,'calf_'+t:'foot_'+t})
        def deform(k,V):
            b=k.rstrip('lr').rstrip('_') if k[-2:] in('_l','_r') else k;q=slim.get(k,slim.get(b,None))
            if b not in slim and any(b.startswith(f) for f in('index','middle','ring','pinky','thumb')):q=slim.get('hand',None);k0='hand_'+k[-1]
            else:k0=k
            if q is None:return V
            a=J[k0]
            if k0 in nxt:
                d=J[nxt[k0]]-a;d/=np.linalg.norm(d);p=a+((V-a)@d)[:,None]*d
                q=np.array(q if hasattr(q,'__len__') else (q,q,q));return p+(V-p)*q
            return a+(V-a)*q
        for i,k in enumerate(g):
            if W[:,i].any():out+=W[:,i:i+1]*deform(k,V)
        rest=1-W.sum(1,keepdims=True);V=out+rest*V
        # hands closed around something
        for t,x,deg in(('l',1,curl[0]),('r',-1,curl[1])):
            for f in('index','middle','ring','pinky','thumb'):
                M=np.eye(4);acc=np.zeros_like(V);tot=np.zeros(len(V))
                for j in range(1,4):
                    k=f'{f}_0{j}_{t}'
                    if k not in g:continue
                    h=np.array(slim.get('hand',1));p=J['hand_'+t]+(J[k]-J['hand_'+t])*(h if h.ndim==0 else h)
                    ang=math.radians(deg*(.38 if f=='thumb' else (1.,1.15,.7)[j-1]))
                    ax=Vector((0,x,0)) if f!='thumb' else Vector((x*.35,x*.6,-.6 if x>0 else .6)).normalized()
                    R=np.array(Matrix.Rotation(ang,4,ax));A=np.eye(4);A[:3,3]=p;Bm=np.eye(4);Bm[:3,3]=-p;M=M@A@R@Bm
                    w=W[:,g.index(k)]+(W[:,g.index(f"{f}_04_leaf_{t}")] if j==3 and f"{f}_04_leaf_{t}" in g else 0);acc+=w[:,None]*(V@M[:3,:3].T+M[:3,3]);tot+=w
                V=V*(1-tot[:,None])+acc
        # tips keep their own mark so a glove can leave them bare
        tip=np.zeros(len(V))
        for i,k in enumerate(g):
            if any(k.startswith(f) for f in('index','middle','ring','pinky')) and ('_02_' in k or '_03_' in k or '_04_' in k) or k.startswith('thumb') and ('_03_' in k or '_04_' in k):tip+=W[:,i]
        w=np.zeros((len(V),len(KEEP)))
        for i,k in enumerate(g):
            t=k[-2:]
            if k in ID:w[:,ID[k]]+=W[:,i]
            elif k.startswith('ball'):w[:,ID['ball'+t]]+=W[:,i]
            elif t in('_l','_r'):w[:,ID['hand'+t]]+=W[:,i]
            else:w[:,ID['Head']]+=W[:,i]
        lost=w.sum(1)<.01;w[lost,ID['Head']]=1
        m['V']=V;m['W']=w/w.sum(1,keepdims=True);m['tip']=tip
        me=bpy.data.meshes.new('n');me.from_pydata(V.tolist(),[],m['F'].tolist());me.update();N=np.empty(len(V)*3);me.vertices.foreach_get('normal',N);m['N']=N.reshape(-1,3)
    # how far along a limb, 0 at its joint and 1 at the next
    def along(s,V,a,b):
        d=s.J[b]-s.J[a];return ((V-s.J[a])@d)/(d@d)
    def weight(s,*k):return s.skin['W'][:,[ID[x] for x in k]].sum(1)
    def folds(s,V,amp,seed=0,freq=1.):
        """Creases that run round limbs and gather at elbow, knee, waist and ankle."""
        J=s.J;W=s.skin['W'];out=np.zeros(len(V))
        axes=[]
        for t in 'lr':axes+=[('upperarm_'+t,'lowerarm_'+t,.95),('lowerarm_'+t,'hand_'+t,.1),('thigh_'+t,'calf_'+t,1.),('calf_'+t,'foot_'+t,.05)]
        axes+=[('pelvis','spine_02',.55),('spine_02','neck_01',0.)]
        own=dict(pelvis=('pelvis','spine_01'),spine_02=('spine_02','spine_03','neck_01'))
        for a,b,at in axes:
            w=W[:,[ID[x] for x in own.get(a,(a,))]].sum(1);ix=np.nonzero(w>.02)[0]
            if not len(ix):continue
            d=J[b]-J[a];L=np.linalg.norm(d);d=d/L;P=V[ix]-J[a];t=P@d;perp=P-t[:,None]*d
            near=np.exp(-((t/L-at)/.3)**2)*.95+.35
            for i,tt,pp,nn in zip(ix,t,perp,near):
                q=Vector((pp*5.*freq).tolist())+Vector((d*tt*17.*freq).tolist())+Vector((seed*3.7,a.__hash__()%7,0))
                q2=Vector((pp*11.*freq).tolist())+Vector((d*tt*30.*freq).tolist())+Vector((seed*1.7,5,0))
                r=1-2*abs(noise.noise(q));r2=1-2*abs(noise.noise(q2));out[i]+=w[i]*nn*(r*.75+r2*.3)
        return out*amp
    def cut(s,mask,off,tris,name='cloth',smooth=0,drop=None):
        """Part of the skin pushed outward by off and thinned to tris."""
        m=s.skin;V=m['V']+m['N']*np.asarray(off).reshape(-1,1);F=m['F'];f=F[mask[F].all(1)]
        if drop is not None:f=f[~drop[f].any(1)]
        use=np.unique(f);re=-np.ones(len(V),int);re[use]=np.arange(len(use));V=V[use];W=m['W'][use];f=re[f]
        return s.thin(V,f,W,tris,smooth)
    def thin(s,V,F,W,tris,smooth=0):
        me=bpy.data.meshes.new('t');me.from_pydata(V.tolist(),[],F.tolist());o=bpy.data.objects.new('t',me);bpy.context.scene.collection.objects.link(o)
        used=[i for i in range(len(KEEP)) if W[:,i].max()>.01]
        for i in used:
            g=o.vertex_groups.new(name=KEEP[i])
            for v in np.nonzero(W[:,i]>.004)[0]:g.add([int(v)],float(W[v,i]),'REPLACE')
        if smooth:
            q=o.modifiers.new('s','SMOOTH');q.iterations=smooth;q.factor=.6
        if len(F)>tris:
            q=o.modifiers.new('d','DECIMATE');q.ratio=tris/len(F)
        dg=bpy.context.evaluated_depsgraph_get();e=o.evaluated_get(dg);r=bpy.data.meshes.new_from_object(e,preserve_all_data_layers=True,depsgraph=dg)
        bm=bmesh.new();bm.from_mesh(r);bmesh.ops.triangulate(bm,faces=bm.faces);bm.to_mesh(r);bm.free()
        n=len(r.vertices);v=np.empty(n*3);r.vertices.foreach_get('co',v);f=np.empty(len(r.polygons)*3,int);r.polygons.foreach_get('vertices',f);w=np.zeros((n,len(KEEP)))
        for x in r.vertices:
            for g in x.groups:w[x.index,used[g.group]]=g.weight
        w/=np.maximum(w.sum(1,keepdims=True),1e-9);bpy.data.objects.remove(o)
        return dict(V=v.reshape(-1,3),F=f.reshape(-1,3),W=w)
    def add(s,p,color,rough=.85,vary=.07,layer=0):
        """color: hex, or a function of face centres and normals giving rgb rows."""
        # (slot, shade or function): the game puts the colour in, 1 is the plain colour
        p['S']=0
        if isinstance(color,tuple):
            p['S'],k=color;color=(lambda m,n,k=k:np.full((len(m),3),float(k))) if not callable(k) else (lambda m,n,k=k:np.repeat(np.asarray(k(m,n),float).reshape(len(m),-1),3 if np.asarray(k(m,n)).reshape(len(m),-1).shape[1]==1 else 1,1))
        V,F=p['V'],p['F'];a,b,c=V[F[:,0]],V[F[:,1]],V[F[:,2]];mid=(a+b+c)/3;n=np.cross(b-a,c-a);n/=np.maximum(np.linalg.norm(n,axis=1,keepdims=True),1e-12)
        C=np.repeat(lin(color)[None],len(F),0) if isinstance(color,str) else color(mid,n)
        # a function may give (colours, slot of each face) instead
        if isinstance(C,tuple):C,p['S']=C
        r=np.random.RandomState(len(s.parts)+7).uniform(1-vary,1+vary,(len(F),1));p.update(C=np.clip(C*r,0,np.where(np.broadcast_to(p['S'],len(F))>0,2.,1.)[:,None]),R=np.full(len(F),rough),mid=mid,n=n,layer=layer);s.parts.append(p);return p
    def surface(s,at,toward,tree=None):
        """First point hit from at along toward, its normal and the weights there."""
        t=tree or s.tree;d=Vector(toward).normalized();hit=t.ray_cast(Vector(at),d)
        if hit[0] is None:hit=t.find_nearest(Vector(at))
        q=s.near.find_nearest(hit[0]);w=s.skin['W'][s.skin['F'][q[2]]].mean(0);return np.array(hit[0]),np.array(hit[1]),w
    def ready(s):
        V=[];F=[];n=0
        for p in s.parts:V+=p['V'].tolist();F+=(p['F']+n).tolist();n+=len(p['V'])
        s.tree=BVHTree.FromPolygons(V,F)
    def solid(s,bm,bone,color,rough=.8,vary=.05,M=None):
        """A finished bmesh, carried stiffly by a bone name or by a row of weights."""
        if M is not None:bm.transform(M)
        bmesh.ops.triangulate(bm,faces=bm.faces);bmesh.ops.recalc_face_normals(bm,faces=bm.faces);bm.verts.index_update()
        V=np.array([v.co[:] for v in bm.verts]);F=np.array([[v.index for v in f.verts] for f in bm.faces]);bm.free();w=np.zeros(len(KEEP))
        if isinstance(bone,str):w[ID[bone]]=1
        else:w=bone
        return s.add(dict(V=V,F=F,W=np.repeat(w[None],len(V),0)),color,rough,vary)
def box(size,bevel=.12,taper=(1,1),bend=0.):
    bm=bmesh.new();bmesh.ops.create_cube(bm,size=1.)
    for v in bm.verts:
        k=v.co.z+.5;v.co.x*=1+(taper[0]-1)*k;v.co.y*=1+(taper[1]-1)*k
        v.co.x*=size[0];v.co.y*=size[1];v.co.z*=size[2]
    if bevel:bmesh.ops.bevel(bm,geom=bm.edges[:],offset=min(size)*bevel,segments=1,affect='EDGES')
    return bm
def tube(pts,r,sides=7,cap=True,flat=1.):
    bm=bmesh.new();rows=[];pts=[Vector(p) for p in pts];rr=r if hasattr(r,'__len__') else [r]*len(pts);up=Vector((0,0,1))
    for i,p in enumerate(pts):
        d=(pts[min(i+1,len(pts)-1)]-pts[max(i-1,0)]).normalized();a=d.cross(up if abs(d.z)<.9 else Vector((0,1,0))).normalized();b=a.cross(d)
        rows.append([bm.verts.new(p+(a*math.cos(k*math.tau/sides)+b*math.sin(k*math.tau/sides)*flat)*rr[i]) for k in range(sides)])
    for u,v in zip(rows,rows[1:]):
        for k in range(sides):bm.faces.new((u[k],u[(k+1)%sides],v[(k+1)%sides],v[k]))
    if cap:
        for q in(rows[0],rows[-1]):bm.faces.new(q)
    return bm
def rings(rows,sides=12,cap=True):
    """rows of (centre, half width x, half depth y)"""
    bm=bmesh.new();q=[]
    for c,a,b in rows:q.append([bm.verts.new(Vector(c)+Vector((a*math.cos(k*math.tau/sides),b*math.sin(k*math.tau/sides),0))) for k in range(sides)])
    for u,v in zip(q,q[1:]):
        for k in range(sides):bm.faces.new((u[k],u[(k+1)%sides],v[(k+1)%sides],v[k]))
    if cap:
        for r in(q[0],q[-1]):bm.faces.new(r)
    return bm
def facing(p,n,up=(0,0,1),out=0.):
    n=Vector(n).normalized();u=Vector(up);x=u.cross(n)
    x=x.normalized() if x.length>1e-4 else Vector((1,0,0));z=n.cross(x);m=Matrix((x,-n,z)).transposed().to_4x4();m.translation=Vector(p)+n*out;return m
def strap(b,pts,wide,color,thick=.009,steps=5,rough=.9,lift=.004,on=None):
    """A band laid over what is worn so far, following it as it bends."""
    P=[Vector(p) for p in pts];path=[]
    for a,c in zip(P,P[1:]):path+=[a.lerp(c,i/steps) for i in range(steps)]
    path.append(P[-1]);rows=[];W=[];tree=b.tree
    if on:
        v=[];f=[];n=0
        for p in b.parts:
            ok=(p["W"][:,[ID[x] for x in on]].sum(1)>.5)[p["F"]].all(1);v+=p["V"].tolist();f+=(p["F"][ok]+n).tolist();n+=len(p["V"])
        tree=BVHTree.FromPolygons(v,f)
    for p in path:
        q=tree.find_nearest(p);n=q[1]
        rows.append((q[0]+n*lift,n))
    bm=bmesh.new();vs=[]
    for i,(p,n) in enumerate(rows):
        d=(rows[min(i+1,len(rows)-1)][0]-rows[max(i-1,0)][0]).normalized();x=d.cross(n).normalized()*wide/2
        vs.append([bm.verts.new(p-x),bm.verts.new(p-x+n*thick),bm.verts.new(p+x+n*thick),bm.verts.new(p+x)])
    for u,v in zip(vs,vs[1:]):
        for k in range(4):bm.faces.new((u[k],u[(k+1)%4],v[(k+1)%4],v[k]))
    for u in(vs[0],vs[-1]):bm.faces.new(u)
    bmesh.ops.triangulate(bm,faces=bm.faces);bmesh.ops.recalc_face_normals(bm,faces=bm.faces);bm.verts.index_update();V=np.array([v.co[:] for v in bm.verts]);F=np.array([[v.index for v in f.verts] for f in bm.faces]);bm.free()
    w=np.array([b.skin['W'][b.skin['F'][b.near.find_nearest(Vector(v))[2]]].mean(0) for v in V]);b.add(dict(V=V,F=F,W=w),color,rough,.05);return rows
def nz(p,f,seed=0):return np.array([noise.noise(Vector((x*f+seed).tolist())) for x in p])
def finish(b,out,scale_ao=1.,dirt=None,report=True):
    """Bakes contact shade and dirt into the colours and writes the file."""
    b.ready();T=b.tree;rs=np.random.RandomState(3);D=rs.normal(size=(26,3));D/=np.linalg.norm(D,axis=1,keepdims=True)
    P=[];N=[];C=[];W=[];U=[]
    for p in b.parts:
        F=p['F'];V=p['V'];n=p['n'];mid=p['mid'];ao=np.empty(len(F))
        for i in range(len(F)):
            o=Vector((mid[i]+n[i]*.004).tolist());h=0.;t=0.
            for d in D:
                k=float(d@n[i])
                if k<.08:continue
                t+=k;q=T.ray_cast(o,Vector(d.tolist()),.34)
                if q[0] is not None:h+=k*(1-q[3]/.34)
            ao[i]=1-h/max(t,1e-6)
        c=p['C']*(1-.62*scale_ao*(1-ao))[:,None]
        # light from above, painted in: feet dark, head and shoulders clear
        c=c*(.80+.2*np.clip(mid[:,2]/1.5,0,1))[:,None]*(1+.07*n[:,2])[:,None]
        if dirt is not None:c=dirt(mid,n,c)
        sl=np.broadcast_to(p.get('S',0),len(F));c=np.where((sl>0)[:,None],c*.5,c);U.append(np.repeat((sl+.5)/8,3))
        P.append(V[F].reshape(-1,3));N.append(np.repeat(n,3,0));C.append(np.repeat(np.concatenate([np.clip(c,0,1),p['R'][:,None]],1),3,0));W.append(p['W'][F].reshape(-1,len(KEEP)))
    P,N,C,W=map(np.concatenate,(P,N,C,W));P=np.stack([P[:,0],P[:,2],-P[:,1]],-1);N=np.stack([N[:,0],N[:,2],-N[:,1]],-1)
    ix=np.argsort(-W,1)[:,:4];w=np.take_along_axis(W,ix,1);w/=w.sum(1,keepdims=True)
    from skeleton import skeleton,write
    u=np.concatenate(U);write(out,P,N,C,ix,w,np.stack([u,u*0],-1) if any(np.any(p.get('S',0)) for p in b.parts) else None)
    if report:print('BODY',os.path.basename(out),len(P)//3,'tris',len(b.parts),'parts')
