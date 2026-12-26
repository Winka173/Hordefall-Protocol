# Cuts one clean, steady, repeating stride out of each motion-capture take.
import sys,numpy as np,json,glob,os
from concurrent.futures import ProcessPoolExecutor
D=os.path.dirname(os.path.abspath(__file__))+"/../dl/style/"
OUT=os.path.dirname(os.path.abspath(__file__))+"/loops/"
def rot(ax,a):
    c,s=np.cos(a),np.sin(a);o=np.zeros_like(a);i=np.ones_like(a)
    m={'X':[[i,o,o],[o,c,-s],[o,s,c]],'Y':[[c,o,s],[o,i,o],[-s,o,c]],'Z':[[c,-s,o],[s,c,o],[o,o,i]]}[ax]
    return np.moveaxis(np.array(m),(0,1),(-2,-1))
def read(p):
    t=open(p).read().split('MOTION');names=[];par=[];off=[];ch=[];st=[];last=None
    for l in t[0].split('\n'):
        w=l.split()
        if not w:continue
        if w[0] in('ROOT','JOINT'):names.append(w[1]);par.append(st[-1] if st else -1);last=len(names)-1;end=False
        elif w[0]=='End':end=True;last=None
        elif w[0]=='{':st.append(last if last is not None else -9)
        elif w[0]=='}':st.pop()
        elif w[0]=='OFFSET' and st[-1]>=0 and len(off)<=st[-1]:off.append([float(x) for x in w[1:]])
        elif w[0]=='CHANNELS':ch.append(w[2:])
    rows=np.array(' '.join(t[1].split('\n')[3:]).split(),dtype=float).reshape(-1,sum(len(c) for c in ch))
    return names,par,np.array(off),ch,rows
def fk(names,par,off,ch,rows):
    F=len(rows);J=len(names);G=np.zeros((F,J,3,3));P=np.zeros((F,J,3));k=0
    for j in range(J):
        m=np.broadcast_to(np.eye(3),(F,3,3));pos=np.zeros((F,3))
        for c in ch[j]:
            v=rows[:,k];k+=1
            if c.endswith('position'):pos[:,'XYZ'.index(c[0])]=v
            else:m=m@rot(c[0],np.radians(v))
        if par[j]<0:G[:,j]=m;P[:,j]=pos
        else:G[:,j]=G[:,par[j]]@m;P[:,j]=P[:,par[j]]+(G[:,par[j]]@off[j])
    return G,P
def q_of(m):
    # batch matrix to quaternion wxyz
    t=np.stack([1+m[...,0,0]+m[...,1,1]+m[...,2,2],1+m[...,0,0]-m[...,1,1]-m[...,2,2],1-m[...,0,0]+m[...,1,1]-m[...,2,2],1-m[...,0,0]-m[...,1,1]+m[...,2,2]],-1)
    i=np.argmax(t,-1);s=np.sqrt(np.maximum(np.take_along_axis(t,i[...,None],-1)[...,0],1e-12))*2
    a=m[...,2,1]-m[...,1,2];b=m[...,0,2]-m[...,2,0];c=m[...,1,0]-m[...,0,1];d=m[...,1,0]+m[...,0,1];e=m[...,0,2]+m[...,2,0];f=m[...,2,1]+m[...,1,2]
    Q=np.stack([np.stack([s/4,a/s,b/s,c/s],-1),np.stack([a/s,s/4,d/s,e/s],-1),np.stack([b/s,d/s,s/4,f/s],-1),np.stack([c/s,e/s,f/s,s/4],-1)],-2)
    return np.take_along_axis(Q,i[...,None,None],-2)[...,0,:]
def m_of(q):
    q=q/np.linalg.norm(q,axis=-1,keepdims=True);w,x,y,z=np.moveaxis(q,-1,0)
    return np.moveaxis(np.array([[1-2*(y*y+z*z),2*(x*y-w*z),2*(x*z+w*y)],[2*(x*y+w*z),1-2*(x*x+z*z),2*(y*z-w*x)],[2*(x*z-w*y),2*(y*z+w*x),1-2*(x*x+y*y)]]),(0,1),(-2,-1))
CUT={}
for l in open(D+'Frame_Cuts.csv').read().split('\n')[1:]:
    w=l.strip().split(',')
    if len(w)>14:
        for i,t in enumerate(['BR','BW','FR','FW','ID','SR','SW']):
            try:CUT[w[0]+'_'+t]=(int(w[1+2*i]),int(w[2+2*i]))
            except ValueError:pass
