import sys,os;sys.path.insert(0,os.path.dirname(os.path.abspath(__file__)))
from kit import *
KIND=dict(
 zed1=dict(skin="a8a290",slim=dict(upperarm=.70,lowerarm=.80,spine_03=(.80,.78,1),spine_02=(.80,.76,1),spine_01=(.82,.82,1),clavicle=.8,thigh=.74,calf=.8,hand=1.18,Head=1.12,neck_01=.8),shirt=("a8402f","7d2c22"),plaid=None,sleeve=(.62,.25),hem=.93,pants=("4d6176","3a4a5c"),leg=(1.02,.42),hair="Hair_SimpleParted",hairc="4a3a2c",shoe=("5d4632",1,1),wound=[(-.06,-1,1.27,.105),(.10,-1,1.10,.07),(.05,1,1.33,.10)],fold=.015,seed=2),
 zed2=dict(skin="b3aaa0",female=True,slim=dict(upperarm=.80,lowerarm=.86,hand=1.2,Head=1.12,thigh=.84,calf=.86,spine_02=(.88,.88,1),spine_03=(.9,.9,1)),shirt=("d8cfb6","b7ab8c"),plaid=None,sleeve=(-.30,-.5),hem=.97,pants=("44726c","335a57"),leg=(.30,.62),hair="Hair_Long",hairc="70452c",shoe=("8c3b32",1,0),wound=[(.06,-1,1.22,.08),(-.10,-1,1.36,.05),(-.05,1,1.2,.08)],fold=.012,seed=5),
 zed3=dict(skin="98a188",slim=dict(upperarm=1.02,lowerarm=1.02,spine_01=(1.32,1.75,1),spine_02=(1.24,1.58,1),pelvis=(1.1,1.22,1),spine_03=(1.04,1.14,1),clavicle=1.,thigh=1.06,calf=1.,hand=1.22,Head=1.12,neck_01=1.15),shirt=("4f7d88","3b6470"),plaid=None,sleeve=(.05,-.05),hem=.96,pants=("5a5046","463e37"),leg=(1.02,1.02),hair="Hair_Buzzed",hairc="3a322b",cap="c08a35",vest="d0762c",shoe=("6b4a30",1,1),wound=[(.09,-1,1.12,.10),(-.08,-1,1.30,.05)],fold=.016,seed=8))
name=sys.argv[sys.argv.index('--')+1];K=KIND[name];sd=K['seed']
b=Body(slim=K['slim'],curl=(26,38),female=K.get('female',False),sub=1,seed=sd);V=b.skin['V'];J=b.J;W=b.weight;N=b.skin['N']
def lim(a,c,t):return np.where(W(a+t,c+t)>.5,b.along(V,a+t,c+t),-9)
fl,fr=lim('lowerarm','hand','_l'),lim('lowerarm','hand','_r');ul,ur=lim('upperarm','lowerarm','_l'),lim('upperarm','lowerarm','_r');kl,kr=lim('calf','foot','_l'),lim('calf','foot','_r')
arm=W('upperarm_l','lowerarm_l','hand_l','clavicle_l','upperarm_r','lowerarm_r','hand_r','clavicle_r');torso=W('spine_01','spine_02','spine_03','pelvis');leg=W('thigh_l','thigh_r','calf_l','calf_r');head=W('Head','neck_01')
eye=np.concatenate([e['V'] for e in b.eyes]);ez=eye[:,2].mean() if b.eyes else 1.72;ey=eye[:,1].min();ex=np.abs(eye[:,0]).mean()
# jaw hangs open
jaw=(head>.5)&(V[:,2]<ez-.078)&(V[:,1]<J['Head'][1]-.02);dz=np.clip((ez-.078-V[:,2])/.02,0,1)*np.clip((J['Head'][1]-.02-V[:,1])/.05,0,1)*(head>.5)*(V[:,2]>J['neck_01'][2]+.0);V[:,2]-=dz*.020;V[:,1]+=dz*.012
wounds=[(np.array([x,None,z],object),sg,r) for x,sg,z,r in K['wound']]
def gash(m):
    k=np.zeros(len(m))
    for c,sg,r in wounds:
        d=np.sqrt((m[:,0]-c[0])**2+(m[:,2]-c[2])**2)+.02*nz(m,24,1);k=np.maximum(k,np.where(np.sign(m[:,1]-.0)==sg,np.clip(1.25-d/r,0,1),0))
    return k
