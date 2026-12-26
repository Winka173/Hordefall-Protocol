import sys,os;sys.path.insert(0,os.path.dirname(os.path.abspath(__file__)))
from kit import *
b=Body(slim=dict(upperarm=.86,lowerarm=.95,spine_03=(.9,.95,1),spine_02=(.94,.98,1),clavicle=.93,thigh=.94,calf=.98,hand=1.14,Head=1.1),curl=(58,64),seed=3)
V=b.skin['V'];J=b.J;W=b.weight
OL,OL2,RED,LEA,LEA2,SK,DK="6f7547","565c36","a3372a","6d4c30","8a6540","c98f69","2d2c2a"
arm=W('upperarm_l','lowerarm_l','upperarm_r','lowerarm_r','clavicle_l','clavicle_r');fore=np.maximum(np.where(W('lowerarm_l','hand_l')>.5,b.along(V,'lowerarm_l','hand_l'),-1),np.where(W('lowerarm_r','hand_r')>.5,b.along(V,'lowerarm_r','hand_r'),-1))
torso=W('spine_01','spine_02','spine_03','pelvis')
handy=W('hand_l','hand_r')>.5
# ---- skin that shows
face=(W('Head','neck_01')>.5)|((V[:,2]>1.5)&(torso+W('clavicle_l','clavicle_r')>.5)&(abs(V[:,0])<.13))
def skin(m,n):
    c=np.repeat(lin(SK)[None],len(m),0);k=nz(m,9)[:,None];c*=1+.12*k
    low=(m[:,2]<1.665)&(m[:,1]<-.04)&(m[:,2]>1.5);c[low]*=[.8,.78,.78];return c
b.add(b.cut(face,0*V[:,0],1100),skin,.6,.04)
for e in b.eyes:b.add(b.thin(e['V'],e['F'],e['W'],260),lambda m,n:np.repeat(lin("e8e0d2" if 0 else "2b1d18")[None],len(m),0),.4)
b.add(b.cut((fore>.02)&(fore<1.12)&(W('lowerarm_l','lowerarm_r')>.25),0*V[:,0]+.002,420),skin,.6,.05)
tip=b.skin['tip']>.45
b.add(b.cut(handy&(b.skin['tip']>.1),0*V[:,0],700),skin,.6,.05)
b.add(b.cut(((fore>.80))&~tip,0*V[:,0]+.008,900),lambda m,n:np.where((nz(m,40)>.1)[:,None],lin("54402c"),lin("43331f")),.85)
# ---- jacket and trousers, creased and thinned to facets
camo=lambda a,c,s:lambda m,n:np.where((nz(m,8.5,s)>.13)[:,None],lin(c),np.where((nz(m,7,s+9)>.24)[:,None],lin("7d7a4d"),lin(a)))
jm=((torso>.5)|(arm>.5))&(V[:,2]>.90)&(fore<.42)&~((V[:,2]>1.545)&(abs(V[:,0])<.10))&(W('Head','neck_01')<.55)
wide=.021+.010*np.clip((1.25-V[:,2])/.3,0,1)*(torso>.5)+.012*np.clip(arm,0,1)
b.add(b.cut(jm,wide+b.folds(V,.017,1),1750),camo(OL,OL2,1),.92,.08)
leg=W('thigh_l','thigh_r','calf_l','calf_r');tl=np.maximum(np.where(W('calf_l','foot_l')>.5,b.along(V,'calf_l','foot_l'),-1),np.where(W('calf_r','foot_r')>.5,b.along(V,'calf_r','foot_r'),-1))
pm=((leg>.3)|(W('pelvis','spine_01')>.4))&(V[:,2]<1.08)&(tl<.74)
puff=.016+.016*np.clip(leg,0,1)+.020*np.exp(-((tl-.58)/.13)**2)
b.add(b.cut(pm,puff+b.folds(V,.021,5),1750),camo("686c44","4f5433",4),.93,.08)
# rolled cuffs
for t,x in(('l',1),('r',-1)):
    a=J['lowerarm_'+t];c=J['hand_'+t]-a
    for k,r in((.34,.066),(.41,.062)):
        p=Vector((a+c*k).tolist());bm=tube([p-Vector(c.tolist()).normalized()*.022,p,p+Vector(c.tolist()).normalized()*.022],[r*.97,r*1.08,r*.98],10);b.solid(bm,'lowerarm_'+t,"7c8152" if k<.4 else OL2,.9)