def work(key):
    name,kind=key.split('_')
    names,par,off,ch,rows=read(D+key+'.bvh')
    a,b=CUT.get(key,(300,len(rows)-300));rows=rows[a:b][::2]  # 30 a second
    G,P=fk(names,par,off,ch,rows);F=len(P);I=names.index
    # heading: across the hips and shoulders, smoothed
    ac=(P[:,I('LeftHip')]-P[:,I('RightHip')])+(P[:,I('LeftShoulder')]-P[:,I('RightShoulder')])
    yaw=np.unwrap(np.arctan2(-ac[:,2],ac[:,0]))
    k=np.hanning(31);k/=k.sum();sm=lambda v:np.convolve(np.pad(v,15,'edge'),k,'valid')
    yaw=sm(yaw)
    R=rot('Y',-yaw)
    loc=np.einsum('fab,fjb->fja',R,P-P[:,:1]*np.array([1,0,1]))
    v=np.stack([np.gradient(sm(P[:,0,i]))*30 for i in(0,2)],-1);v3=np.stack([v[:,0],0*v[:,0],v[:,1]],-1)
    lv=np.einsum('fab,fb->fa',R,v3) # x to the left of the body, z ahead
    feat=np.concatenate([loc[:,1:].reshape(F,-1),np.gradient(loc[:,1:],axis=0).reshape(F,-1)*5],1)
    res=[]
    ways={'F':[('f',(0,1))],'B':[('b',(0,-1))],'S':[('l',(1,0)),('r',(-1,0))],'I':[('i',None)]}[kind[0]]
    for tag,d in ways:
        best=None;lo,hi=(60,150) if d is None else ((14,30) if kind[1]=='R' else (22,75))
        sp=np.hypot(lv[:,0],lv[:,2])
        med=None if d is None else np.percentile((lv[:,0]*d[0]+lv[:,2]*d[1]),70)
        for s in range(5,F-hi-5,2):
            if d is not None:
                w=slice(s,s+lo);al=(lv[w,0]*d[0]+lv[w,2]*d[1])
                if al.min()<med*.7 or al.mean()<.8*sp[w].mean():continue
            T=np.arange(lo,hi);e=np.sqrt(((feat[s+T]-feat[s])**2).mean(1))
            turn=np.abs(yaw[s+T]-yaw[s])
            c=e*(1+turn*7)+(0 if d is None else 0)
            if d is None:c=c-.004*T
            i=int(np.argmin(c))
            if best is None or c[i]<best[0]:best=(float(c[i]),s,int(T[i]),float(e[i]),float(turn[i]))
        if best is None:res.append((key+'_'+tag,'none'));continue
        _,s,T,e,turn=best
        fr=np.arange(s,s+T+1);u=(fr-s)/T
        # straighten the path, take the travel out, spread the seam over the loop
        y=yaw[s]+(yaw[s+T]-yaw[s])*u
        H=rot('Y',-y);gg=np.einsum('fab,fjbc->fjac',H,G[fr])
        pos=P[fr,0].copy();steps=np.einsum('fab,fb->fa',H,np.gradient(P[fr,0],axis=0)*np.array([1,0,1]));
        path=np.cumsum(steps,0)-steps[0];tot=path[-1].copy();path-=u[:,None]*tot;path-=path.mean(0)
        root=np.stack([path[:,0],pos[:,1]-u*(pos[-1,1]-pos[0,1]),path[:,2]],-1)
        root[:,[0,2]]-=u[:,None]*(root[-1]-root[0])[[0,2]]
        # local rotations, seam closed joint by joint
        L=gg.copy()
        for j in range(len(names)):
            if par[j]>=0:L[:,j]=np.swapaxes(gg[:,par[j]],-1,-2)@gg[:,j]
        q=q_of(L)
        for f in range(1,len(q)):q[f]*=np.where((q[f]*q[f-1]).sum(-1,keepdims=True)<0,-1,1)
        end=q[0]*np.where((q[0]*q[-1]).sum(-1,keepdims=True)<0,-1,1)
        q=q+u[:,None,None]*(end-q[-1])[None]
        L=m_of(q)
        for j in range(len(names)):gg[:,j]=L[:,j] if par[j]<0 else gg[:,par[j]]@L[:,j]
        leg=43.74+43.21
        speed=float(np.hypot(tot[0],tot[2])/T*30/100)
        np.savez(OUT+key+'_'+tag+'.npz',G=gg,root=root/leg,names=names,speed=speed*100/leg,T=T)
        res.append((key+'_'+tag,dict(err=round(e,2),turn=round(float(np.degrees(turn))),sec=round(T/30,2),speed=round(speed,2),start=s)))
    return res
if __name__=='__main__':
    os.makedirs(OUT,exist_ok=True)
    keys=sorted(os.path.basename(p)[:-4] for p in glob.glob(D+'*_*.bvh'))
    with ProcessPoolExecutor(4) as ex:
        for r in ex.map(work,keys):
            for k,v in r:print(k,v)
