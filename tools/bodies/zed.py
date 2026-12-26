# Bodies of the infected.   blender -b -t 4 -P zed.py -- zed1 zed4 ...   (no names: all)
# One body for each way to be dressed and built. Shirt, trousers, leather, trim
# and skin are slots 1 to 5 filled in by the game (game/flesh.gd, WEAR); blood,
# wounds, hair and teeth keep the colour given here.
import sys,os;sys.path.insert(0,os.path.dirname(os.path.abspath(__file__)))
from kit import *
CL,PA,GE,AC,SK=1,2,3,4,5
BL,BD,FL=lin("5e1512"),lin("38100e"),lin("9c3527")
THIN=dict(upperarm=.70,lowerarm=.80,spine_03=(.80,.78,1),spine_02=(.80,.76,1),spine_01=(.82,.82,1),clavicle=.8,thigh=.74,calf=.8,hand=1.18,Head=1.12,neck_01=.8)
MEAN=dict(upperarm=.86,lowerarm=.9,spine_03=(.9,.9,1),spine_02=(.9,.9,1),spine_01=(.93,.95,1),clavicle=.9,thigh=.88,calf=.9,hand=1.18,Head=1.12,neck_01=.9)
STARVED=dict(upperarm=.58,lowerarm=.72,spine_03=(.78,.74,1),spine_02=(.70,.62,1),spine_01=(.68,.64,1),pelvis=(.82,.82,1),clavicle=.78,thigh=.60,calf=.70,hand=1.3,Head=1.14,neck_01=.7)
FAT=dict(upperarm=1.02,lowerarm=1.02,spine_01=(1.32,1.75,1),spine_02=(1.24,1.58,1),pelvis=(1.1,1.22,1),spine_03=(1.04,1.14,1),clavicle=1.,thigh=1.06,calf=1.,hand=1.22,Head=1.12,neck_01=1.15)
WIDE=dict(upperarm=1.26,lowerarm=1.18,spine_03=(1.24,1.16,1),spine_02=(1.1,1.08,1),spine_01=(1.,1.04,1),clavicle=1.14,thigh=1.04,calf=1.02,hand=1.4,Head=1.04,neck_01=1.3)
HUGE=dict(upperarm=1.62,lowerarm=1.55,spine_03=(1.42,1.4,1),spine_02=(1.34,1.42,1),spine_01=(1.26,1.4,1),pelvis=(1.2,1.2,1),clavicle=1.3,thigh=1.32,calf=1.24,hand=1.72,Head=1.02,neck_01=1.6)
WOMAN=dict(upperarm=.80,lowerarm=.86,hand=1.2,Head=1.12,thigh=.84,calf=.86,spine_02=(.88,.88,1),spine_03=(.9,.9,1))
# sleeve: right and left, 0 at the elbow, 1 at the wrist, below 0 up the arm.
# leg: the same for the shins. shoe: colour or slot, left, right.
def spec(top,slim,sleeve=(.62,.25),hem=.93,leg=(1.02,.42),hair="Hair_SimpleParted",hairc="4a3a2c",shoe=("5d4632",1,1),wound=((-.06,-1,1.27,.105),(.10,-1,1.10,.07),(.05,1,1.33,.10)),fold=.015,seed=2,female=False,hat=None,swell=(),stump=None,plaid=False,tris=1.):
    return dict(top=top,slim=slim,sleeve=sleeve,hem=hem,leg=leg,hair=hair,hairc=hairc,shoe=shoe,wound=wound,fold=fold,seed=seed,female=female,hat=hat,swell=swell,stump=stump,plaid=plaid,tris=tris)