BL,BD,FL=lin("5e1512"),lin("38100e"),lin("9c3527")
def skin(m,n):
    c=np.repeat(lin(K['skin'])[None],len(m),0);q=nz(m,6,sd);c*=(1+.22*q)[:,None];p=nz(m,13,sd+4);c[p>.30]=c[p>.30]*[.80,.74,.86];c[p<-.40]=c[p<-.40]*[.86,1.0,.74]
    hz=(m[:,2]>J['neck_01'][2])
    for x in(-ex,ex):
        d=np.sqrt(((m[:,0]-x)/.030)**2+((m[:,2]-ez)/.024)**2);s=hz&(m[:,1]<ey+.05);c[s]*=(1-.72*np.clip(1.45-d[s],0,1))[:,None]
    mo=hz&(m[:,1]<ey+.05)&(abs(m[:,0])<.034)&(m[:,2]<ez-.066)&(m[:,2]>ez-.108);c[mo]=BD
    ch=hz&(m[:,1]<ey+.07)&(abs(m[:,0])<.05)&(m[:,2]<=ez-.10);c[ch]=c[ch]*.45+BL*.55
    g=gash(m)*(m[:,2]<J['neck_01'][2]+.05);c=np.where((g>.55)[:,None],BD,np.where((g>.12)[:,None],FL*(.8+.4*(nz(m,40)>0))[:,None],c))
    far=np.maximum(0,np.abs(m[:,0])-.62)/.2;s=(nz(m,18,7)+far*1.2>.45)&(np.abs(m[:,0])>.5);c[s]=c[s]*.4+BL*.6;return c
b.add(b.cut(head>.12,0*V[:,0],760),skin,.65,.05)
for x in(-ex,ex):
    bm=bmesh.new();bmesh.ops.create_icosphere(bm,subdivisions=1,radius=1.)
    b.solid(bm,'Head',"ffb83c",.02,0,M=Matrix.Translation((x*1.02,ey+.006,ez-.001))@Matrix.Diagonal((.0125,.010,.0085,1)))
b.add(b.cut((arm>.4)&(V[:,2]>1.),0*V[:,0],820),skin,.65,.05)
b.add(b.cut((torso>.4)&(V[:,2]>.98)&(V[:,2]<1.62),0*V[:,0]-.002,420),skin,.65,.05)
b.add(b.cut((leg>.5),0*V[:,0]-.002,520),skin,.65,.05)
for t,x in(('_l',1),('_r',-1)):
    m=W('foot'+t,'ball'+t)+W('calf'+t)*(np.maximum(kl,kr)>.86)>.5
    if K['shoe'][1 if x>0 else 2]:
        b.add(b.cut(m,.017,190,smooth=26),K['shoe'][0],.8,.1);q=V[W('foot'+t,'ball'+t)>.6];lo,hi=q.min(0),q.max(0);bm=bmesh.new();vs=[]
        for z in(.0,.022):vs.append([bm.verts.new(((lo[0]+hi[0])/2+math.sin(a)*(.052 if math.cos(a)>0 else .042),(lo[1]+hi[1])/2-math.cos(a)*((hi[1]-lo[1])/2+.016),z)) for a in np.linspace(0,math.tau,12,endpoint=False)])
        for k in range(12):bm.faces.new((vs[0][k],vs[0][(k+1)%12],vs[1][(k+1)%12],vs[1][k]))
        for r in vs:bm.faces.new(r)
        w=np.zeros(len(KEEP));w[ID['foot'+t]]=.65;w[ID['ball'+t]]=.35;b.solid(bm,w,"221c19",.9)
    else:b.add(b.cut(m,0*V[:,0],260),skin,.65,.05)
# ---- cloth, torn at every edge
tear=.10*nz(V,15,sd)+.05*nz(V,34,sd+2)
def stained(a,c,plaid,s):
    def f(m,n):
        q=nz(m,7,s)[:,None];r=np.where(q>.18,lin(c),lin(a))
        if plaid:
            u=np.where(np.abs(m[:,0])>.24,m[:,0],m[:,2]);v=np.where(np.abs(m[:,0])>.24,m[:,1],m[:,0]);k=((u*13)%1<.24)|((v*13)%1<.20);r=np.where(k[:,None],lin(c)*.55,r);k=((u*13+.5)%1<.10);r=np.where(k[:,None],lin(plaid),r)
        g=gash(m)+.35*np.clip((m[:,2]-1.38)/.1,0,1)*(m[:,1]<0)*(np.abs(m[:,0])<.12)+.12*nz(m,16,s+3);r=np.where((g>.50)[:,None],BD,np.where((g>.20)[:,None],r*.35+BL*.75,r));d=nz(m,10,s+8);r[d>.34]*=.62;return r
    return f
