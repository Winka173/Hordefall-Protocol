# Bodies of the living: one for each class, and two plain ones for townspeople.
#   blender -b -t 4 -P people.py -- j0 j1 ...      (no names: all of them)
# Build and dress follow game/physique.gd and the rows of game/attire.gd. The
# colours are slots, the game fills them in: 1 cloth, 2 trousers, 3 leather,
# 4 accent, 5 skin. Packs, hats, coat tails and shoulder pieces stay in
# attire.gd and heads.gd and hang on the same bones.
import sys,os;sys.path.insert(0,os.path.dirname(os.path.abspath(__file__)))
from kit import *
CL,PA,GE,AC,SK=1,2,3,4,5
HIGH=1.52
DK="2d2c2a"
# trunk: height above the hips to width and depth. arms right, left. legs hip, knee.
def spec(top,arm,leg,boot='combat',trunk=((0,1,1),(.55,1,1)),arms=(1,1),legs=(1,1),head=1.,female=False,skin=True,seed=1):
    return dict(top=top,arm=arm,leg=leg,boot=boot,trunk=trunk,arms=arms,legs=legs,head=head,female=female,skin=skin,seed=seed)
KIND=dict(
 j0=spec('tactical','rolled','cargo',trunk=((0,1.08,1.03),(.3,1.06,1.04),(.55,1.18,1.08)),arms=(1.2,1.2),legs=(1.1,1.08)),
 j1=spec('apron','hydraulic','cargo','heavy',trunk=((0,1.16,1.1),(.25,1.18,1.14),(.55,1.14,1.06)),arms=(1.14,1.),legs=(1.16,1.14),seed=2),
 j2=spec('hoodie','long','tight',trunk=((0,.86,.89),(.55,.84,.88)),arms=(.82,.82),legs=(.84,.86),seed=3),
 j3=spec('coat','long','cargo','tall',trunk=((0,1.08,1.04),(.55,1.18,1.08)),arms=(1.1,1.1),seed=4),
 j4=spec('plate','plate','plate','heavy',trunk=((0,1.34,1.26),(.3,1.34,1.3),(.55,1.36,1.27)),arms=(1.42,1.42),legs=(1.38,1.32),head=.9,skin=False,seed=5),
 j5=spec('bare','mutant','torn','claw',trunk=((0,.94,.97),(.25,.96,1.03),(.55,1.2,1.18)),arms=(1.95,.96),legs=(1.04,.92),skin=False,seed=6),
 j6=spec('jacket','long','cargo',trunk=((0,.86,.89),(.55,.84,.89)),arms=(.80,.80),legs=(.82,.82),head=.96,seed=7),
 j7=spec('quilt','quilt','quilt','heavy',trunk=((-.05,1.5,1.5),(.1,1.66,1.78),(.28,1.62,1.82),(.55,1.1,1.2)),arms=(1.2,1.2),legs=(1.38,1.2),seed=8),
 j8=spec('jacket','band','cargo',trunk=((0,.9,.95),(.55,.92,.99)),arms=(.88,.88),legs=(.9,.88),seed=9),
 j9=spec('bare','wrap','torn','fur',trunk=((0,1.,1.01),(.25,1.04,1.04),(.55,1.32,1.2)),arms=(1.5,1.5),legs=(1.14,1.06),seed=10),
 j10=spec('robe','robe','tight','wrap',trunk=((0,.86,.87),(.55,.82,.85)),arms=(.84,.84),legs=(.8,.8),skin=False,seed=11),
 j11=spec('hazmat','puffy','wader','heavy',trunk=((-.05,1.2,1.2),(.1,1.32,1.46),(.25,1.28,1.46),(.55,.96,1.)),arms=(.98,.98),legs=(1.1,1.04),skin=False,seed=12),
 j12=spec('suit','tight','tight','wrap',trunk=((0,.80,.83),(.55,.82,.85)),arms=(.76,.76),legs=(.8,.78),head=.96,seed=13),
 j13=spec('jacket','cable','cargo',trunk=((0,.96,.99),(.55,1.04,1.04)),arms=(1.04,1.04),legs=(.96,.96),seed=14),
 j14=spec('patched','wrap','patched',trunk=((0,1.04,1.03),(.3,1.02,1.05),(.55,.96,1.)),arms=(.98,.98),legs=(1.04,1.04),head=1.08,seed=15),
 j15=spec('coat','long','tight','western',trunk=((0,.86,.88),(.55,.9,.91)),arms=(.88,.88),legs=(.84,.84),head=.98,seed=16),
 m1=spec('shirt','rolled','jeans',seed=17),
 f1=spec('hoodie','long','jeans','sneaker',female=True,trunk=((0,.94,.95),(.55,.9,.93)),arms=(.86,.86),legs=(.9,.9),seed=18))