KIND=dict(
 zed1=spec('shirt',THIN,plaid=True),
 zed2=spec('shirt',WOMAN,(-.30,-.5),.97,(.30,.62),"Hair_Long","70452c",("8c3b32",1,0),((.06,-1,1.22,.08),(-.10,-1,1.36,.05),(-.05,1,1.2,.08)),.012,5,True),
 zed3=spec('vest',FAT,(.05,-.05),.96,(1.02,1.02),"Hair_Buzzed","3a322b",("6b4a30",1,1),((.09,-1,1.12,.10),(-.08,-1,1.30,.05)),.016,8,hat='hard'),
 # bent double under a hump, hood up
 zed4=spec('hood',MEAN,(.9,.7),.92,(1.02,.7),None,wound=((.05,-1,1.16,.09),(.10,1,1.28,.12)),fold=.018,seed=11,hat='hood',swell=((0,.16,1.44,.17,.085),(.08,.17,1.36,.10,.03))),
 # all shoulders
 zed5=spec('tank',WIDE,(-.8,-.8),.97,(1.02,1.02),None,"5a2a20",("4a3c30",1,1),((.10,-1,1.36,.07),(-.12,1,1.40,.12)),.012,13,hat='mohawk'),
 zed6=spec('suit',THIN,(.92,.55),.90,(1.02,.95),None,"3a342e",("2c2624",1,1),((.07,-1,1.16,.10),(-.03,1,1.24,.09)),.012,14,hat='rim'),
 zed7=spec('coat',MEAN,(.9,.62),.95,(1.02,1.02),"Hair_SimpleParted","8d8779",("40342c",1,1),((-.05,-1,1.20,.11),(.08,1,1.36,.08)),.012,15),
 zed8=spec('gown',STARVED,(-.35,-.4),.95,(-.9,-.9),"Hair_Buzzed","5a4a3e",("",0,0),((.05,-1,1.18,.09),),.012,16,hat='bandage'),
 zed9=spec('scrubs',WOMAN,(-.25,-.35),.92,(1.02,.8),"Hair_Buzzed","3a2a22",("dfe4e0",1,1),((-.05,-1,1.14,.10),(.06,-1,1.36,.05)),.013,17,True,hat='surgeon'),
 zed10=spec('bib',MEAN,(.10,.3),.95,(1.02,.9),"Hair_Buzzed","6a5030",("5a4430",1,1),((-.10,-1,1.36,.06),(.05,1,1.2,.10)),.015,18,hat='straw'),
 zed11=spec('webbing',MEAN,(.35,.95),.94,(1.02,1.02),"Hair_Buzzed","3a322b",("3c352c",1,1),((.10,-1,1.08,.08),(-.08,1,1.36,.08)),.015,19,hat='helmet'),
 zed12=spec('police',MEAN,(-.15,-.1),.95,(1.02,1.02),"Hair_Buzzed","2e2824",("26221f",1,1),((-.07,-1,1.24,.09),(.05,1,1.15,.08)),.010,20,hat='peaked'),
 zed13=spec('jump',MEAN,(.5,.05),.90,(1.02,.75),None,"3a322b",("d8d4c8",1,0),((-.05,-1,1.21,.08),(.08,-1,1.08,.06),(0,1,1.3,.1)),.014,21),
 zed14=spec('shroud',THIN,(.6,.35),.93,(.3,.5),None,shoe=("",0,0),wound=((.03,-1,1.2,.08),),fold=.022,seed=22,hat='hood'),
 zed15=spec('shirt',MEAN,(.4,-.3),.95,(.95,1.02),"Hair_SimpleParted","2f2722",("4d3b2c",1,1),((.13,-1,1.40,.09),(.12,1,1.38,.12)),.015,23,stump='l'),
 # runs with nothing on but torn shorts
 zed16=spec('bare',THIN,(-9,-9),.95,(-.25,-.4),"Hair_Buzzed","4a3a2c",("c9c4b4",0,1),((.06,-1,1.30,.07),(-.05,1,1.30,.10)),.012,24),
 zed17=spec('open',MEAN,(.3,.55),.94,(1.02,.6),None,"4a4030",("4a3c30",1,1),((-.10,1,1.3,.07),),.014,25,swell=((0,-.10,1.50,.115,.085),(.07,-.06,1.47,.07,.04),(-.08,-.05,1.46,.07,.045),(0,-.16,1.14,.18,.07)),hat='rim'),
 zed18=spec('hazmat',MEAN,(1.02,.8),.9,(1.02,1.02),None,shoe=("3b3f36",1,1),wound=((.07,-1,1.20,.08),(-.05,1,1.3,.09)),fold=.016,seed=26,hat='mask'),
 zed19=spec('hood',WOMAN,(.8,.95),.96,(1.02,1.02),"Hair_Buns","2e2420",("b9b2a4",1,1),((.05,-1,1.18,.08),(.06,1,1.32,.08)),.014,27,True),
 # the heavies: a back like a wall, arms to the knees
 zed20=spec('bare',HUGE,(-9,-9),.95,(.55,.2),None,"3a322b",("",0,0),((.13,-1,1.36,.10),(-.10,-1,1.12,.08),(.10,1,1.40,.14)),.014,28,swell=((0,.17,1.46,.22,.07),(.24,.05,1.52,.10,.05)),tris=1.15),
 # what is left when hunger has had everything
 zed21=spec('bare',STARVED,(-9,-9),.95,(-.5,-.65),"Hair_Buzzed","8a8272",("",0,0),((-.05,-1,1.16,.08),(.03,1,1.28,.08)),.012,29),
 # fat, stripped to a vest that gave up
 zed22=spec('tank',dict(FAT,spine_01=(1.5,1.95,1),spine_02=(1.36,1.72,1),pelvis=(1.3,1.34,1),thigh=1.3,calf=1.12),(-.8,-.8),1.03,(.3,.35),None,"3a322b",("7a6a50",1,1),((.10,-1,1.30,.07),(-.12,1,1.2,.10)),.014,30,hat='rim'))