# ---- boots
bm_=(tl>.60)|(W('foot_l','foot_r','ball_l','ball_r')>.5)
off=.017+.012*np.clip((tl-.6)/.1,0,1)*(tl<.8);b.add(b.cut(bm_,off,900,smooth=9),lambda m,n:np.where((nz(m,22)>.18)[:,None],lin("86603a"),lin("6b4929")),.7)
for t,x in(('l',1),('r',-1)):
    f=J['foot_'+t];o=J['ball_'+t];foot=(W('foot_'+t,'ball_'+t)>.6);q=V[foot];lo=q.min(0);hi=q.max(0);cx=(lo[0]+hi[0])/2
    sole=bmesh.new();ring=[]
    L0,L1=lo[1]-.026,hi[1]+.016
    for k in range(16):
        a=k*math.tau/16;yy=(L0+L1)/2-math.cos(a)*(L1-L0)/2;w=.062 if yy<(L0+L1)/2 else .049;ring.append((cx+x*.006*(yy<0)+math.copysign(abs(math.sin(a))**.62,math.sin(a))*w,yy))
    lay=[[sole.verts.new((p[0],p[1],z)) for p in ring] for z in(.0,.032)]
    for k in range(16):sole.faces.new((lay[0][k],lay[0][(k+1)%16],lay[1][(k+1)%16],lay[1][k]))
    for l in lay:sole.faces.new(l)
    w=np.zeros(len(KEEP));w[ID['foot_'+t]]=.65;w[ID['ball_'+t]]=.35
    b.solid(sole,w,"2b231d",.95)
b.ready()
for t in 'lr':
    f=J['foot_'+t]
    for k in range(7):
        z=.085+k*.034;p,n,w=b.surface((f[0],f[1]-.4,z),(0,1,0));b.solid(box((.05-.002*k,.009,.009),.2),w,"9c8560",.9,M=facing(p,n,out=.001)@Matrix.Rotation(.16*(-1)**k,4,'Y'))
    p,n,w=b.surface((J['calf_'+t][0],-.5,.505),(0,1,0));b.solid(box((.135,.05,.15),.28,(.86,.9)),'calf_'+t,"77532f",.75,M=facing(p,n,out=.012));b.solid(box((.09,.03,.085),.3),'calf_'+t,"8c6a42",.7,M=facing(p,n,out=.036))
    z=.455
    for z in(.455,.55):strap(b,[(J['calf_'+t][0]+.09*math.cos(a),.02+.1*math.sin(a),z) for a in np.linspace(0,math.tau,9)],.024,DK,.007,2,on=("calf_"+t,"thigh_"+t))
# ---- belt, harness, pouches
strap(b,[(.19*math.cos(a),.01+.16*math.sin(a),1.0) for a in np.linspace(0,math.tau,13)],.055,"4a3422",.014,2)
b.ready()
p,n,w=b.surface((0,-.5,1.0),(0,1,0));b.solid(box((.07,.016,.055),.2),w,"b09a63",.45,M=facing(p,n,out=.006))
for x in(1,-1):
    strap(b,[(x*.105,.20,1.12),(x*.12,.18,1.42),(x*.125,.05,1.60),(x*.13,-.08,1.54),(x*.125,-.2,1.36),(x*.11,-.2,1.17)],.052,"7a6238",.013,4)
b.ready()
strap(b,[(.16,-.12,1.30),(0,-.2,1.31),(-.16,-.12,1.30)],.034,"7a6238",.011,4)
b.ready()
p,n,w=b.surface((0,-.5,1.31),(0,1,0));b.solid(box((.075,.02,.045),.2),w,DK,.5,M=facing(p,n,out=.008))
for x in(1,-1):
    p,n,w=b.surface((x*.125,-.5,1.40),(0,1,0));b.solid(box((.06,.018,.03),.2),w,"a38f5c",.4,M=facing(p,n,out=.006))
    for k,(dx,h) in enumerate(((.085,.115),(.168,.105))):
        p,n,w=b.surface((x*dx,-.5,1.115),(0,1,0));b.solid(box((.077,.052,h),.14,(1.02,1.1)),w,"74592f" if k else "80643a",.9,M=facing(p,n,out=.022));b.solid(box((.082,.06,.036),.16),w,"604826",.9,M=facing(p,n,out=.024)@Matrix.Translation((0,0,h*.42)));b.solid(box((.018,.01,.03),.2),w,"b7a06a",.5,M=facing(p,n,out=.054)@Matrix.Translation((0,0,h*.24)))
    p,n,w=b.surface((x*.6,.03,1.0),(-x,0,0));b.solid(box((.13,.06,.12),.16),w,"6b512c",.9,M=facing(p,n,out=.028));b.solid(box((.136,.068,.04),.16),w,"553f22",.9,M=facing(p,n,out=.028)@Matrix.Translation((0,0,.05)))
    # flap pocket on the thigh
    if x>0:p,n,w=b.surface((x*.6,-.03,.70),(-x,0,0));b.solid(box((.13,.035,.15),.16),'thigh_l',"5d6339",.92,M=facing(p,n,out=.012));b.solid(box((.138,.042,.05),.18),'thigh_l',"505631",.92,M=facing(p,n,out=.014)@Matrix.Translation((0,0,.065)))
