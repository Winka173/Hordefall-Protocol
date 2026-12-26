# Walks and runs of real animals, fitted to the legs of each beast.
#   uv run --no-project --with numpy python tools/bodies/strides.py game/bodies/strides.gd
# Needs the owner's RigLibrary (RIG_LIBRARY, default E:/RigLibrary). Writes one row
# per frame: turns about the x axis in the world, chest height and hip height.
import sys,os,glob,numpy as np
from skeleton import Rig
from beast import Beast,rx,HOCK
A=os.environ.get('RIG_LIBRARY','E:/RigLibrary')+'/01-Meshy/Animals/';N=16
J=lambda r,G,P,n:P[:,r.name[n]]
ang=lambda d:np.arctan2(-d[...,2],-d[...,1])      # 0 hangs straight down, plus swings back
pitch=lambda d:np.arctan2(-d[...,1],d[...,2])     # 0 looks ahead, plus looks down
def read(num):
    p=glob.glob(A+'*/'+num+'-*.glb')[0];r=Rig(p);G,P=r.clip(r.j['animations'][0]['name']);P=P.copy();P[:,:,0]*=1
    g0,p0=r.rest();out={};F=len(P)-1
    seg=lambda a,b,Q=P:Q[:,r.name[b]]-Q[:,r.name[a]]
    for s,i in(('R',0),('L',1)):
        for key,a,b in(('up','clavicle.'+s,'frontLwr.'+s),('low','frontLwr.'+s,'frontHorselink.'+s),('thigh',f'rearLeg.{s}_01','rearLwr.'+s),('calf','rearLwr.'+s,'rearHorselink.'+s),('foot','rearHorselink.'+s,'rearFoot.'+s)):out[key+str(i)]=np.unwrap(ang(seg(a,b)))
        out[f'paw{i}']=pitch(seg('frontHorselink.'+s,'frontToe.'+s))-pitch(seg('frontHorselink.'+s,'frontToe.'+s,p0))[0]
        out[f'toe{i}']=pitch(seg('rearFoot.'+s,'rearToe.'+s))-pitch(seg('rearFoot.'+s,'rearToe.'+s,p0))[0]
    tilt=lambda n:np.unwrap(np.arctan2((G[:,r.name[n]]@g0[0,r.name[n]].T)[:,2,1],(G[:,r.name[n]]@g0[0,r.name[n]].T)[:,2,2]))
    out['chest']=tilt('chest');out['rump']=tilt('hips');out['head']=tilt('head');t=ang(seg('tail1','tail3'));out['tail']=t-t.mean()
    foot={k:np.minimum(P[:,r.name[a+s]][:,1],P[:,r.name[b+s]][:,1]) for s in 'RL' for k,a,b in(('f'+s,'frontHorselink.','frontToe.'),('h'+s,'rearFoot.','rearToe.'))};floor=min(v.min() for v in foot.values())
    out['airf']=np.minimum(foot['fR'],foot['fL'])-floor;out['airh']=np.minimum(foot['hR'],foot['hL'])-floor
    # ground covered in one loop: how fast a foot that bears weight slides back
    v=[]
    for k,a in(('fR','frontToe.R'),('fL','frontToe.L'),('hR','rearToe.R'),('hL','rearToe.L')):
        z=P[:,r.name[a],2];d=-np.diff(z);low=(foot[k][1:]+foot[k][:-1])/2-floor<.06
        if (d[low]>0).any():v.append(np.percentile(d[low][d[low]>0],70))
    way=float(np.median(v))*F
    u=np.linspace(0,F,N,endpoint=False);return {k:np.interp(u,np.arange(F+1),v) for k,v in out.items()},F/30,way
KEYS=['pitch','flex','chest_y','hip_y','head','tail']+[k+str(i) for i in(0,1) for k in('up','low','paw','thigh','calf','foot','toe')]
def fit(b,clip,jump=1.):
    c,sec,way=read(clip);o={k:v.copy() for k,v in c.items()}
    ends={}
    for i in(0,1):
        reach=lambda a,l:np.stack([-np.sin(a)*l,-np.cos(a)*l],-1)
        f=reach(o[f'up{i}'],b.fore)+reach(o[f'low{i}'],b.fore*1.0);h=reach(o[f'thigh{i}'],b.hind)+reach(o[f'calf{i}'],b.meta)+reach(o[f'foot{i}'],b.meta*1.0)
        ends[f'f{i}']=f;ends[f'h{i}']=h
    kf,kh=2*b.fore/.285,(b.hind+2*b.meta)/.38;front=o['airf']*kf*jump-np.minimum(ends['f0'][:,1],ends['f1'][:,1]);hip=o['airh']*kh*jump-np.minimum(ends['h0'][:,1],ends['h1'][:,1])
    sm=lambda v:(np.roll(v,1)+2*v+np.roll(v,-1))/4
    front,hip=sm(front),sm(hip)
    sh=b.at['up0']-b.T;hp=b.at['thigh0'];dz=b.at['up0'][2]-hp[2];rest=np.arctan2(-(b.at['up0'][1]-hp[1]),dz)
    p=np.arctan2(-(front-hip),dz)-rest;o['pitch']=p;g=(o['up0']+o['up1']-o['thigh0']-o['thigh1'])/2;o['flex']=.17*(g-g.mean())
    o['hip_y']=hip-hp[1];o['chest_y']=front-b.at['up0'][1];o['head']=(c['head']-c['head'].mean())*.8;o['tail']=c['tail']*.8
    return np.stack([o[k] for k in KEYS],-1),way*(kf+kh)/2,sec
if __name__=='__main__':
    import beast
    # frames only: stop each body before its skin is made
    got={};beast.Beast.build=lambda s,*a,**k:got.__setitem__(s.name,s)
    USE=dict(dog=('1107','1106'),hound=('1264','1257'),mastiff=('1259','1257'),tusker=('1063','1062'),bear=('1259','1189'),stag=('1094','1093'))
    txt='extends RefCounted\n# Made by tools/bodies/strides.py. Of each beast a walk and a run: metres covered by\n# one loop, then 16 frames. Turns about x in the world, heights over the rest pose.\nconst KEYS=%d\nstatic var ROW={\n'%len(KEYS)
    for n,(w,r) in USE.items():
        getattr(beast,n)();b=got[{'dog':'beast8','hound':'beast90','mastiff':'beast91','tusker':'beast93','bear':'beast94','stag':'beast98'}[n]];rows=[]
        for c in(w,r):
            T,way,sec=fit(b,c,.45 if c=='1093' else 1.);rows.append('[%.3f,PackedFloat32Array([%s])]'%(way,','.join('%.3f'%x for x in T.ravel())));print(n,c,'way',round(way,2),'sec',round(sec,2),'speed',round(way/sec,2),'pitch',T[:,0].min().round(2),T[:,0].max().round(2),'hip',T[:,3].min().round(2),T[:,3].max().round(2),'chest',T[:,2].min().round(2),T[:,2].max().round(2),'flex',np.abs(T[:,1]).max().round(2))
        bind=[b.fore,b.hind,b.meta];txt+='\t"%s":[%s,\n\t\t%s],\n'%(b.name,rows[0],rows[1])
    open(sys.argv[1],'w',newline='\n').write(txt+'}\n')