def make(name):
    K=KIND[name];sd=K['seed'];top=K['top'];slim=K['slim'];fem=K['female'];hat=K['hat'];q_=K['tris']
    b=Body(slim=slim,curl=(26,38),female=fem,sub=1,seed=sd);V=b.skin['V'];J=b.J;W=b.weight;N=b.skin['N']
    for x,y,z,r,k in K['swell']:
        d=np.linalg.norm(V-np.array([x,y,z]),axis=1);out=V-np.array([0,.03,z]);out/=np.maximum(np.linalg.norm(out,axis=1,keepdims=True),1e-6);limb=W('Head','lowerarm_l','lowerarm_r','hand_l','hand_r');V+=out*(k*np.exp(-(d/r)**2)*(1-limb))[:,None]
    def lim(a,c,t):return np.where(W(a+t,c+t)>.5,b.along(V,a+t,c+t),-9)
    fl,fr=lim('lowerarm','hand','_l'),lim('lowerarm','hand','_r');ul,ur=lim('upperarm','lowerarm','_l'),lim('upperarm','lowerarm','_r');kl,kr=lim('calf','foot','_l'),lim('calf','foot','_r');tl,tr=lim('thigh','calf','_l'),lim('thigh','calf','_r')
    arm=W('upperarm_l','lowerarm_l','hand_l','clavicle_l','upperarm_r','lowerarm_r','hand_r','clavicle_r');torso=W('spine_01','spine_02','spine_03','pelvis');leg=W('thigh_l','thigh_r','calf_l','calf_r');head=W('Head','neck_01')
    eye=np.concatenate([e['V'] for e in b.eyes]);ez=eye[:,2].mean();ey=eye[:,1].min();ex=np.abs(eye[:,0]).mean();neck=J['neck_01'][2];sw=slim.get('spine_03',(1,1,1))[0]
    gone=(W('lowerarm_l','hand_l')>.5)&(fl>.12) if K['stump'] else np.zeros(len(V),bool)
    # jaw hangs open
    dz=np.clip((ez-.078-V[:,2])/.02,0,1)*np.clip((J['Head'][1]-.02-V[:,1])/.05,0,1)*(head>.5)*(V[:,2]>neck);V[:,2]-=dz*.020;V[:,1]+=dz*.012
    def gash(m):
        k=np.zeros(len(m))
        for x,sg,z,r in K['wound']:
            d=np.sqrt((m[:,0]-x)**2+(m[:,2]-z)**2)+.02*nz(m,24,1);k=np.maximum(k,np.where(np.sign(m[:,1])==sg,np.clip(1.25-d/r,0,1),0))
        return k
    ref=lin("a8a290")
    def skin(m,n):
        c=np.ones((len(m),3));S=np.full(len(m),SK);q=nz(m,6,sd);c*=(1+.22*q)[:,None];p=nz(m,13,sd+4);c[p>.30]*=[.80,.74,.86];c[p<-.40]*=[.86,1.0,.74]
        hz=m[:,2]>neck
        for x in(-ex,ex):
            d=np.sqrt(((m[:,0]-x)/.030)**2+((m[:,2]-ez)/.024)**2);s=hz&(m[:,1]<ey+.05);c[s]*=(1-.72*np.clip(1.45-d[s],0,1))[:,None]
        if top in('bare','open','tank'):
            # ribs, breastbone and belly
            f=(m[:,1]<.02)&(np.abs(m[:,0])<.17*sw/.8)&(m[:,2]<1.46);a=np.abs(m[:,0])
            if sw<1.1:
                for i in range(5):c[f&(a>.025)&(np.abs(m[:,2]-(1.36-.045*i)+.16*a)<.007)]*=.66
            c[f&(a<.010)]*=.76;c[f&(np.abs(m[:,2]-1.335-.12*a)<.009)]*=.78
            c[(m[:,1]>.05)&(np.abs(m[:,0])<.012)]*=.68
        def paint(s,col):c[s]=col[s] if len(col)==len(c) else col;S[s]=0
        mo=hz&(m[:,1]<ey+.05)&(abs(m[:,0])<.034)&(m[:,2]<ez-.066)&(m[:,2]>ez-.108);paint(mo,BD)
        a=c*ref;ch=hz&(m[:,1]<ey+.07)&(abs(m[:,0])<.05)&(m[:,2]<=ez-.10);paint(ch,a*.45+BL*.55)
        g=gash(m)*(m[:,2]<neck+.05);paint((g>.12)&(g<=.55),FL*(.8+.4*(nz(m,40)>0))[:,None]);paint(g>.55,BD)
        far=np.maximum(0,np.abs(m[:,0])-.62)/.2;s=(nz(m,18,7)+far*1.2>.45)&(np.abs(m[:,0])>.5);paint(s,a*.4+BL*.6);return c,S
    bare=top in('bare','open');full=hat=='mask'
    if full:b.add(b.cut((head>.3)&(V[:,2]<J['Head'][2]+.02),0*V[:,0],140),skin,.65,.05)
    else:
        b.add(b.cut(head>.12,0*V[:,0],760),skin,.65,.05)
        for x in(-ex,ex):
            bm=bmesh.new();bmesh.ops.create_icosphere(bm,subdivisions=1,radius=1.);b.solid(bm,'Head',"ffb83c",.02,0,M=Matrix.Translation((x*1.02,ey+.006,ez-.001))@Matrix.Diagonal((.0125,.010,.0085,1)))
    b.add(b.cut((arm>.4)&(V[:,2]>1.)&~gone,0*V[:,0],int(820*q_)),skin,.65,.05)
    b.add(b.cut((torso>.4)&(V[:,2]>.98)&(V[:,2]<1.62),0*V[:,0]-.002,int((1100 if bare or top=='tank' else 420)*q_)),skin,.65,.05)
    b.add(b.cut((leg>.5),0*V[:,0]-.002,520),skin,.65,.05)
    if K['stump']:
        a=J['lowerarm_l'];d=J['hand_l']-a;d/=np.linalg.norm(d);bm=bmesh.new();bmesh.ops.create_icosphere(bm,subdivisions=2,radius=.052)
        b.solid(bm,'lowerarm_l',lambda m,n:np.where((nz(m,40)>.05)[:,None],FL,BD),.4,M=Matrix.Translation((a+d*.03).tolist()));b.solid(tube([tuple(a+d*.02),tuple(a+d*.11),tuple(a+d*.135)],[.017,.015,.006],6),'lowerarm_l',"d8c9a4",.5)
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
    tear=.10*nz(V,15,sd)+.05*nz(V,34,sd+2);SOFT=lin("6a6258")
    def stained(slot,plaid,s,mild=0.):
        def f(m,n):
            c=np.ones((len(m),3));S=np.full(len(m),slot);q=nz(m,7,s);c[q>.18]*=.74
            if plaid:
                out=np.abs(m[:,0])>.24;u=np.where(out,m[:,0],m[:,2]);v=np.where(out,m[:,1],m[:,0]);c[((u*13)%1<.24)|((v*13)%1<.20)]=.42;c[(u*13+.5)%1<.10]=1.7
            if top in('hood','shirt') and not plaid:c[(m[:,1]<0)&(np.abs(m[:,0])<.010)&(m[:,2]>1.)]*=.6
            c[nz(m,10,s+8)>.34]*=.66
            g=gash(m)+.35*np.clip((m[:,2]-1.38)/.1,0,1)*(m[:,1]<0)*(np.abs(m[:,0])<.12)+.12*nz(m,16,s+3)-mild;wet=(g>.20)&(g<=.5);c[wet]=c[wet]*SOFT*.35+BL*.75;S[wet]=0;c[g>.5]=BD;S[g>.5]=0;return c,S
        return f
    sl=np.maximum.reduce([np.where(W('upperarm_l')>.5,ul,-9),np.where(W('lowerarm_l','hand_l')>.5,1+fl,-9)]);sr=np.maximum.reduce([np.where(W('upperarm_r')>.5,ur,-9),np.where(W('lowerarm_r','hand_r')>.5,1+fr,-9)])
    tail=top in('shirt','bib','vest','hood','open','scrubs','webbing','tank','police','suit','coat')
    A,B2=K['sleeve'];deep=.10 if top in('tank','bib0') else .02
    cut_=(sl+tear*2>1+A)|(sr+tear*2>1+B2)|(V[:,2]+tear*.3<(1.0 if tail else K['hem']))|(gash(V)+tear>.42)|(head>.62)|((V[:,2]+tear*.3>neck-deep)&(np.abs(V[:,0])<.085+(deep>.05)*.03)&(V[:,1]<.03))|gone
    if top=='open':cut_=cut_|((V[:,1]<.02)&(np.abs(V[:,0])<.085+.03*np.sin(V[:,2]*17)+tear*.3))
    ease=dict(tank=.006,scrubs=.018,hood=.022,coat=.016,suit=.014,hazmat=.026,jump=.018,shroud=.03).get(top,.012)
    loose=ease+.022*np.clip((1.22-V[:,2])/.25,0,1)*(torso>.5)*(top!='tank')+ease*np.clip(arm,0,1)
    if top in('shroud','gown'):loose=loose+.05*np.clip((np.maximum(fl,fr)-.1)/.6,0,1)*(arm>.5)
    fold=b.folds(V,K['fold'],sd)
    if top!='bare':b.add(b.cut(((torso>.35)|(arm>.35))&~cut_,loose+fold,int(900*q_)),stained(CL,K['plaid'],sd),.95,.08)
    low=np.maximum(kl,kr);thigh=np.maximum(tl,tr);LL,LR=K['leg'];hole=(np.abs(nz(V,9,sd+6))<.045)&(low>0)&(low<.3)&(top not in('hazmat','scrubs'))
    along=lambda k,t:np.where(k>-8,k,t-1);pc=(along(kl,tl)+tear*1.6>LL)|(along(kr,tr)+tear*1.6>LR)|(V[:,2]>1.045)|hole
    pslot=CL if top in('hazmat','jump') else PA
    b.add(b.cut(((leg>.35)|(torso>.4))&(V[:,2]<1.06)&~pc,.012+.013*np.clip(leg,0,1)+.012*np.clip(low,0,1)*(low<2)+b.folds(V,K['fold']*1.2,sd+3),int(800*q_)),stained(pslot,None,sd+4,.1),.95,.08);b.ready()
    trunk=('spine_01','spine_02','spine_03','pelvis','thigh_l','thigh_r');front=lambda x,z:b.surface((x,-.8,z),(0,1,0))
    def round_(z,wd,col,th=.012,rough=.9,tilt=0.):
        v=[];f=[];n=0
        for p in b.parts:
            ok=(p["W"][:,[ID[x] for x in trunk]].sum(1)>.5)[p["F"]].all(1);v+=p["V"].tolist();f+=(p["F"][ok]+n).tolist();n+=len(p["V"])
        tr_=BVHTree.FromPolygons(v,f);pts=[]
        for a in np.linspace(0,math.tau,17):
            d=Vector((math.cos(a),math.sin(a),0));h=tr_.ray_cast(Vector((0,.02,z+tilt*math.cos(a)))+d*.9,-d)
            if h[0]:pts.append(tuple(h[0]))
        strap(b,pts,wd,col,th,1,rough,on=trunk)
    def skirt(z0,z1,flare,col,open_=0.,sides=22,rows=6,rag=.07):
        # Hangs from the hips and swings with the thighs.
        v=[];f=[];n=0
        for p in b.parts:
            ok=(p["W"][:,[ID[x] for x in trunk]].sum(1)>.5)[p["F"]].all(1);v+=p["V"].tolist();f+=(p["F"][ok]+n).tolist();n+=len(p["V"])
        tr_=BVHTree.FromPolygons(v,f);P=[];Q=[];ww=[]
        for i in range(sides+1):
            a=-math.pi/2+open_+(math.tau-2*open_)*i/sides;d=Vector((math.cos(a),math.sin(a),0));h=tr_.ray_cast(Vector((0,.02,z0))+d*.9,-d);r=((h[0]-Vector((0,.02,z0))).length if h[0] else .2)+.012
            for j in range(rows+1):
                k=j/rows;z=z0+(z1-z0)*k-(rag*noise.noise(Vector((a*2.3,sd,0)))*1.6+rag*(i%2)*.5)*(k>.99);e=r+flare*k+.014*math.sin(a*7+sd)*k;P.append((d.x*e,.02+d.y*e,z))
                t=min(1,max(0,(.95-z)/.35));s_=min(1,max(0,.5+d.x*1.4));w=np.zeros(len(KEEP));w[ID['pelvis']]=1-t*.85;w[ID['thigh_l']]=t*.85*s_;w[ID['thigh_r']]=t*.85*(1-s_);ww.append(w)
        R=rows+1
        for i in range(sides):
            for j in range(rows):
                a=i*R+j;q=[a,a+1,a+R+1,a+R];Q+=[(q[0],q[1],q[2]),(q[0],q[2],q[3])]
        P=np.array(P);Q=np.array(Q);inner=P-np.array([1,1,0])*((P-[0,.02,0])*.03);m=len(P)
        b.add(dict(V=np.concatenate([P,inner]),F=np.concatenate([Q[:,::-1] if open_<0 else Q,Q[:,::-1]+m]),W=np.array(ww+ww)),col,.95,.08)
    cloth=stained(CL,None,sd+1)
    if top not in('gown','hazmat','shroud','bare'):round_(1.0,.042,(GE,.8),.010)
    elif top=='bare':round_(1.02,.03,(GE,.7),.008)
    # shirt tails over the belt
    if top in('shirt','hood','open','scrubs','vest'):skirt(1.03,.885 if top!='vest' else .91,.022,cloth,.10 if top!='open' else .5,20,3,.05)
    if top=='vest':
        vm=(torso>.4)&(V[:,2]>1.02+tear*.4)&(V[:,2]<1.50)&(np.abs(V[:,0])<.19)&~((np.abs(V[:,0])<.05+.02*np.sin(V[:,2]*20))&(V[:,1]<0))&(gash(V)+tear<.5);b.add(b.cut(vm,loose+.016+b.folds(V,.008,2),420),(AC,lambda m,n:np.where(nz(m,6,4)>.24,.6,1.)),.85);b.ready()
        for z0 in(1.17,1.36):strap(b,[(.26*math.cos(a),.02+.30*math.sin(a),z0) for a in np.linspace(-math.pi/2+.42,math.pi*1.5-.42,13)],.045,"d9d6a2",.005,2,on=('spine_01','spine_02','spine_03','pelvis'))
    elif top=='suit':
        for s_ in(1,-1):strap(b,[(s_*.07,.02,neck+.015),(s_*.085,-.12,neck-.03),(s_*.075,-.25,neck-.14),(s_*.02,-.25,neck-.27)],.07,(CL,.62),.011,3)
        strap(b,[(.004,-.3,neck-.03),(0,-.3,neck-.14),(.012,-.3,neck-.30)],.05,(AC,1.),.012,3);skirt(.99,.80,.05,cloth,.25,18,3,.04)
    elif top=='coat':
        skirt(1.0,.50,.12,cloth,.30)
        for s_ in(1,-1):strap(b,[(s_*.07,.0,neck+.02),(s_*.09,-.12,neck-.02),(s_*.08,-.25,neck-.13),(s_*.03,-.25,neck-.27)],.07,(CL,.72),.012,3)
        p,n,w=front(-.10,1.30);b.solid(box((.08,.012,.08),.1),w,(CL,.75),.9,M=facing(p,n,out=.004));b.solid(box((.012,.014,.07),.2),w,"3a5f9c",.6,M=facing(p,n,out=.012)@Matrix.Translation((.01,0,.03)))
    elif top=='gown':
        skirt(1.02,.52,.07,cloth);p,n,w=front(.10,1.32);b.solid(box((.06,.010,.05),.1),w,"e8e2cf",.8,M=facing(p,n,out=.004))
    elif top=='shroud':
        skirt(1.02,.36,.14,cloth,0.,24,6,.13);round_(1.03,.035,"8a7550",.014,tilt=.02)
        bm=tube([(0,J['neck_01'][1]+.012,neck-.07),(0,J['neck_01'][1]+.012,neck+.03)],[.19,.12],12);b.solid(bm,'spine_03',(CL,.72),.95)
    elif top=='scrubs':
        for s_ in(1,-1):strap(b,[(s_*.07,-.03,neck+.0),(s_*.045,-.2,neck-.06),(0,-.25,neck-.12)],.028,(CL,.7),.008,3)
        p,n,w=front(.085,1.28);b.solid(box((.055,.010,.075),.1),w,"efeadc",.7,M=facing(p,n,out=.004));strap(b,[(-.06,-.02,neck+.02),(-.07,-.25,neck-.12),(-.02,-.25,neck-.22)],.016,"26282c",.012,3)
    elif top=='bib':
        bm_=(V[:,1]<.0)&(np.abs(V[:,0])<.115)&(V[:,2]>1.0)&(V[:,2]<1.36+tear*.2)&(torso>.4);b.add(b.cut(bm_,loose+.016,200,smooth=4),stained(PA,None,sd+4,.05),.9,.07);b.ready()
        for s_ in(1,-1):
            strap(b,[(s_*.095,-.3,1.34),(s_*.11,-.10,1.52),(s_*.10,.10,1.53),(s_*.03,.3,1.30),(s_*.05,.3,1.04)],.036,(PA,.8),.010,4);p,n,w=front(s_*.095,1.33);b.solid(box((.028,.012,.028),.3),w,"c9a44c",.4,M=facing(p,n,out=.010))
        p,n,w=front(0,1.24);b.solid(box((.12,.012,.09),.1),w,(PA,.7),.9,M=facing(p,n,out=.004))
    elif top=='webbing':
        vm=(torso>.45)&(V[:,2]>1.06)&(V[:,2]<neck-.05)&(np.abs(V[:,0])<.20)&(gash(V)+tear<.6);b.add(b.cut(vm,loose+.020,460,smooth=3),(GE,lambda m,n:.86+.16*(nz(m,20)>.2)),.85);b.ready()
        for i in(-1,0,1):
            p,n,w=front(i*.095,1.15);b.solid(box((.082,.05,.115),.14,(1.02,1.08)),w,(GE,1.2),.9,M=facing(p,n,out=.02)@Matrix.Rotation(.12*i,4,'Y'));b.solid(box((.088,.056,.038),.16),w,(GE,.7),.9,M=facing(p,n,out=.022)@Matrix.Translation((0,0,.045)))
        for s_ in(1,-1):strap(b,[(s_*.10,.24,1.28),(s_*.12,.12,1.54),(s_*.125,-.06,1.54),(s_*.115,-.25,1.38)],.05,(GE,.72),.012,4)
    elif top=='police':
        for s_ in(1,-1):
            p,n,w=front(s_*.09,1.33);b.solid(box((.085,.014,.075),.14),w,(CL,.8),.9,M=facing(p,n,out=.004));strap(b,[(s_*.07,-.01,neck+.012),(s_*.06,-.13,neck-.02),(s_*.03,-.25,neck-.06)],.036,(CL,1.2),.010,3)
            p,n,w=b.surface((s_*.8,.02,.99),(-s_,0,0));b.solid(box((.06,.05,.13),.15),w,(GE,1.),.8,M=facing(p,n,out=.024)@Matrix.Translation((0,0,-.05)))
        p,n,w=front(-.09,1.37);b.solid(box((.05,.014,.06),.3,(.5,1)),w,(AC,1.3),.35,M=facing(p,n,out=.010));strap(b,[(.0,-.3,neck-.04),(0,-.3,neck-.16),(0,-.3,neck-.3)],.034,(PA,.8),.010,3)
    elif top=='jump':
        strap(b,[(0,-.3,neck-.05),(0,-.3,1.14),(0,-.3,.98)],.022,(CL,.55),.009,5);p,n,w=front(.09,1.33);b.solid(box((.09,.010,.045),.1),w,"e9e4d4",.8,M=facing(p,n,out=.004))
        for i in range(3):b.solid(box((.012,.012,.026),.1),w,"2a2724",.8,M=facing(p,n,out=.009)@Matrix.Translation((-.026+.026*i,0,0)))
    elif top=='hazmat':
        for z in(1.08,1.36):round_(z,.034,(CL,.52),.008)
        strap(b,[(0,-.4,neck-.03),(0,-.4,.96)],.03,"2d2c2a",.010,6)
        for s_ in(1,-1):strap(b,[(s_*.10,.3,1.12),(s_*.12,.14,1.52),(s_*.12,-.1,1.52),(s_*.11,-.3,1.14)],.035,"2d2c2a",.010,4)
        b.solid(tube([(0,.21,1.10),(0,.215,1.40),(0,.215,1.44)],[.075,.075,.03],9),'spine_02',(AC,1.),.5)
    elif top=='hood' and not hat:
        bm=bmesh.new();bmesh.ops.create_uvsphere(bm,u_segments=12,v_segments=7,radius=1);b.solid(bm,'spine_03',(CL,.8),.95,M=Matrix.Translation((0,J['neck_01'][1]+.075,neck-.005))@Matrix.Rotation(.5,4,'X')@Matrix.Diagonal((.14,.08,.07,1)))
    if K['stump']:b.solid(tube([(.05,.20,1.10),(.02,.16,1.30),(-.05,.20,1.62)],[.022,.024,.022],6),'spine_03',"8a6a48",.9)
    # ---- hair and hats
    if K['hair']:
        bpy.ops.import_scene.gltf(filepath=H+"/../dl/base/Universal Base Characters[Standard]/Hairstyles/Origin at 0/glTF (Godot)/"+(K['hair'] if K['hair']!='Hair_Buzzed' or not fem else 'Hair_BuzzedFemale')+".gltf")
        o=[o for o in bpy.context.selected_objects if o.type=='MESH'][0];h=b.take(o,0);hv=h['V']
        if hv[:,2].max()<1.:hv=hv+J['Head']
        hv=J['Head']+(hv-J['Head'])*slim.get('Head',1);w=np.zeros((len(hv),len(KEEP)));w[:,ID['Head']]=1;lo=np.clip((J['Head'][2]-hv[:,2])/.12,0,1);w[:,ID['spine_03']]=lo*.6;w[:,ID['Head']]-=lo*.6
        mid=hv[h['F']].mean(1);keep=~((mid[:,1]<ey+.055)&(np.abs(mid[:,0])<.075)&(mid[:,2]<ez+.050)&(mid[:,2]>ez-.35));h['F']=h['F'][keep]
        b.add(b.thin(hv,h['F'],w,300),lambda m,n:lin(K['hairc'])*(1+.5*(nz(m,26)>.1))[:,None],.8,.12)
    hd=V[W('Head')>.7];t=hd[:,2].max();up=hd[hd[:,2]>ez];cy=(up[:,1].min()+up[:,1].max())/2;rx=np.abs(up[:,0]).max();ry=np.ptp(up[:,1])/2
    def dome(z,grow,col,low_=-.012,rough=.7,height=None,tilt=0.):
        R=(rx+grow,ry+grow,(height or t-z)+grow);bm=bmesh.new();bmesh.ops.create_uvsphere(bm,u_segments=12,v_segments=8,radius=1)
        for v in bm.verts:v.co=Vector((v.co.x*R[0],v.co.y*R[1],v.co.z*R[2]))
        bmesh.ops.delete(bm,geom=[f for f in bm.faces if f.calc_center_median().z<low_],context='FACES');b.solid(bm,'Head',col,rough,.06,M=Matrix.Translation((0,cy,z))@Matrix.Rotation(tilt,4,'X'));return R
    def disc(z,r0,r1,th,col,y=0.,rough=.8,tilt=0.):
        b.solid(tube([(0,0,0),(0,0,th)],[1,1],16),'Head',col,rough,M=Matrix.Translation((0,cy+y,z))@Matrix.Rotation(tilt,4,'X')@Matrix.Diagonal((r0,r1,1,1)))
    worn=lambda slot:(slot,lambda m,n:np.where(nz(m,20)>.25,.6,1.))
    if hat=='hard':
        R=dome(ez+.028,.014,worn(AC));b.solid(box((.15,.10,.016),.2,(.9,.9)),'Head',(AC,.9),.7,M=Matrix.Translation((0,cy-R[1]-.026,ez+.032))@Matrix.Rotation(-.22,4,'X'))
    elif hat in('hood','surgeon','bandage','mask'):
        face=(V[:,1]<ey+.06)&(np.abs(V[:,0])<(.075 if hat=='hood' else .2))&(V[:,2]<ez+(.065 if hat!='bandage' else .035))
        if hat=='surgeon':
            b.add(b.cut((head>.6)&(V[:,2]>ez+.035),.014,220),(CL,lambda m,n:np.where(nz(m,20)>.25,.7,.9)),.9);b.add(b.cut((head>.6)&(V[:,2]<ez-.030)&(V[:,2]>ez-.125)&(V[:,1]<ey+.075),.016,130,smooth=4),lambda m,n:np.where((nz(m,22,4)>-.05)[:,None],lin("dfe5e2"),BL),.9)
        elif hat=='bandage':b.add(b.cut((head>.6)&(V[:,2]>ez+.018+.03*np.sin(V[:,0]*14)),.010,240),lambda m,n:np.where((nz(m,14,4)>.22)[:,None],BL,lin("d9d0b8")*(.8+.25*((m[:,2]*38+m[:,0]*6)%1>.3))[:,None]),.95)
        elif hat=='hood':
            face=face&(V[:,2]>neck+.06);b.add(b.cut((head>.45)&~face&(V[:,2]>neck-.0),.026+.03*np.clip((V[:,1]-.02)/.1,0,1)+.014*np.clip((V[:,2]-ez-.06)/.06,0,1),420,smooth=5),(CL,lambda m,n:np.where(nz(m,9,sd)>.2,.72,.95)),.95)
        else:
            b.add(b.cut((head>.45)&(V[:,2]>neck-.02),.030,460,smooth=6),(CL,lambda m,n:np.where(nz(m,9,sd)>.2,.78,1.)),.8);b.ready();p,n,w=b.surface((0,-.8,ez+.005),(0,1,0));b.solid(box((.15,.03,.085),.3),'Head',"1c2426",.2,M=facing(p,n,out=.004));b.solid(box((.165,.022,.10),.3),'Head',(GE,.6),.6,M=facing(p,n,out=-.002))
            p,n,w=b.surface((0,-.8,ez-.085),(0,1,0));b.solid(tube([(0,0,0),(0,-.05,-.012)],[.036,.032],9),'Head',(GE,.9),.5,M=Matrix.Translation(p.tolist()))
            for x in(-.035,.04):b.solid(box((.014,.012,.012),.3),'Head',"ffb83c",.02,0,M=Matrix.Translation((x,b.surface((x,-.8,ez+.005),(0,1,0))[0][1]-.012,ez+.006)))
    elif hat=='helmet':dome(ez+.030,.026,worn(GE),-.02);disc(ez+.014,rx+.036,ry+.044,.014,(GE,.7));strap(b,[(-rx,cy,ez),(-rx*.75,cy-.03,ez-.09),(0,cy-.05,ez-.135),(rx*.75,cy-.03,ez-.09),(rx,cy,ez)],.014,"2c2622",.006,3,on=('Head','neck_01'))
    elif hat=='peaked':
        R=dome(ez+.030,.010,(PA,.9),-.012,height=.05);disc(t-.012,rx+.050,ry+.046,.026,(PA,1.),-.006,tilt=.10);disc(ez+.030,rx+.013,ry+.013,.024,"1c1a1a",0.,.4);b.solid(box((.15,.075,.010),.2,(.9,.9)),'Head',"1c1a1a",.3,M=Matrix.Translation((0,cy-R[1]-.02,ez+.030))@Matrix.Rotation(.30,4,'X'));b.solid(box((.03,.012,.034),.3),'Head',(AC,1.3),.35,M=Matrix.Translation((0,cy-R[1]-.018,ez+.062)))
    elif hat=='straw':
        dome(ez+.035,.012,lambda m,n:np.where((nz(m,24)>.2)[:,None],lin("a8854a"),lin("c9a860")),-.012);disc(ez+.030,rx+.125,ry+.12,.012,lambda m,n:np.where((nz(m,24)>.15)[:,None],lin("a8854a"),lin("c9a860")),0.,.9,.07);disc(ez+.040,rx+.018,ry+.018,.022,(AC,.8))
    elif hat=='rim':b.add(b.cut((head>.6)&(V[:,2]>ez-.01)&(V[:,2]<ez+.045)&(V[:,1]>cy-.02),.007,110),K['hairc'],.9,.15)
    elif hat=='mohawk':
        for i in range(8):
            a=-.55+i*.34;p=Vector((0,cy-math.cos(a+.5)*0+(-math.cos(a+.45))*(ry+.0)*1.,0));an=math.pi*(.18+.075*i);p=Vector((0,cy-math.cos(an)*ry,ez+.02+math.sin(an)*(t-ez-.02)));d=Vector((0,-math.cos(an),math.sin(an)));bm=bmesh.new();bmesh.ops.create_cone(bm,segments=5,radius1=.026,radius2=.005,depth=.085);b.solid(bm,'Head',K['hairc'],.8,.15,M=Matrix.Translation(p+d*.03)@d.to_track_quat('Z','X').to_matrix().to_4x4())
    if not full and hat!='surgeon':
        for x in(-.018,-.006,.007,.019):b.solid(box((.010,.008,.014),0,(.7,1)),'Head',"d9cda6",.5,M=Matrix.Translation((x,ey-.012+abs(x)*.5,ez-.074)))
    if top=='open':
        # what it spits is ripe under the skin
        for x,z,r in((.03,1.505,.022),(-.045,1.49,.026),(.075,1.47,.018),(-.01,1.46,.02),(-.085,1.455,.017)):
            p,n,w=front(x,z);bm=bmesh.new();bmesh.ops.create_icosphere(bm,subdivisions=1,radius=r);b.solid(bm,'neck_01' if z>1.5 else 'spine_03',"b7cf3e",.02 if r>.021 else .4,.05,M=Matrix.Translation(p.tolist()))
    def dirt(m,n,c):
        k=np.clip((.45-m[:,2])/.45,0,1)*(.5+.5*(nz(m,11,3)>-.1));return c*(1-.45*k[:,None])+lin("4d3a28")*(.4*k[:,None])
    finish(b,H+f'/{name}.glb',1.,dirt)

if __name__=='__main__':
    a=sys.argv[sys.argv.index('--')+1:] if '--' in sys.argv else []
    for n in a or KIND:make(n)
