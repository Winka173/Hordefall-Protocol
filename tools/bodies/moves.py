import pack,numpy as np,os
from pack import CLIPS,build,H
W0="Zombie Drunk DragLeftLeg DragRightLeg BentForward Heavyset LimpLeft".split()
keep=[f'{n}_{k}' for n in W0 for k in('FW_f','FR_f','ID_i') if f'{n}_{k}' in CLIPS]+['Rushed_FR_f','Swat_ID_i','Swat_FW_f','Swat_FR_f','Swat_BR_b','Swat_SR_l','Swat_SR_r','Neutral_ID_i']+['U_'+n for n in 'Jog_Fwd_Loop Sprint_Loop Roll Death01 Hit_Chest Hit_Head Hit_Knockback LayToIdle Zombie_Scratch Zombie_Walk_Fwd_Loop Zombie_Idle_Loop Melee_Hook OverhandThrow'.split()]
from rigl import take
NEW={'Mummy_FW_f':'0650','Limp_FW_f':'0648','Stumble_FW_f':'0674','Unsteady_FW_f':'0678','D_Back':'0189','D_Back2':'0183','D_Front':'0184','D_Slow':'0185','D_Gut':'0188','D_Spine':'0180','D_Shock':'0181','M_Scream':'0386'}
for k,v in NEW.items():take(v,k)
keep+=list(NEW)
print([k for k in keep if k not in CLIPS]);keep=[k for k in keep if k in CLIPS]
AH={}
# stance speed and phase of the drawn walks, contact phase of every loop
from pack import RP,KEEP,PAR,RG
off={k:(RG[KEEP[PAR[i]]].T@(RP[k]-RP[KEEP[PAR[i]]])) for i,k in enumerate(KEEP) if PAR[i]>0}
def foot(n,s):
    W,pos,_=CLIPS[n];p=pos.copy()
    for a,b in(('pelvis','thigh_'+s),('thigh_'+s,'calf_'+s),('calf_'+s,'foot_'+s),('foot_'+s,'ball_'+s)):p=p+np.einsum('fab,b->fa',W[a],off[b])
    return p
for n in keep:
    W,pos,sp=CLIPS[n]
    if n in NEW and n.endswith('_f') or 'Loop' in n and 'Idle' not in n:
        v=[]
        for s in 'lr':
            p=foot(n,s);d=np.gradient(p[:,2])*30;low=p[:,1]<p[:,1].min()+.025;v.append(-np.median(d[low]))
        sp=float(np.mean(v));CLIPS[n]=(W,pos,sp);print(n,round(sp,2),'len',len(pos)/30)
    if n.endswith('_f') or 'Loop' in n:
        l,r=foot(n,'l')[:,2]-pos[:,2],foot(n,'r')[:,2]-pos[:,2];AH[n]=round(float(np.argmax(l-r)/len(l)),3)
build(H+'/moves.glb',keep)

import json;m=json.load(open(H+'/moves.json'))
for k in m:m[k]['ahead']=AH.get(k,0.)
json.dump(m,open(H+'/moves.json','w'))
