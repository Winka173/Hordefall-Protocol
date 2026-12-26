# Clips of the owner's RigLibrary (Meshy) on the skeleton of 22 joints.
import pack,numpy as np,glob
from pack import Rig,CLIPS,RP,RG,KEEP,PAR,align
import os
L=os.environ.get('RIG_LIBRARY','E:/RigLibrary')+'/01-Meshy/'
MAPM=dict(pelvis='Hips',spine_01='Spine',spine_02='Chest',spine_03='UpperChest',neck_01='Neck',Head='Head')
for s,S in(('l','Left'),('r','Right')):MAPM.update({'clavicle_'+s:S+'Shoulder','upperarm_'+s:S+'UpperArm','lowerarm_'+s:S+'LowerArm','hand_'+s:S+'Hand','thigh_'+s:S+'UpperLeg','calf_'+s:S+'LowerLeg','foot_'+s:S+'Foot','ball_'+s:S+'Toes'})
CH=[('upperarm','lowerarm'),('lowerarm','hand'),('thigh','calf'),('calf','foot')]
def take(num,out,lo=0,hi=None):
    p=[x for x in glob.glob(L+'*/*.glb') if x.replace('\\','/').split('/')[-1].startswith(num+'-')][0];r=Rig(p);a=[x['name'] for x in r.j['animations']][0]
    g0,p0=r.rest();G,P=r.clip(a);sc=1.;W={};g0,p0=g0[0],p0[0]
    # true scale of the bones: the armature may be in centimetres
    k=np.ones(len(r.par))
    for i in r.order:
        q=r.par[i]
        if q>=0:k[i]=k[q]*r.k[q].mean()
    i1,i2,i3=(r.name[MAPM[x]] for x in('thigh_l','calf_l','foot_l'));leg_=sum(np.linalg.norm(r.t[i])*k[i] for i in(i2,i3))
    rat=pack.leg/leg_;ali={}
    for s in 'lr':
        for x,y in CH:
            d=p0[r.name[MAPM[y+'_'+s]]]-p0[r.name[MAPM[x+'_'+s]]];ali[x+'_'+s]=align(RP[y+'_'+s]-RP[x+'_'+s],d)
        ali['hand_'+s]=ali['lowerarm_'+s]
    for b in KEEP[1:]:
        n=MAPM[b]
        if n not in r.name:continue
        i=r.name[n];W[b]=(G[:,i]@g0[i].T@ali.get(b,np.eye(3))@RG[b])[lo:hi]
    if 'spine_01' not in W:
        # four joints to our five: the lowest one takes half of the bend
        from loops import q_of,m_of
        a_=q_of(W['pelvis']@RG['pelvis'].T);b_=q_of(W['spine_02']@RG['spine_02'].T);b_=b_*np.where((a_*b_).sum(1,keepdims=True)<0,-1,1);c_=a_+b_;W['spine_01']=m_of(c_/np.linalg.norm(c_,axis=1,keepdims=True))@RG['spine_01']
    i=r.name['Hips'];pos=P[lo:hi,i]*rat;h0=p0[i]*rat;pos=pos.copy();pos[:,1]+=RP['pelvis'][1]-h0[1];pos[:,[0,2]]-=pos[0,[0,2]];CLIPS[out]=(W,pos,0.);print(out,a,'frames',len(pos),'hip y',pos[:,1].round(2)[::max(1,len(pos)//6)],'end xz',pos[-1,[0,2]].round(2))