# holster and its two straps on the right leg
p,n,w=b.surface((-.6,-.02,.79),(1,0,0));b.solid(box((.085,.05,.24),.2,(1.35,1.1)),'thigh_r',"4b3521",.8,M=facing(p,n,out=.03));b.solid(box((.05,.045,.11),.2),'thigh_r',DK,.5,M=facing(p,n,out=.04)@Matrix.Translation((.012,0,.14))@Matrix.Rotation(-.25,4,'Y'))
for z in(.74,.66):strap(b,[(-.125+.115*math.cos(a),.0+.12*math.sin(a),z) for a in np.linspace(0,math.tau,11)],.03,"4a3422",.009,2,on=("thigh_r","calf_r"))
# ---- pack with a field radio
bk='spine_03';y=.235
p,n,w=b.surface((0,.7,1.33),(0,-1,0));y=p[1]
def B(c,s_,col,r=.9,bev=.13,tap=(1,1),rot=None):
    M=Matrix.Translation((c[0],y+c[1],c[2]));M=M@rot if rot else M;return b.solid(box(s_,bev,tap),bk,col,r,M=M)
B((0,.085,1.30),(.33,.17,.40),"7a5a36",tap=(.92,.88));B((0,.10,1.525),(.345,.20,.075),"634726",bev=.3);B((0,.185,1.24),(.24,.065,.19),"85643d");B((0,.19,1.345),(.25,.075,.045),"5b4124")
for x in(1,-1):B((x*.09,.186,1.40),(.028,.022,.30),"3f2f1f");B((x*.09,.225,1.335),(.036,.014,.034),"bfa96f",.45);B((x*.20,.08,1.22),(.075,.13,.2),"6d4f2d",tap=(.9,.9));B((x*.2,.08,1.335),(.082,.138,.04),"573e22")
B((.12,.10,1.62),(.13,.13,.17),"4d5247",.6);B((.12,.032,1.63),(.095,.012,.09),"2f3330",.6)
for i in range(3):B((.09+.03*i,.024,1.69),(.016,.02,.016),"c9b980",.5)
b.solid(tube([(.165,y+.13,1.69),(.168,y+.135,1.80),(.172,y+.14,2.06)],[.013,.008,.005],6),bk,DK,.5);b.solid(tube([(.165,y+.13,1.69),(.166,y+.131,1.745)],[.02,.017],7),bk,"3a3a38",.5)
b.solid(tube([(.07,y+.12,1.70),(.02,y+.11,1.78),(-.06,y+.09,1.74),(-.10,y+.02,1.64)],.008,6),bk,DK,.6)
b.solid(tube([(-.21,y+.06,1.625),(-.06,y+.06,1.63),(.04,y+.06,1.625)],[.058,.062,.058],9),bk,"8b8455",.95)
for x in(-.16,-.02):b.solid(tube([(x-.012,y+.06,1.627),(x+.012,y+.06,1.627)],[.066,.066],9),bk,"3f2f1f",.9)
# ---- scarf
rs=random.Random(4)
def ringy(z,rx,ry,h,col,sd):
    bm=bmesh.new();S=18;rows=[]
    for r in range(5):
        a=r/4*math.pi;rows.append([])
        for k in range(S):
            t=k*math.tau/S;w=.012*math.sin(t*5+sd+r)+.008*math.sin(t*9+sd*2);rr=1+math.sin(a)*.22+w*3
            rows[-1].append(bm.verts.new((math.cos(t)*rx*rr,.022+math.sin(t)*ry*rr,z+math.cos(a)*h+.010*math.sin(t*4+sd)-.03*max(0,-math.sin(t)))))
    for u,v in zip(rows,rows[1:]):
        for k in range(S):bm.faces.new((u[k],u[(k+1)%S],v[(k+1)%S],v[k]))
    w=np.zeros(len(KEEP));w[ID['spine_03']]=.6;w[ID['neck_01']]=.4;b.solid(bm,w,col,.95,.1)
ringy(1.535,.118,.118,.042,RED,1);ringy(1.585,.098,.10,.035,"b84433",3)
b.ready();bm=bmesh.new();g=[]
for r in range(5):
    row=[]
    for k in range(6):
        u=k/5-.5;w_=.13*(1-r/4.6);p,n,w=b.surface((u*2*w_,-.5,1.52-.036*r),(0,1,0));row.append(bm.verts.new(Vector(p)+Vector(n)*(.016+.010*math.sin(k*2.1+r*1.3))))
    g.append(row)
for u,v in zip(g,g[1:]):
    for k in range(5):bm.faces.new((u[k],u[k+1],v[k+1],v[k]))