sl=np.maximum.reduce([np.where(W('upperarm_l')>.5,ul,-9),np.where(W('lowerarm_l','hand_l')>.5,1+fl,-9)]);sr=np.maximum.reduce([np.where(W('upperarm_r')>.5,ur,-9),np.where(W('lowerarm_r','hand_r')>.5,1+fr,-9)])
A,B2=K['sleeve'];cut_=(sl+tear*2>1+A)|(sr+tear*2>1+B2)|(V[:,2]+tear*.6<K['hem'])|(gash(V)+tear>.42)|(head>.62)|((V[:,2]+tear*.3>J['neck_01'][2]-.02)&(np.abs(V[:,0])<.085)&(V[:,1]<.03))
loose=.012+.022*np.clip((1.22-V[:,2])/.25,0,1)*(torso>.5)+.012*np.clip(arm,0,1)
b.add(b.cut(((torso>.35)|(arm>.35))&~cut_,loose+b.folds(V,K['fold'],sd),880),stained(*K['shirt'],K['plaid'],sd),.95,.08)
low=np.maximum(kl,kr);LL,LR=K['leg'];pc=(kl+tear*1.6>LL)|(kr+tear*1.6>LR)|(V[:,2]>1.045)|((np.abs(nz(V,9,sd+6))<.045)&(low>-.0)&(low<.3))
b.add(b.cut(((leg>.35)|(torso>.4))&(V[:,2]<1.06)&~pc,.012+.013*np.clip(leg,0,1)+.012*np.clip(low,0,1)+b.folds(V,K['fold']*1.2,sd+3),800),stained(*K['pants'],None,sd+4),.95,.08);b.ready()
strap(b,[(.18*math.cos(a),.01+.16*math.sin(a),1.0) for a in np.linspace(0,math.tau,11)],.04,"3b2a1f",.010,1)
if K.get('vest'):
    vm=(torso>.4)&(V[:,2]>1.02+tear*.4)&(V[:,2]<1.50)&(np.abs(V[:,0])<.19)&~((np.abs(V[:,0])<.05+.02*np.sin(V[:,2]*20))&(V[:,1]<0))&(gash(V)+tear<.5);b.add(b.cut(vm,loose+.016+b.folds(V,.008,2),420),lambda m,n:np.where((nz(m,6,4)>.24)[:,None],lin(K['vest'])*.6,lin(K['vest'])),.85)
    b.ready()
    for z0 in(1.17,1.36):strap(b,[(.26*math.cos(a),.02+.30*math.sin(a),z0) for a in np.linspace(-math.pi/2+.42,math.pi*1.5-.42,13)],.045,"d9d6a2",.005,2,on=('spine_01','spine_02','spine_03','pelvis'))
# ---- hair and cap
bpy.ops.import_scene.gltf(filepath=H+"/../dl/base/Universal Base Characters[Standard]/Hairstyles/Origin at 0/glTF (Godot)/"+(K['hair'] if K['hair']!='Hair_Buzzed' or not K.get('female') else 'Hair_BuzzedFemale')+".gltf")
o=[o for o in bpy.context.selected_objects if o.type=='MESH'][0];h=b.take(o,0);hv=h['V'];print('hair',hv.min(0).round(2),hv.max(0).round(2),len(h['F']))
if hv[:,2].max()<1.:hv=hv+J['Head']
hv=J['Head']+(hv-J['Head'])*K['slim'].get('Head',1);w=np.zeros((len(hv),len(KEEP)));w[:,ID['Head']]=1
lo=np.clip((J['Head'][2]-hv[:,2])/.12,0,1);w[:,ID['spine_03']]=lo*.6;w[:,ID['Head']]-=lo*.6
mid=hv[h['F']].mean(1);keep=~((mid[:,1]<ey+.055)&(np.abs(mid[:,0])<.075)&(mid[:,2]<ez+.050)&(mid[:,2]>ez-.35));h['F']=h['F'][keep]
b.add(b.thin(hv,h['F'],w,300),lambda m,n:lin(K['hairc'])*(1+.5*(nz(m,26)>.1))[:,None],.8,.12)
if K.get('cap'):
    hd=V[W('Head')>.7];t=hd[:,2].max();c=((hd[:,0].min()+hd[:,0].max())/2,(hd[hd[:,2]>ez][:,1].min()+hd[hd[:,2]>ez][:,1].max())/2,ez+.028);R=(np.abs(hd[hd[:,2]>ez][:,0]).max()+.014,np.ptp(hd[hd[:,2]>ez][:,1])/2+.014,t-ez-.01);bm=bmesh.new();bmesh.ops.create_uvsphere(bm,u_segments=12,v_segments=8,radius=1)
    for v in bm.verts:v.co=Vector((c[0]+v.co.x*R[0],c[1]+v.co.y*R[1],c[2]+v.co.z*R[2]))
    bmesh.ops.delete(bm,geom=[f for f in bm.faces if f.calc_center_median().z<c[2]-.012],context='FACES');b.solid(bm,'Head',lambda m,n:np.where((nz(m,20)>.25)[:,None],lin(K['cap'])*.55,lin(K['cap'])),.7,.06)
    b.solid(box((.15,.10,.016),.2,(.9,.9)),'Head',K['cap'],.7,M=Matrix.Translation((0,c[1]-R[1]-.026,c[2]+.004))@Matrix.Rotation(-.22,4,'X'))
# teeth
for x in(-.018,-.006,.007,.019):b.solid(box((.010,.008,.014),0,(.7,1)),'Head',"d9cda6",.5,M=Matrix.Translation((x,ey-.012+abs(x)*.5,ez-.074)))
def dirt(m,n,c):
    k=np.clip((.45-m[:,2])/.45,0,1)*(.5+.5*(nz(m,11,3)>-.1));return c*(1-.5*k[:,None])+lin("4d3a28")*(.5*k[:,None])
finish(b,H+f'/{name}.glb',1.,dirt)