def ring(rows,y):
    y=np.asarray(y,float);k=[r[0] for r in rows];return np.interp(y,k,[r[1] for r in rows]),np.interp(y,k,[r[2] for r in rows])

def make(name):
    K=KIND[name];sd=K['seed'];top,arms,legs,boot=K['top'],K['arm'],K['leg'],K['boot'];fem=K['female'];bw=(1.06 if fem else .9);bd=(1.04 if fem else .95);am=(1.12 if fem else .86)
    slim=dict(clavicle=(.93 if not fem else 1.)*min(1.12,float(ring(K['trunk'],.55)[0])),Head=1.1*K['head'],hand=1.14 if not fem else 1.22)
    for b_,y in(('pelvis',0.),('spine_01',.12),('spine_02',.27),('spine_03',.5)):
        w,d=ring(K['trunk'],y);slim[b_]=(bw*float(w),bd*float(d),1)
    for i,t in enumerate('rl'):
        slim['upperarm_'+t]=am*K['arms'][i];slim['lowerarm_'+t]=(am+.09)*K['arms'][i]**.8
        if arms=='mutant' and t=='r':slim['lowerarm_r']=1.8;slim['hand_r']=1.95
        slim['thigh_'+t]=(.94 if not fem else 1.)*K['legs'][0];slim['calf_'+t]=.98*K['legs'][1]
    # shape() looks a side up only when the plain name is there too
    b=Body(slim=slim,curl=(58,64),female=fem,seed=sd);V=b.skin['V'];J=b.J;W=b.weight
    arm=W('upperarm_l','lowerarm_l','upperarm_r','lowerarm_r','clavicle_l','clavicle_r');leg=W('thigh_l','thigh_r','calf_l','calf_r');torso=W('spine_01','spine_02','spine_03','pelvis');head=W('Head','neck_01')
    lim=lambda a,c:np.maximum(np.where(W(a+'_l',c+'_l')>.5,b.along(V,a+'_l',c+'_l'),-1),np.where(W(a+'_r',c+'_r')>.5,b.along(V,a+'_r',c+'_r'),-1))
    fore=lim('lowerarm','hand');up=lim('upperarm','lowerarm');low=lim('calf','foot');thigh=lim('thigh','calf');handy=W('hand_l','hand_r')>.5;foot=W('foot_l','foot_r','ball_l','ball_r')
    left=(W('upperarm_l','lowerarm_l','hand_l')>.5);gone=left if arms=='hydraulic' else np.zeros(len(V),bool)
    bare_arm=arms in('bare','wrap','mutant');rolled=arms in('rolled','hydraulic');naked=top=='bare'
    neck=J['neck_01'][2];print('neck',round(float(neck),3),'arm',J['upperarm_l'].round(3),'eye')
    at=lambda q:[(x,y,z+(neck-HIGH)*max(0.,(z-1.)/.55)) for x,y,z in q]   # heights were drawn for the man
    # ---- skin
    def skin(m,n):
        c=1+.10*nz(m,9,sd);lowf=(m[:,2]<J['Head'][2]+.055)&(m[:,1]<-.04)&(m[:,2]>neck);c[lowf]*=.80;v=nz(m,17,sd+3);return np.where(v>.42,c*.86,c)
    def face(m,n):
        c=skin(m,n)
        for x in(-ex,ex):
            d=np.sqrt(((m[:,0]-x)/.030)**2+((m[:,2]-ez)/.018)**2);f=(m[:,1]<ey+.05)&(m[:,2]>neck);c[f]*=1-.45*np.clip(1.4-d[f],0,1)
        mo=(m[:,1]<ey+.05)&(abs(m[:,0])<.028)&(abs(m[:,2]-(ez-.080))<.008);c[mo]*=.55;return c
    eye=np.concatenate([e['V'] for e in b.eyes]);ez=eye[:,2].mean();ey=eye[:,1].min();ex=np.abs(eye[:,0]).mean()
    chest=(head>.5)|((V[:,2]>neck-.06)&(torso+W('clavicle_l','clavicle_r')>.5)&(abs(V[:,0])<.13))
    if K['skin']:
        b.add(b.cut(chest,0*V[:,0],900),(SK,face),.6,.04)
        for e in b.eyes:b.add(b.thin(e['V'],e['F'],e['W'],160),lambda m,n:np.repeat(lin("241a17")[None],len(m),0),.4)
    else:b.add(b.cut(chest&(V[:,2]<J['Head'][2]+.10),0*V[:,0],260),(SK,skin),.6,.05)
    if rolled or bare_arm:
        lo_=-9 if bare_arm else .02;b.add(b.cut(((fore>lo_)&(fore<1.12)&(W('lowerarm_l','lowerarm_r')>.25)|bare_arm&(arm>.4))&~gone,0*V[:,0]+.002,900 if bare_arm else 420),(SK,skin),.6,.05)
    mitt=arms in('puffy','quilt','plate','tight','robe','cable')
    if mitt:b.add(b.cut((handy|(fore>.80))&~gone,0*V[:,0]+.007,760),(GE,lambda m,n:.82+.12*(nz(m,30)>.1)),.8)
    elif arms=='mutant':b.add(b.cut(handy,0*V[:,0],800),(SK,skin),.6,.05)
    else:
        b.add(b.cut(handy&(b.skin['tip']>.1)&~gone,0*V[:,0],640),(SK,skin),.6,.05)
        b.add(b.cut((fore>.80)&~(b.skin['tip']>.45)&~gone,0*V[:,0]+.008,800),(GE,lambda m,n:.86+.16*(nz(m,40)>.1)),.85)
    if naked:
        def flesh(m,n):
            c=skin(m,n);f=m[:,1]<0;c[f&(np.abs(m[:,0])<.012)&(m[:,2]<1.42)]*=.80
            for z in(1.09,1.16,1.23):c[f&(np.abs(m[:,2]-z)<.008)&(np.abs(m[:,0])<.10)]*=.82
            c[f&(np.abs(m[:,2]-1.325-.12*np.abs(m[:,0]))<.010)&(np.abs(m[:,0])<.17)]*=.76;return c
        b.add(b.cut(((torso>.4)|(W('clavicle_l','clavicle_r')>.4))&(V[:,2]>.94)&(V[:,2]<neck+.03),0*V[:,0],1300),(SK,flesh),.6,.05)
    # ---- the upper garment
    fold,ease,fw=dict(tactical=(.017,.021,1140),apron=(.016,.020,1140),hoodie=(.020,.034,1140),coat=(.014,.027,1140),plate=(.010,.018,912),jacket=(.017,.023,1140),quilt=(.010,.040,1292),robe=(.022,.030,1140),hazmat=(.022,.040,1140),suit=(.006,.008,988),patched=(.020,.024,1140),shirt=(.016,.018,1064),bare=(0,0,0))[top]
    hem=dict(hoodie=.94,suit=.965,plate=.96,robe=.86,coat=.93).get(top,.955)
    if arms in('rolled','hydraulic'):end=.42
    elif arms=='band':end=.86
    else:end=.86
    ragged=.05*nz(V,16,sd) if top in('patched','robe') else 0*V[:,0]
    sleeve=(fore<end+ragged) if not bare_arm else (up<(.30 if not naked else -.9)+ragged)&(fore<-.5)
    def cloth(m,n):
        c=1+.0*m[:,0];q=nz(m,7,sd)
        if top in('tactical','jacket') and arms!='band':c=np.where(nz(m,8.5,sd)>.14,.74,1.)*np.where(nz(m,7,sd+9)>.26,1.16,1.)
        elif top=='patched':c=np.where(q>.25,.70,np.where(q<-.28,1.22,1.))
        elif top=='shirt':c=np.where(((np.where(np.abs(m[:,0])>.24,m[:,0],m[:,2])*12)%1<.28)|((np.where(np.abs(m[:,0])>.24,m[:,1],m[:,0])*12)%1<.24),.66,1.)
        elif top=='plate':c=c*.52
        else:c=np.where(q>.22,.87,1.)
        c=c*(1-.12*(nz(m,15,sd+4)>.36))
        if top not in('plate','suit','robe','hazmat'):
            c[(m[:,1]<0)&(np.abs(m[:,0])<.012)&(m[:,2]<neck)]*=.62   # placket
        if top=='suit':c=np.where((np.abs(np.abs(m[:,0])-.115-.03*np.sin(m[:,2]*9))<.011)&(np.abs(m[:,0])<.2),.45,c)
        return c
    thin=min(1.,min(K['arms']))**1.5
    wide=ease*(1-(1-.62*thin)*np.clip(arm,0,1))+.010*np.clip((1.25-V[:,2])/.3,0,1)*(torso>.5)+(.008*thin+.006*fem if arms not in('tight','plate') else .002)*np.clip(arm,0,1)
    if arms=='robe':wide=wide+.075*np.clip((fore-.15)/.7,0,1)
    if arms=='puffy':wide=wide+.022*np.clip(arm,0,1)
    if arms=='quilt':wide=wide+.016*np.abs(np.sin(np.where(fore>0,fore,up)*math.pi*3))*(arm>.5)
    if top=='quilt':wide=wide+.014*np.abs(np.sin((V[:,2]-.9)*math.pi/.105))*(torso>.5)
    if not naked:
        jm=((torso>.5)|(arm>.5))&(V[:,2]>hem+ragged)&(sleeve|(arm<.5))&~((V[:,2]>neck-.01)&(abs(V[:,0])<.10))&(head<.55)&~gone
        b.add(b.cut(jm,wide+(b.folds(V,fold,sd)*(1-(1-(.8 if not fem else .35)*thin)*np.clip(arm,0,1)) if fold else 0),fw),(CL,cloth),.92,.07)
    # turned-up cuffs, or the end of a sleeve
    for t,x in(('l',1),('r',-1)):
        if gone.any() and t=='l' or naked:continue
        a=J['lowerarm_'+t];c=J['hand_'+t]-a;s_=slim['lowerarm_'+t]/.95
        for k,r in(((.34,.066),(.41,.062)) if rolled else ((.84,.050),) if arms in('long','band','cable','puffy') else ()):
            p=Vector((a+c*k).tolist());e=Vector(c.tolist()).normalized()*.022;r=r*s_+(.012 if arms=='puffy' else 0);b.solid(tube([p-e,p,p+e],[r*.97,r*1.08,r*.98],10),'lowerarm_'+t,(CL,1.12 if k<.4 else .8),.9)
        if arms=='wrap' and not naked:pass
    if arms=='wrap':
        for t in 'lr':
            a=J['lowerarm_'+t];c=J['hand_'+t]-a;s_=slim['lowerarm_'+t]/.95
            for i in range(6):
                k=.22+.11*i;p=Vector((a+c*k).tolist());e=Vector(c.tolist()).normalized()*.014;r=(.060-.016*k)*s_+.004;b.solid(tube([p-e,p+e],[r,r*.98],10),'lowerarm_'+t,"c9b78f" if i%2 else "a8946b",.95)
    if arms=='band':
        for t in 'lr':
            a=J['upperarm_'+t];c=J['lowerarm_'+t]-a;p=Vector((a+c*.55).tolist());e=Vector(c.tolist()).normalized()*.045;r=.078*(slim['upperarm_'+t]/.95);b.solid(tube([p-e,p+e],[r,r],12),'upperarm_'+t,"efeadb",.9);b.solid(tube([p-e*.25,p+e*.25],[r+.004,r+.004],12),'upperarm_'+t,"c23327",.9)
    if arms=='plate':
        for t in 'lr':
            for q,r_,l_,n_ in(('upperarm','lowerarm',(.12,.78),.088),('lowerarm','hand',(.12,.80),.076)):
                a=J[q+'_'+t];c=J[r_+'_'+t]-a;r=n_*slim[q+'_'+t]/.95;b.solid(tube([tuple(a+c*k) for k in np.linspace(*l_,4)],[r*.92,r*1.08,r*1.04,r*.86],9),q+'_'+t,(CL,1. if q=='upperarm' else .86),.5)
            a=J['lowerarm_'+t];bm=bmesh.new();bmesh.ops.create_icosphere(bm,subdivisions=1,radius=.074*slim['lowerarm_'+t]);b.solid(bm,'lowerarm_'+t,"5d6265",.5,M=Matrix.Translation(a.tolist()))
    # ---- trousers
    pl,pf,pn=dict(cargo=(.018,.021,1140),tight=(.007,.007,912),jeans=(.012,.014,988),quilt=(.026,.012,1140),plate=(.012,.012,912),torn=(.015,.022,988),wader=(.026,.022,1064),patched=(.018,.021,1140))[legs]
    ends=dict(tight=.80,torn=-.04,jeans=.86).get(legs,.74);rag=(.16*nz(V,14,sd+2)) if legs=='torn' else 0*V[:,0]
    puff=pl+.014*np.clip(leg,0,1)*(legs not in('tight','plate'))+(.018*np.exp(-((low-.58)/.13)**2) if legs in('cargo','patched','wader') else 0)
    if legs=='quilt':puff=puff+.016*np.abs(np.sin(np.where(low>0,low,thigh)*math.pi*3))*(leg>.4)
    def trous(m,n):
        q=nz(m,7,sd+20);c=np.where(q>.20,.84,1.)*(1-.14*(nz(m,14,sd+5)>.34))
        if legs=='patched':c=np.where(q<-.24,1.3,c)
        if legs=='jeans':c=c*np.where((n[:,1]<-.5)&(np.abs(m[:,2]-.72)<.16),1.16,1.)
        return c
    b.add(b.cut(((leg>.3)|(W('pelvis','spine_01')>.4))&(V[:,2]<1.08)&(low+rag<ends),puff+b.folds(V,pf,sd+4),pn),(PA,trous),.93,.07)
    if legs=='torn':b.add(b.cut((low>-.3)&(low<.95)&(leg>.4),0*V[:,0],600),(SK,skin),.65,.05)
    if legs=='plate':
        for t in 'lr':
            for q,r_,l_,n_ in(('thigh','calf',(.20,.80),.122),('calf','foot',(.12,.62),.090)):
                a=J[q+'_'+t];c=J[r_+'_'+t]-a;r=n_*slim[q+'_'+t]/.95;b.solid(tube([tuple(a+c*k) for k in np.linspace(*l_,4)],[r*.95,r*1.06,r*1.0,r*.88],9),q+'_'+t,(CL,.92 if q=='thigh' else .78),.5)
    # ---- boots
    bs=dict(combat=(.60,.017,1.),heavy=(.56,.026,1.),tall=(.10,.020,.0),fur=(.55,.020,1.),wrap=(.42,.012,.9),sneaker=(.80,.013,1.),western=(.42,.018,.0),claw=(9,0,1))[boot]
    if boot=='claw':
        b.add(b.cut((low>.80)|(foot>.5),0*V[:,0]+.004,500),(SK,skin),.65,.05)
        for t in 'lr':
            o=V[W('foot_'+t,'ball_'+t)>.6];lo=o.min(0);cx=(lo[0]+o.max(0)[0])/2
            for i in(-1,0,1):
                bm=bmesh.new();bmesh.ops.create_cone(bm,segments=5,radius1=.016,radius2=.001,depth=.09);b.solid(bm,'ball_'+t,"d9c49a",.6,M=Matrix.Translation((cx+i*.032,lo[1]-.028,.018))@Matrix.Rotation(1.75,4,'X'))
    else:
        off=bs[1]+.012*np.clip((low-bs[0])/.1,0,1)*(low<bs[0]+.2)
        col=(GE,lambda m,n:1.05+.2*(nz(m,22)>.18)) if boot in('combat','heavy','fur','wrap') else (AC,lambda m,n:.8+.2*(nz(m,22)>.18)) if boot=='sneaker' else (lambda m,n:np.where((nz(m,22)>.18)[:,None],lin("3a2c26" if boot=='tall' else "7a4a2b"),lin("2c2320" if boot=='tall' else "6a3f24")))
        b.add(b.cut((low>bs[0])|(foot>.5),off,640,smooth=7),col,.7)
        for t,x in(('l',1),('r',-1)):
            f=J['foot_'+t];q=V[W('foot_'+t,'ball_'+t)>.6];lo,hi=q.min(0),q.max(0);cx=(lo[0]+hi[0])/2;ex_=.010 if boot=='heavy' else 0
            sole=bmesh.new();rg=[];L0,L1=lo[1]-.026-ex_,hi[1]+.016+ex_
            for k in range(16):
                a=k*math.tau/16;yy=(L0+L1)/2-math.cos(a)*(L1-L0)/2;w=(.062 if yy<(L0+L1)/2 else .049)+ex_;rg.append((cx+x*.006*(yy<0)+math.copysign(abs(math.sin(a))**.62,math.sin(a))*w,yy))
            lay=[[sole.verts.new((p[0],p[1],z)) for p in rg] for z in(.0,.034)]
            for k in range(16):sole.faces.new((lay[0][k],lay[0][(k+1)%16],lay[1][(k+1)%16],lay[1][k]))
            for l in lay:sole.faces.new(l)
            w=np.zeros(len(KEEP));w[ID['foot_'+t]]=.65;w[ID['ball_'+t]]=.35;b.solid(sole,w,"e6e0cf" if boot=='sneaker' else "2b231d",.95)
            if boot=='heavy':
                bm=bmesh.new();bmesh.ops.create_uvsphere(bm,u_segments=10,v_segments=6,radius=1);b.solid(bm,'ball_'+t,"5d6265",.45,M=Matrix.Translation((cx,lo[1]+.028,.045))@Matrix.Diagonal((.064,.062,.045,1)))
            if boot=='fur':
                for k in range(11):
                    a=k*math.tau/11;c=J['calf_'+t]*.52+J['foot_'+t]*.48;bm=box((.055,.032,.17),.2,(1.1,1.2));b.solid(bm,'calf_'+t,["6b5138","4d3825","8a6c49"][k%3],.95,M=Matrix.Translation((c[0]+.082*math.cos(a),c[1]+.02+.082*math.sin(a),c[2]))@Matrix.Rotation(a+math.pi/2,4,'Z')@Matrix.Rotation(.14,4,'X'))
    b.ready()
    if boot in('combat','heavy'):
        for t in 'lr':
            f=J['foot_'+t]
            for k in range(6):
                z=.09+k*.036;p,n,w=b.surface((f[0],f[1]-.4,z),(0,1,0));b.solid(box((.05-.002*k,.009,.009),.2),w,"9c8560",.9,M=facing(p,n,out=.001)@Matrix.Rotation(.16*(-1)**k,4,'Y'))
            strap(b,[(J['calf_'+t][0]+.1*math.cos(a),.02+.11*math.sin(a),.20 if boot=='combat' else .23) for a in np.linspace(0,math.tau,9)],.026,(GE,.6),.007,2,on=("calf_"+t,"foot_"+t))
    if boot=='wrap':
        for t in 'lr':
            for k in range(5):strap(b,[(J['calf_'+t][0]+.1*math.cos(a),.02+.11*math.sin(a),.15+.05*k+.012*math.cos(a)) for a in np.linspace(0,math.tau,9)],.034,(GE,.75 if k%2 else 1.1),.006,1,on=("calf_"+t,"foot_"+t))
    if legs in('cargo','patched'):
        for t in 'lr':
            p,n,w=b.surface((J['calf_'+t][0],-.5,.505),(0,1,0));b.solid(box((.135,.05,.15),.28,(.86,.9)),'calf_'+t,(GE,1.1),.75,M=facing(p,n,out=.012));b.solid(box((.09,.03,.085),.3),'calf_'+t,(GE,1.35),.7,M=facing(p,n,out=.036))
            for z in(.455,.55):strap(b,[(J['calf_'+t][0]+.1*math.cos(a),.02+.11*math.sin(a),z) for a in np.linspace(0,math.tau,9)],.024,DK,.007,2,on=("calf_"+t,"thigh_"+t))
        for s_ in(1,-1):
            t='l' if s_>0 else 'r'
            if s_>0 or legs=='patched':p,n,w=b.surface((s_*.7,-.03,.70),(-s_,0,0));b.solid(box((.13,.035,.15),.16),'thigh_'+t,(PA,.82),.92,M=facing(p,n,out=.012));b.solid(box((.138,.042,.05),.18),'thigh_'+t,(PA,.66),.92,M=facing(p,n,out=.014)@Matrix.Translation((0,0,.065)))
    # ---- what each kind of top is known by
    def round_(z,wd,col,th=.012,rough=.9):
        # A band at one height: where rays from outside meet trunk and hips.
        v=[];f=[];n=0
        for p in b.parts:
            ok=(p["W"][:,[ID[x] for x in('spine_01','spine_02','spine_03','pelvis','thigh_l','thigh_r')]].sum(1)>.5)[p["F"]].all(1);v+=p["V"].tolist();f+=(p["F"][ok]+n).tolist();n+=len(p["V"])
        tr=BVHTree.FromPolygons(v,f);pts=[]
        for a in np.linspace(0,math.tau,17):
            d=Vector((math.cos(a),math.sin(a),0));h=tr.ray_cast(Vector((0,.02,z))+d*.8,-d)
            if h[0]:pts.append(tuple(h[0]))
        strap(b,pts,wd,col,th,1,rough,on=('spine_01','spine_02','spine_03','pelvis','thigh_l','thigh_r'))
    front=lambda x,z:b.surface((x,-.7,z),(0,1,0))
    if top=='tactical':
        vm=((torso>.45)|(W('clavicle_l','clavicle_r')>.5)&(np.abs(V[:,0])<.15))&(V[:,2]>1.05)&(V[:,2]<neck-.035)&(np.abs(V[:,0])<.21*slim['spine_03'][0]/.9);b.add(b.cut(vm,wide+.020,620,smooth=3),(GE,lambda m,n:.86+.16*(nz(m,20)>.2)),.8);b.ready()
        p,n,w=front(-.085,1.40);b.solid(box((.09,.012,.045),.1),w,(AC,1.),.6,M=facing(p,n,out=.006))
        for i in(-1,0,1):
            p,n,w=front(i*.098,1.16);b.solid(box((.086,.052,.125),.14,(1.02,1.08)),w,(GE,1.18),.9,M=facing(p,n,out=.022));b.solid(box((.092,.06,.04),.16),w,(GE,.7),.9,M=facing(p,n,out=.024)@Matrix.Translation((0,0,.05)))
        for s_ in(1,-1):strap(b,at([(s_*.11,.24,1.30),(s_*.125,.12,1.56),(s_*.13,-.08,1.56),(s_*.12,-.25,1.38)]),.055,(GE,.72),.013,4)
        round_(1.30,.03,(GE,.6),.010)
    elif top=='jacket':
        for s_ in(1,-1):
            p,n,w=front(s_*.10,1.33);b.solid(box((.10,.022,.095),.16),w,(CL,.82),.9,M=facing(p,n,out=.006));b.solid(box((.106,.030,.034),.18),w,(CL,1.14),.9,M=facing(p,n,out=.008)@Matrix.Translation((0,0,.04)))
            strap(b,[(s_*.08,-.02,neck+.015),(s_*.07,-.12,neck-.02),(s_*.035,-.2,neck-.075)],.045,(CL,.80),.012,3)
            strap(b,at([(s_*.105,.24,1.15),(s_*.125,.16,1.5),(s_*.13,-.02,1.60),(s_*.125,-.25,1.38),(s_*.11,-.25,1.10)]),.036,(GE,1.15),.011,4)
    elif top=='apron':
        am_=(V[:,1]<J['spine_02'][1]-.02)&(np.abs(V[:,0])<.16*slim['spine_02'][0]/.9)&(V[:,2]>.62)&(V[:,2]<1.40)&((torso>.3)|(leg>.4))
        b.add(b.cut(am_,wide*0+.052,360,smooth=10),(GE,lambda m,n:1.05+.18*(nz(m,14)>.2)),.85);b.ready()
        p,n,w=front(0,1.22);b.solid(box((.17,.02,.10),.1),w,(GE,1.4),.9,M=facing(p,n,out=.004))
        for i,(c_,h_) in enumerate((("a43b28",.11),("777c7b",.13),("c9a23b",.10))):b.solid(box((.018,.018,h_),.2),w,c_,.6,M=facing(p,n,out=.02)@Matrix.Translation((-.05+.05*i,0,.05)))
        for s_ in(1,-1):strap(b,at([(s_*.10,.24,1.12),(s_*.12,.16,1.5),(s_*.12,-.02,1.60),(s_*.115,-.25,1.38)]),.045,"efe9b0",.010,4)
        strap(b,[(-.3,-.02,1.17),(-.3,.2,1.17),(0,.3,1.17),(.3,.2,1.17),(.3,-.02,1.17)],.045,"efe9b0",.008,3)
    elif top=='hoodie':
        round_(hem+.03,.05,(CL,.72),.010)
        p,n,w=front(0,1.10);b.solid(box((.26,.03,.13),.2,(.7,1)),w,(CL,.80),.9,M=facing(p,n,out=.004))
        for s_ in(1,-1):b.solid(tube([(s_*.035,front(s_*.035,1.47)[0][1]-.008,1.47),(s_*.04,front(s_*.04,1.40)[0][1]-.010,1.40),(s_*.042,front(s_*.042,1.34)[0][1]-.006,1.33)],.006,5),'spine_03',(AC,1.),.8)
        bm=bmesh.new();bmesh.ops.create_uvsphere(bm,u_segments=12,v_segments=7,radius=1);b.solid(bm,'spine_03',(CL,.84),.95,M=Matrix.Translation((0,J['neck_01'][1]+.075,neck-.005))@Matrix.Rotation(.5,4,'X')@Matrix.Diagonal((.15,.085,.075,1)))
    elif top=='coat':
        for s_ in(1,-1):
            strap(b,[(s_*.07,.0,neck+.02),(s_*.085,-.12,neck-.02),(s_*.075,-.25,neck-.13),(s_*.02,-.25,neck-.27)],.075,(CL,.68),.012,3)
            for z in(1.08,1.16,1.24):p,n,w=front(s_*.06,z);b.solid(box((.022,.012,.022),.3),w,(AC,1.),.4,M=facing(p,n,out=.006))
    elif top=='plate':
        cm=(torso>.45)&(V[:,2]>1.17)&(V[:,2]<neck-.04)&(np.abs(V[:,0])<.26*slim['spine_03'][0]/.9);b.add(b.cut(cm,wide+.040,420,smooth=16),(CL,lambda m,n:1.+.1*(nz(m,11)>.2)),.45,.05);b.ready()
        for i in range(3):round_(1.13-.055*i,.062,(CL,.84-.10*i),.020,.5)
        p,n,w=front(0,1.36);b.solid(box((.20,.03,.11),.25,(1.15,1)),w,(CL,1.14),.45,M=facing(p,n,out=.004))
        for x_ in(-.13,.13):
            for z in(1.28,1.44):p,n,w=front(x_,z);b.solid(box((.022,.016,.022),.35),w,"8b9090",.4,M=facing(p,n,out=.004))
        b.solid(tube([(0,J['neck_01'][1],neck-.045),(0,J['neck_01'][1],neck+.035)],[.125,.105],12),'spine_03',(CL,.76),.5)
    elif top=='quilt':
        p,n,w=front(0,1.3)
        for z in(1.05,1.19,1.33):
            for s_ in(1,-1):p,n,w=front(s_*.09,z);b.solid(box((.085,.016,.03),.2),w,(AC,1.),.7,M=facing(p,n,out=.004))
        b.solid(tube([(0,J['neck_01'][1]+.01,neck-.05),(0,J['neck_01'][1]+.01,neck+.06)],[.135,.125],12),'spine_03',(CL,.86),.95)
    elif top=='robe':
        strap(b,[(0,-.3,neck-.05),(0,-.3,.95)],.10,(CL,.55),.010,6)
        round_(1.02,.045,"bfa572",.014);p,n,w=front(0,1.36);b.solid(box((.07,.016,.07),.1),w,(AC,1.),.4,M=facing(p,n,out=.008)@Matrix.Rotation(.785,4,'Y'))
        b.solid(tube([(0,J['neck_01'][1]+.012,neck-.06),(0,J['neck_01'][1]+.012,neck+.03)],[.17,.12],12),'spine_03',(CL,.72),.95)
    elif top=='hazmat':
        for z in(1.08,1.36):round_(z,.034,(CL,.52),.008)
        strap(b,[(0,-.4,neck-.03),(0,-.4,.96)],.032,DK,.010,6);p,n,w=front(-.10,1.29);b.solid(box((.09,.012,.075),.1),w,"efe6c6",.8,M=facing(p,n,out=.006));b.solid(box((.04,.012,.04),.1),w,DK,.8,M=facing(p,n,out=.012)@Matrix.Rotation(.785,4,'Y'))
    elif top=='suit':
        for s_ in(1,-1):strap(b,at([(s_*.10,.2,1.2),(s_*.12,.12,1.54),(s_*.11,-.1,1.52),(s_*.05,-.25,1.20)]),.030,(AC,.9),.008,4)
        p,n,w=front(0,1.2);b.solid(box((.12,.018,.13),.2),w,(CL,.55),.7,M=facing(p,n,out=.002))
    elif top=='patched':
        for i in range(7):
            x_=.13*math.sin(i*2.3);z=1.02+.065*i;y_=-1 if i%2 else 1;p,n,w=b.surface((x_,.7*y_,z),(0,-y_,0));b.solid(box((.10,.008,.085),.1),w,[(AC,.9),"5c6b58","84402f"][i%3],.95,M=facing(p,n,out=.003)@Matrix.Rotation(i*.7,4,'Y'))
        strap(b,at([(-.14,.1,1.55),(-.05,-.25,1.38),(.12,-.25,1.12),(.2,-.02,1.02)]),.05,(GE,1.2),.012,4);strap(b,at([(-.14,.1,1.55),(-.05,.25,1.36),(.12,.25,1.12),(.2,-.02,1.02)]),.05,(GE,1.2),.012,4)
    elif naked:
        strap(b,at([(-.15,.05,1.56),(-.05,-.3,1.38),(.10,-.3,1.16),(.18,-.02,1.05)]),.055,(GE,1.2),.012,4);strap(b,at([(-.15,.05,1.56),(-.05,.3,1.36),(.10,.3,1.14),(.18,-.02,1.05)]),.055,(GE,1.2),.012,4)
    elif top=='shirt':
        for s_ in(1,-1):strap(b,[(s_*.075,0,neck+.015),(s_*.07,-.13,neck-.015),(s_*.03,-.25,neck-.055)],.04,(CL,1.15),.010,3)
    # ---- belt and holster
    if top not in('robe','hazmat'):
        b.ready();round_(1.0,.052,(GE,.8),.013);b.ready();p,n,w=front(0,1.0);b.solid(box((.07,.016,.055),.2),w,(AC,.9),.45,M=facing(p,n,out=.006))
        for s_ in(1,-1):p,n,w=b.surface((s_*.8,.03,1.0),(-s_,0,0));b.solid(box((.12,.055,.115),.16),w,(GE,1.1),.9,M=facing(p,n,out=.026));b.solid(box((.126,.062,.04),.16),w,(GE,.8),.9,M=facing(p,n,out=.026)@Matrix.Translation((0,0,.05)))
    p,n,w=b.surface((-.7,-.02,.79),(1,0,0));b.solid(box((.085,.05,.24),.2,(1.35,1.1)),'thigh_r',(GE,.85),.8,M=facing(p,n,out=.03))
    def dirt(m,n,c):
        k=np.clip((.55-m[:,2])/.5,0,1)*(.45+.55*(nz(m,11,3)>-.1));c=c*(1-.42*k[:,None]);edge=(nz(m,30,8)>.42)&(n[:,2]>.2);c[edge]*=1.16;return c
    finish(b,H+f'/{name}.glb',1.,dirt)

if __name__=='__main__':
    a=sys.argv[sys.argv.index('--')+1:] if '--' in sys.argv else []
    for n in a or KIND:make(n)