b.solid(bm,'spine_03',"97301f",.95,.1)
# ---- helmet
hd=np.array(J['Head']);top=V[W('Head')>.5].max(0)[2];hv=V[(W('Head')>.6)&(V[:,2]>hd[2]+.10)];c=np.array([0,(hv[:,1].min()+hv[:,1].max())/2+.006,hd[2]+.128]);R=np.array([np.abs(hv[:,0]).max()+.026,(hv[:,1].max()-hv[:,1].min())/2+.030,top-c[2]+.034])
bm=bmesh.new();bmesh.ops.create_uvsphere(bm,u_segments=18,v_segments=12,radius=1)
for v in bm.verts:
    o=v.co.copy();pw=.90;v.co=Vector((c[0]+math.copysign(abs(o.x)**pw,o.x)*R[0],c[1]+math.copysign(abs(o.y)**pw,o.y)*R[1],c[2]+o.z*R[2]))
kill=[f for f in bm.faces if f.calc_center_median().z<c[2]-.062-.03*(f.calc_center_median().y>c[1]) or (f.calc_center_median().y<c[1]-.035 and f.calc_center_median().z<c[2]+.030)]
bmesh.ops.delete(bm,geom=kill,context='FACES')
def helm(m,n):
    q=np.where((nz(m,13,2)>.12)[:,None],lin("5a6140"),lin("6c7350"));return np.where((nz(m,34,5)>.36)[:,None],lin("b4ab86"),q)
b.solid(bm,'Head',helm,.55,.05)
# brim, side cups, ridge, visor goggles, mic
fr=c[1]-R[1]
pts=[(math.sin(a)*(R[0]+.004),c[1]-math.cos(a)*(R[1]+.004),c[2]+.030) for a in np.linspace(-1.32,1.32,9)];b.solid(tube(pts,.013,6),'Head',"454b32",.6)
b.solid(box((.045,.02,.10),.2),'Head',"3f3a33",.5,M=Matrix.Translation((0,fr+.012,c[2]+.083))@Matrix.Rotation(-.55,4,'X'))
b.solid(tube([(0,c[1]-math.cos(a)*(R[1]+.006),c[2]+math.sin(a)*(R[2]+.006)) for a in np.linspace(.55,2.6,8)],.011,5),'Head',"4d5338",.6)
for x in(1,-1):
    b.solid(tube([(x*(R[0]-.022),c[1]+.012,c[2]-.030),(x*(R[0]+.020),c[1]+.012,c[2]-.030)],[.050,.042],10),'Head',"474c36",.55);b.solid(tube([(x*(R[0]+.016),c[1]+.012,c[2]-.030),(x*(R[0]+.028),c[1]+.012,c[2]-.030)],[.026,.022],8),'Head',"25262a",.5)
    b.solid(tube([(x*(R[0]+.004),c[1]-.01,c[2]-.06),(x*.07,c[1]-.055,c[2]-.165),(0,c[1]-.075,c[2]-.185)],.008,5),'Head',DK,.8)
gp=[]
for a in np.linspace(-1.12,1.12,8):gp.append((math.sin(a)*(R[0]-.012),c[1]-math.cos(a)*(R[1]+.004),c[2]-.010))
bm=bmesh.new();r0=[bm.verts.new((p[0],p[1],p[2]+.030)) for p in gp];r1=[bm.verts.new((p[0]*1.02,p[1]-.012,p[2])) for p in gp];r2=[bm.verts.new((p[0],p[1]+.002,p[2]-.032+.012*(abs(p[0])<.02))) for p in gp]
for u,v in((r0,r1),(r1,r2)):
    for k in range(7):bm.faces.new((u[k],u[k+1],v[k+1],v[k]))
b.solid(bm,'Head',lambda m,n:np.where((m[:,2]>c[2]-.008)[:,None],lin("9ec3c4"),lin("5c8790")),.15,.12)
for dz in(.031,-.034):b.solid(tube([(p[0]*1.01,p[1]-.003,p[2]+dz) for p in gp],.0075,5),'Head',DK,.6)
b.solid(tube([(R[0]+.022,c[1]-.0,c[2]-.05),(R[0]-.01,c[1]-.075,c[2]-.10),(.045,fr+.005,c[2]-.118)],.006,5),'Head',DK,.5);b.solid(box((.035,.022,.02),.25),'Head',"1d1d1f",.6,M=Matrix.Translation((.04,fr+.002,c[2]-.118)))
def dirt(m,n,c):
    k=np.clip((.55-m[:,2])/.5,0,1)*(.45+.55*(nz(m,11,3)>-.1));mud=lin("5a4027");c=c*(1-.5*k[:,None])+mud*(.5*k[:,None])
    edge=(nz(m,30,8)>.42)&(n[:,2]>.2);c[edge]*=1.22;return c
finish(b,H+'/hero.glb',1.,dirt)
