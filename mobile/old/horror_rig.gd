extends RefCounted
# Bodies of the horrors (100-109) and of the two Alphas made of flesh (44, 45).
# They keep the shared skeleton, so tearing apart, salvage and wreckage work as
# for everyone else. Whatever does not fit it hangs in z.limbs, in the order
# noted at each builder. How they fight is in horrors.gd.
const Rig=preload("res://old/breed_rig.gd")
const Beast=preload("res://old/beast_rig.gd")
const MEAT=Rig.MEAT
const SLICK=Rig.SLICK
const CLOTH=Rig.CLOTH
const STEEL=Rig.STEEL
const TIMBER=Rig.Geo.Paint.TIMBER
enum {TWINS=20,HEAP,WALKER,MATRON,INFANT,BEARER,CROWS,LURKER,CONVICT,WALL,KENNEL,HILL}
const SIZE=[1.16,1.18,1.2,1.24,1.36,1.24,1.2,1.16,1.16,2.2]
const TITAN=[1.9,1.95]
const BONE="d9cda6"
const GUM="6d1f22"
const DARK="231f1f"
const RAW="94342b"
const RAGS=["566159","6b5140","75664c","4c4654","7a4a3c","59606b"]
const SKINS=["b18f80","9c8a7c","a7a08c","8f7b78","b7a08a","998f94"]

# --- shared shapes ----------------------------------------------------------
static func inside(g,at,turn,k,fn):
	var old=g.frame
	g.frame=old*Transform3D(Basis.from_euler(turn)*Basis.from_scale(Vector3.ONE*k),at)
	fn.call()
	g.frame=old

static func skull(g,skin,open=0.,lit="ffd27a",hair=""):
	var deep=Color(skin).darkened(.17)
	g.loft([[-.155-open,.14,.17,.055],[-.105-open*.8,.2,.21,.05],[-.045,.25,.26,.03],[.04,.29,.31,.005],[.12,.29,.31,-.015],[.19,.2,.22,-.03],[.22,.09,.1,-.035]],skin,11)
	g.solid(Vector3(0,.06,.142),Vector3(.25,.045,.07),deep,.7,Vector3(-.2,0,0))
	for s in [-1,1]:
		g.solid(Vector3(.066*s,.013,.14),Vector3(.1,.08,.07),DARK,.8,Vector3(0,.3*s,-.2*s),7)
		if lit:g.solid(Vector3(.066*s,.012,.172),Vector3(.036,.032,.022),lit,.7,Vector3.ZERO,6)
		g.solid(Vector3(.1*s,-.055,.1),Vector3(.07,.06,.1),deep,.6)
		g.solid(Vector3(.148*s,-.005,-.005),Vector3(.035,.09,.07),skin,.6)
	g.solid(Vector3(0,-.035,.167),Vector3(.045,.055,.04),DARK,.3)
	g.solid(Vector3(0,-.11-open*.4,.135),Vector3(.155,.05+open,.09),GUM,.85)
	Rig.fangs(g,Vector3(0,-.085,.115),.062,.068,7,.034+open*.22,-1.)
	Rig.fangs(g,Vector3(0,-.138-open*.85,.112),.055,.064,7,.028+open*.2,1.)
	if hair:
		for i in 13:
			var a=1.1+i*.34
			var p=Vector3(sin(a)*.13,.13+.03*(i%2),-.03+cos(a)*.14)
			g.rod(p,p+Vector3(sin(a)*.07,-.24-.06*(i%3),cos(a)*.06),.04,Color(hair).lightened(.04*(i%3)),.2,5)

static func trunk(g,skin,w=1.):
	g.loft([[-.08,.33*w,.27,0],[.07,.33*w,.26,.01],[.2,.28*w,.22,.02],[.38,.4*w,.3,.015],[.54,.47*w,.3,-.005],[.65,.34*w,.23,-.025],[.75,.17,.18,-.01]],skin,10)
	for s in [-1,1]:
		for j in 4:
			var y=.27+j*.07
			g.rod(Vector3(.21*s*w,y+.03,-.02),Vector3(.15*s*w,y,.145),.02,Color(skin).lightened(.16),.9,5)
			g.rod(Vector3(.15*s*w,y,.145),Vector3(.03*s,y-.025,.17),.019,Color(skin).lightened(.12),.6,5)
		g.rod(Vector3(.02*s,.64,.11),Vector3(.22*s*w,.62,.03),.026,Color(skin).lightened(.1),.8,5)
	for j in 6:g.solid(Vector3(0,.04+j*.115,-.125-.02*sin(j*.9)),Vector3(.065,.07,.07),Color(skin).lightened(.1),.5,Vector3(.2,0,0),6)

# Bare legs with knees, feet and toes. up + down is the height of the hip.
static func bare(z,key,skin,w=1.,up=.44,down=.47,wide=.13):
	for i in 2:
		z.thighs[i].position=Vector3(wide*(i*2-1),up+down,0)
		z.calves[i].position=Vector3(0,-up,0)
		Rig.put(z,z.thighs[i],key+"thigh",SLICK,func(g):
			g.loft([[-up-.02,.15*w,.16*w,.01],[-up*.7,.18*w,.2*w,.0],[-up*.25,.25*w,.27*w,-.01],[.07,.2*w,.22*w,-.01]],skin,9)
			g.solid(Vector3(0,-up,.04*w),Vector3(.13,.13,.13)*w,Color(skin).lightened(.1),.7)
			g.rod(Vector3(.03,-.04,.11*w),Vector3(.0,-up*.8,.075*w),.03*w,Color(skin).darkened(.12),.6,5))
		Rig.put(z,z.calves[i],key+"calf",SLICK,func(g):
			g.loft([[-down+.06,.1*w,.12*w,.0],[-down*.6,.13*w,.16*w,-.02],[-down*.25,.165*w,.19*w,-.03],[.02,.14*w,.16*w,0]],Color(skin).darkened(.05),9)
			g.solid(Vector3(0,-down+.035,.06),Vector3(.14*w,.08,.28),Color(skin).darkened(.1),.75)
			for j in 4:g.solid(Vector3((-.05+.034*j)*w,-down+.02,.21-.012*j),Vector3(.034,.04,.07),skin,.7,Vector3.ZERO,6))

# A whole dead body, trunk along Y. k only bends the limbs another way.
static func corpse(g,k,dressed=true):
	var skin=Color(SKINS[k%6])
	var coat=Color(RAGS[(k*5+1)%6]) if dressed and k%3 else skin
	g.loft([[-.08,.32,.25,0],[.16,.28,.22,.01],[.42,.42,.28,0],[.6,.3,.22,-.01],[.68,.15,.16,0]],coat,8)
	inside(g,Vector3(.02*sin(k),.84,.03),Vector3(.3*sin(k*1.7),.5*cos(k*2.1),.35*sin(k*2.9)),.92,func():
		g.loft([[-.15,.15,.17,.05],[-.05,.24,.25,.03],[.08,.28,.3,0],[.2,.13,.15,-.03]],skin,9)
		for s in [-1,1]:g.solid(Vector3(.065*s,.01,.135),Vector3(.09,.08,.05),DARK,.8,Vector3.ZERO,6)
		g.solid(Vector3(0,-.1,.125),Vector3(.1,.09,.06),GUM,.8,Vector3.ZERO,6))
	for s in [-1,1]:
		var sh=Vector3(.2*s,.54,0)
		var el=sh+Vector3((.17+.05*sin(k+s))*s,-.12+.26*sin(k*1.7+s),.17*cos(k*2.3+s))
		var ha=el+Vector3((.1+.1*cos(k*1.1))*s,-.06+.24*cos(k*1.3+s*2.),.16*sin(k*1.9+s))
		g.rod(sh,el,.062,coat,.8,7)
		g.rod(el,ha,.05,skin,.7,7)
		g.solid(ha,Vector3(.09,.12,.06),skin,.5,Vector3(k,s,0),6)
		var hip=Vector3(.09*s,-.05,0)
		var kn=hip+Vector3((.06+.08*sin(k*2.+s))*s,-.35,.14*sin(k*1.3+s))
		var ft=kn+Vector3(.03*s,-.33,-.12+.14*cos(k*2.+s))
		g.rod(hip,kn,.085,Color(coat).darkened(.2),.72,7)
		g.rod(kn,ft,.058,skin,.7,7)
		g.solid(ft+Vector3(0,-.02,.05),Vector3(.09,.07,.19),skin,.7,Vector3.ZERO,6)

# An arm that sticks out along Y with a clutching hand.
static func grasp(g,skin,length=.62,k=0):
	var e=Vector3(.05*sin(k*2.),length*.5,.04*cos(k))
	var h=Vector3(-.03*sin(k),length,.07)
	g.rod(Vector3(0,-.06,0),e,.062,skin,.8,7)
	g.rod(e,h,.05,Color(skin).lightened(.05),.68,7)
	g.solid(h,Vector3(.1,.11,.055),skin,.9,Vector3(.2,0,0),7)
	for j in 4:
		var r=h+Vector3(-.038+.026*j,.05,0)
		g.rod(r,r+Vector3((j-1.5)*.018,.075,.02),.014,skin,.8,5)
		g.rod(r+Vector3((j-1.5)*.018,.075,.02),r+Vector3((j-1.5)*.02,.11,.075),.012,Color(skin).darkened(.25),.3,5)
	g.rod(h+Vector3(.05,-.01,.01),h+Vector3(.1,.05,.05),.014,skin,.4,5)

# Upper arm, forearm and claws in two nodes. The forearm goes to z.limbs.
static func jointed(z,key,skin,upper,lower,w,claw,home,at):
	for i in 2:
		var s=i*2-1
		z.arms[i].position=at*Vector3(s,1,1)
		Rig.put(z,z.arms[i],key+"upper",SLICK,func(g):
			g.solid(Vector3.ZERO,Vector3(.17,.18,.18)*w,skin,.7)
			g.rod(Vector3.ZERO,Vector3(0,-upper,0),.075*w,skin,.66,8)
			g.rod(Vector3(0,-.03,.045*w),Vector3(0,-upper*.8,.03*w),.026*w,Color(skin).darkened(.16),.6,5)
			g.solid(Vector3(0,-upper,0),Vector3(.12,.12,.12)*w,Color(skin).lightened(.09),.7))
		var fore=Rig.add(z,z.arms[i],key+"fore",SLICK,func(g):
			g.rod(Vector3.ZERO,Vector3(0,-lower,0),.058*w,skin,.6,8)
			g.rod(Vector3(0,-.05,-.03*w),Vector3(0,-lower*.9,-.015*w),.022*w,Color(skin).lightened(.14),.7,5)
			g.solid(Vector3(0,-lower-.03,.01),Vector3(.11,.13,.07)*w,Color(skin).darkened(.06),.8)
			for j in 4:
				var r=Vector3((-.042+.028*j)*w,-lower-.08,.01)
				var m=r+Vector3((j-1.5)*.012,-claw*.5,.035)
				g.rod(r,m,.018*w,skin,.8,5)
				g.rod(m,m+Vector3(0,-claw*.62,-.02),.015*w,DARK,.06,5))
		fore.position=Vector3(0,-upper,0)
		z.limbs.append(fore)

# --- the ten ----------------------------------------------------------------
# limbs: 0 other trunk, 1 its head, 2-3 its arms, 4 seam, 5 third leg, 6 torn side
static func twins(z):
	var key="breed100/"
	var one="b89585"
	var two="9d958c"
	Rig.put(z,z.torso,key+"torso",SLICK,func(g):trunk(g,one,1.06))
	z.head.position=Vector3(-.02,.9,.03)
	Rig.put(z,z.head,key+"head",SLICK,func(g):skull(g,one,.06,"ffd27a"))
	var other=Rig.add(z,z.pivot,key+"other",SLICK,func(g):trunk(g,two,1.06))
	z.limbs.append(other)
	var head=Rig.add(z,other,key+"face",SLICK,func(g):
		skull(g,two,0.,"","2b2422")
		# The second one was sewn shut.
		for s in [-1,1]:
			for j in 3:g.rod(Vector3((.03+.034*j)*s,-.02,.18-.012*j),Vector3((.036+.034*j)*s,.045,.178-.012*j),.007,DARK,.9,4)
		for j in 5:g.rod(Vector3(-.05+.025*j,-.145,.175),Vector3(-.045+.025*j,-.08,.18),.008,DARK,.9,4))
	head.position=Vector3(.02,.9,.03)
	z.limbs.append(head)
	for i in 2:
		var s=i*2-1
		z.arms[i].position=Vector3(.26*s,.58,0)
		Rig.put(z,z.arms[i],key+"arm%d"%i,SLICK,func(g):Rig.arm(g,s,one,one,1.05,.06))
		var arm=Rig.add(z,other,key+"other%d"%i,SLICK,func(g):Rig.arm(g,s,two,two,1.05,.06))
		arm.position=Vector3(.26*s,.58,0)
		z.limbs.append(arm)
	z.limbs.append(Rig.add(z,z.pivot,key+"seam",MEAT,func(g):
		g.loft([[-.16,.7,.27,0],[.0,.66,.3,.01],[.2,.5,.27,.01],[.38,.34,.24,0],[.5,.14,.14,0]],RAW,10)
		for j in 6:
			var y=-.06+.09*j
			var w=.2-.022*j
			g.rod(Vector3(-w,y,.13),Vector3(w,y+.05,.14),.013,DARK,1.,5)
			for d in [-w,w]:g.solid(Vector3(d,y+.025*(1.+signf(d)),.14),Vector3(.035,.035,.03),"c98d78",.6,Vector3.ZERO,6)))
	bare(z,key,Color(one).lerp(Color(two),.5).darkened(.06),1.1,.44,.47,.27)
	var leg=Rig.add(z,z.pivot,key+"third",SLICK,func(g):
		g.loft([[-.86,.1,.12,.0],[-.64,.15,.17,-.03],[-.45,.15,.17,.02],[-.2,.23,.25,0],[.0,.24,.24,0]],"a2867a",9)
		g.solid(Vector3(0,-.88,.06),Vector3(.15,.08,.27),"8d7469",.75))
	leg.position=Vector3(0,.92,-.06)
	z.limbs.append(leg)
	z.limbs.append(Rig.add(z,z.torso,key+"torn",MEAT,func(g):
		g.solid(Vector3(.15,.3,.01),Vector3(.12,.66,.27),"7a211e",.8)
		for j in 5:g.rod(Vector3(.17,.14+.09*j,.03),Vector3(.33+.04*(j%2),.2+.08*j,.08),.022,BONE,.3,5)
		for j in 6:g.rod(Vector3(.19,.04+.09*j,-.04+.02*j),Vector3(.3+.05*(j%3),-.12+.09*j,-.06+.03*j),.03,RAW if j%2 else "b04a3a",.15,5)))

# limbs: 0-5 grasping arms round the edge, 6-9 bodies it has taken in
static func heap(z):
	var key="breed101/"
	Rig.put(z,z.torso,key+"torso",SLICK,func(g):
		g.loft([[-.1,1.1,1.05,0],[.08,1.24,1.2,0],[.3,1.02,.98,-.02],[.52,.64,.62,-.04],[.66,.28,.3,-.04]],"6d3b33",12)
		for k in 7:
			var a=k*TAU/7.+.3
			# Heads outwards and down, legs over the top.
			inside(g,Vector3(sin(a)*.2,.5+.06*(k%2),cos(a)*.2-.03),Vector3(0,a,0),1.,func():
				inside(g,Vector3.ZERO,Vector3(1.95+.12*sin(k*2.),0,.3*sin(k*1.7)),.86,func():corpse(g,k)))
		for k in 5:
			var a=k*1.3
			g.solid(Vector3(sin(a)*.42,.3+.07*sin(k*2.),cos(a)*.42),Vector3(.2,.16,.2),RAW,.6,Vector3(k,0,.4)))
	z.head.position=Vector3(0,.5,.4)
	Rig.put(z,z.head,key+"head",SLICK,func(g):inside(g,Vector3.ZERO,Vector3.ZERO,1.35,func():skull(g,"b79c8a",.09,"ffb03a","30271f")))
	for i in 2:
		var s=i*2-1
		z.arms[i].position=Vector3(.42*s,.32,.36)
		Rig.put(z,z.arms[i],key+"arm%d"%i,SLICK,func(g):Rig.arm(g,s,"9b7f72","ab8d7e",1.25,.08))
		z.thighs[i].visible=false
	for i in 6:
		var n=Rig.add(z,z.torso,key+"grasp%d"%(i%3),SLICK,func(g):grasp(g,SKINS[i%3],.6,i%3))
		var a=[-1.15,1.15,-2.1,2.1,-.35,2.9][i]
		n.position=Vector3(sin(a)*.42,.34 if i<5 else .6,cos(a)*.42)
		z.limbs.append(n)
	for k in 4:
		var n=Rig.add(z,z.torso,key+"more%d"%k,SLICK,func(g):corpse(g,k+8))
		var a=k*TAU/4.+.6
		n.position=Vector3(sin(a)*.2,.66+.07*(k%2),cos(a)*.2)
		n.rotation=Vector3(1.75,a+PI*.5,0)
		n.scale=Vector3.ONE*.84
		z.limbs.append(n)

# limbs: 0-1 forearms, 2 what is left of the shroud
static func walker(z):
	var key="breed102/"
	var skin="c4bdae"
	Rig.put(z,z.torso,key+"torso",SLICK,func(g):
		g.loft([[-.08,.3,.22,0],[.1,.22,.18,.0],[.3,.2,.17,.02],[.52,.34,.26,.02],[.76,.42,.28,-.01],[.9,.3,.21,-.03],[1.02,.13,.14,0]],skin,10)
		for s in [-1,1]:
			for j in 6:
				var y=.4+j*.07
				g.rod(Vector3(.18*s,y+.05,-.04),Vector3(.13*s,y,.13),.017,BONE,.9,5)
				g.rod(Vector3(.13*s,y,.13),Vector3(.02*s,y-.03,.155),.016,BONE,.6,5)
			g.rod(Vector3(.02*s,.88,.08),Vector3(.24*s,.86,.0),.024,BONE,.8,5)
		g.solid(Vector3(0,.22,.05),Vector3(.13,.2,.1),"6e5b57",.7)
		# The spine has come through the skin.
		for j in 10:
			var p=Vector3(0,.0+j*.1,-.1-.03*sin(j*.7))
			g.solid(p,Vector3(.06,.07,.08),BONE,.5,Vector3(.2,0,0),6)
			g.rod(p,p+Vector3(0,.03,-.13),.02,BONE,.06,5))
	z.head.position=Vector3(0,1.12,.05)
	Rig.put(z,z.head,key+"head",SLICK,func(g):
		# No eyes. The face opens from the brow to the chin.
		g.loft([[-.24,.1,.13,.04],[-.16,.18,.21,.03],[-.04,.23,.26,.01],[.1,.25,.29,-.02],[.24,.22,.26,-.05],[.36,.12,.15,-.08],[.4,.05,.06,-.09]],"d3cdbd",11)
		g.solid(Vector3(0,-.02,.115),Vector3(.075,.38,.07),"3a1416",.55)
		for s in [-1,1]:
			g.rod(Vector3(.045*s,-.2,.12),Vector3(.05*s,.17,.13),.022,"8d4a46",.7,5)
			for j in 8:g.rod(Vector3(.042*s,-.17+.045*j,.14),Vector3(-.012*s,-.165+.045*j,.165),.011,BONE,.1,4)
			g.solid(Vector3(.085*s,.075,.105),Vector3(.07,.03,.05),"a59d8e",.6,Vector3(0,.4*s,-.3*s),6))
	jointed(z,key,skin,.72,.78,.92,.3,z.torso,Vector3(.23,.84,0))
	bare(z,key,skin,.8,.78,.8,.11)
	var hem=Rig.add(z,z.torso,key+"shroud",CLOTH,func(g):
		g.loft([[-.02,.34,.27,0],[.07,.32,.25,0],[.12,.26,.21,0]],"3a3633",10)
		for j in 11:
			var a=j*TAU/11.
			if j==4:continue
			var l=.42+.2*sin(j*2.3)
			g.solid(Vector3(sin(a)*.17,-l*.5,cos(a)*.14),Vector3(.13,l,.025),Color("3a3633").lightened(.05*(j%3)),1.3 if j%2 else .4,Vector3(-.12*cos(a),a,.12*sin(a)),5))
	z.limbs.append(hem)

static func grub(g):
	var pale="d8c394"
	Beast.spine(g,[[-.5,.05,.05,.06],[-.42,.16,.15,.1],[-.3,.26,.24,.14],[-.24,.22,.21,.13],[-.12,.32,.3,.17],[-.06,.27,.26,.16],[.06,.33,.32,.18],[.12,.28,.27,.18],[.24,.26,.26,.2]],pale,10)
	inside(g,Vector3(0,.25,.32),Vector3(-.1,0,0),1.05,func():skull(g,"e3cfae",.05,"ff5a38"))
	for s in [-1,1]:
		for j in 3:g.rod(Vector3(.12*s,.1,-.2+.17*j),Vector3(.26*s,.0,-.16+.17*j),.026,"b78f6c",.2,5)
	for j in 3:g.solid(Vector3(.04*sin(j*2.),.3,-.3+.17*j),Vector3(.12,.06,.1),"b2543f",.5)

# limbs: 0 belly, 1 the belly once it has burst, 2 the body of a larva
static func matron(z):
	var key="breed103/"
	var skin="b9a384"
	Rig.put(z,z.torso,key+"torso",SLICK,func(g):
		trunk(g,skin,1.12)
		for s in [-1,1]:
			g.solid(Vector3(.12*s,.4,.17),Vector3(.2,.22,.17),Color(skin).lightened(.04),.6,Vector3(.5,0,0))
			g.solid(Vector3(.17*s,-.05,-.03),Vector3(.26,.3,.34),Color(skin).darkened(.06),.75)
		Beast.bristles(g,range(5).map(func(i):return Vector3(0,.15+.12*i,-.14)),DARK,.1,-.08))
	z.head.position=Vector3(0,.88,.02)
	Rig.put(z,z.head,key+"head",SLICK,func(g):skull(g,Color(skin).lightened(.06),.08,"f6f0c0","4b3a2c"))
	for i in 2:
		var s=i*2-1
		z.arms[i].position=Vector3(.27*s,.58,.02)
		Rig.put(z,z.arms[i],key+"arm%d"%i,SLICK,func(g):Rig.arm(g,s,skin,skin,1.,.04))
	bare(z,key,skin,1.35,.4,.42,.23)
	z.limbs.append(Rig.add(z,z.torso,key+"belly",SLICK,func(g):
		Beast.spine(g,[[-.26,.5,.5,.03],[-.08,.86,.84,.0],[.14,.98,.96,-.03],[.34,.84,.82,-.05],[.5,.48,.46,-.05],[.56,.16,.16,-.05]],"cfae74",13)
		# Veins, and what moves under the skin.
		for j in 7:
			var a=j*TAU/7.+.2
			var last=Vector3(cos(a)*.36,sin(a)*.35-.03,.3)
			for d in 3:
				var next=Vector3(cos(a+.14*d)*(.3-.09*d),sin(a+.14*d)*(.3-.09*d)-.04,.43+.05*d)
				g.rod(last,next,.026-.005*d,"8d3f3c",.8,5)
				last=next
		for j in 5:
			var a=j*TAU/5.+.6
			inside(g,Vector3(cos(a)*.27,sin(a)*.26-.03,.42),Vector3(-sin(a)*.6,cos(a)*.6,a),.62,func():
				g.solid(Vector3.ZERO,Vector3(.24,.3,.16),"a8743f",.6)
				for s in [-1,1]:g.solid(Vector3(.06*s,.04,.07),Vector3(.07,.06,.04),"3d2415",.7,Vector3.ZERO,6)
				g.solid(Vector3(0,-.07,.07),Vector3(.09,.05,.04),"3d2415",.7,Vector3.ZERO,6))
		g.solid(Vector3(0,-.05,.57),Vector3(.09,.09,.05),"8a5a3a",.5)))
	z.limbs[0].position=Vector3(0,.08,.2)
	z.limbs.append(Rig.add(z,z.torso,key+"burst",MEAT,func(g):
		g.solid(Vector3(0,.0,.02),Vector3(.5,.52,.3),"5f1a1b",.8)
		for j in 9:
			var a=j*TAU/9.
			g.solid(Vector3(cos(a)*.27,sin(a)*.27,.14),Vector3(.17,.26,.04),"b58a55",.2,Vector3(.3,0,a-PI*.5),5)
		for j in 4:g.rod(Vector3(-.1+.07*j,-.1,.12),Vector3(-.13+.09*j,-.52-.08*(j%2),.2),.045,"a5453c" if j%2 else "8e2f2d",.4,6)))
	z.limbs[1].position=Vector3(0,.08,.12)
	z.limbs.append(Rig.add(z,z.pivot,key+"larva",SLICK,func(g):grub(g)))

# limbs: 0 jaw, 1 cord, 2-3 forearms
static func infant(z):
	var key="breed104/"
	var skin="a8463a"
	var pale="d59a80"
	Rig.put(z,z.torso,key+"torso",MEAT,func(g):
		Beast.spine(g,[[-.5,.34,.34,-.02],[-.36,.56,.54,-.02],[-.12,.58,.56,-.03],[.12,.5,.48,.0],[.3,.46,.42,.03],[.42,.26,.26,.06]],skin,11)
		# Bare muscle and tendon.
		for s in [-1,1]:
			for j in 5:g.rod(Vector3(.04*s,.24,-.34+.15*j),Vector3(.25*s,.02,-.28+.14*j),.045,pale if j%2 else "8a2f29",.6,6)
			g.solid(Vector3(.18*s,.02,-.4),Vector3(.26,.36,.3),"b6574a",.7)
		for j in 7:g.solid(Vector3(0,.25-.004*j*j,-.4+.12*j),Vector3(.06,.07,.07),BONE,.5,Vector3.ZERO,6)
		# A hospital wrap that never came off.
		Beast.spine(g,[[-.32,.6,.58,-.02],[-.22,.61,.59,-.02]],"c9c0a8",11)
		Beast.flap(g,Vector3(.28,-.12,-.27),.14,.26,"b7ad94",Vector3(0,1.3,.2)))
	z.head.position=Vector3(0,.2,.5)
	Rig.put(z,z.head,key+"head",MEAT,func(g):
		g.loft([[-.2,.34,.36,.04],[-.08,.54,.56,.02],[.1,.7,.74,-.04],[.28,.72,.76,-.09],[.44,.54,.58,-.13],[.53,.26,.28,-.15]],"b7574a",13)
		# The skull has not closed.
		g.solid(Vector3(.03,.5,-.12),Vector3(.24,.1,.3),"6d1f22",.7)
		g.solid(Vector3(.03,.53,-.12),Vector3(.16,.08,.21),"e08a86",.6)
		for j in 6:
			var a=j*TAU/6.+.3
			g.rod(Vector3(sin(a)*.12,.5,-.12+cos(a)*.14),Vector3(sin(a)*.34,.22+.05*(j%2),-.08+cos(a)*.35),.026,"7a2422",.5,5)
		for s in [-1,1]:
			g.solid(Vector3(.17*s,.05,.27),Vector3(.2,.2,.12),DARK,.8,Vector3(-.1,.35*s,0),9)
			g.solid(Vector3(.165*s,.05,.31),Vector3(.12,.12,.08),"0f0d10",.7,Vector3(-.1,.35*s,0),8)
			g.solid(Vector3(.14*s,.085,.355),Vector3(.036,.036,.02),"ffe9b0",.7,Vector3.ZERO,6)
			g.solid(Vector3(.23*s,-.09,.18),Vector3(.18,.17,.2),"c86a58",.6)
			g.solid(Vector3(.35*s,.04,-.04),Vector3(.06,.17,.13),"b7574a",.5)
		g.solid(Vector3(0,-.05,.34),Vector3(.09,.07,.06),"8a2f29",.6)
		g.solid(Vector3(0,-.13,.27),Vector3(.32,.1,.16),GUM,.9)
		for j in 4:g.solid(Vector3(-.075+.05*j,-.16,.335),Vector3(.034,.05,.025),"e9dfc4",.7,Vector3.ZERO,6))
	z.limbs.append(Rig.add(z,z.head,key+"jaw",MEAT,func(g):
		Beast.spine(g,[[-.08,.36,.12,-.02],[.14,.36,.13,-.03],[.26,.2,.1,-.02]],"a8463a",9)
		Beast.spine(g,[[.0,.26,.03,.045],[.22,.17,.03,.03]],GUM,8)
		g.solid(Vector3(0,.05,.12),Vector3(.13,.05,.2),"c65a5a",.7)
		for s in [-1,1]:g.solid(Vector3(.05*s,.055,.23),Vector3(.035,.05,.025),"e9dfc4",.7,Vector3.ZERO,6)))
	z.limbs[0].position=Vector3(0,-.18,.08)
	z.limbs.append(Rig.add(z,z.torso,key+"cord",SLICK,func(g):
		var p=Vector3.ZERO
		for j in 9:
			var q=p+Vector3(.05*sin(j*1.3),-.09 if j<3 else .0,-.12)
			g.rod(p,q,.045-.002*j,"b7768a" if j%2 else "8d5a78",.95,7)
			p=q))
	z.limbs[1].position=Vector3(0,-.24,-.2)
	for i in 2:
		var s=i*2-1
		z.arms[i].position=Vector3(.23*s,-.06,.28)
		Rig.put(z,z.arms[i],key+"arm",MEAT,func(g):
			g.solid(Vector3.ZERO,Vector3(.22,.24,.24),skin,.7)
			g.rod(Vector3.ZERO,Vector3(0,-.28,0),.105,"b6574a",.8,8)
			g.rod(Vector3(0,0,.07),Vector3(0,-.25,.05),.03,pale,.7,5))
		var fore=Rig.add(z,z.arms[i],key+"fore",MEAT,func(g):
			g.rod(Vector3.ZERO,Vector3(0,-.22,.0),.09,skin,.78,8)
			g.solid(Vector3(0,-.25,.04),Vector3(.15,.09,.2),"c86a58",.8)
			for j in 4:g.rod(Vector3(-.05+.034*j,-.25,.12),Vector3(-.06+.04*j,-.275,.21),.022,pale,.6,5)
			if i==0:g.rod(Vector3(0,-.17,0),Vector3(0,-.13,0),.1,"d7d0b8",1.,9))
		fore.position=Vector3(0,-.28,0)
		z.limbs.append(fore)
		z.thighs[i].position=Vector3(.2*s,.46,-.42)
		z.calves[i].position=Vector3(0,-.26,0)
		Rig.put(z,z.thighs[i],key+"thigh",MEAT,func(g):
			g.solid(Vector3(0,-.02,0),Vector3(.26,.28,.3),"b6574a",.7)
			g.rod(Vector3.ZERO,Vector3(0,-.27,0),.13,skin,.75,8)
			g.rod(Vector3(0,0,.09),Vector3(0,-.24,.06),.035,pale,.7,5))
		Rig.put(z,z.calves[i],key+"calf",MEAT,func(g):
			g.rod(Vector3.ZERO,Vector3(0,-.24,0),.1,skin,.72,8)
			g.solid(Vector3(0,-.26,.05),Vector3(.13,.09,.24),"c86a58",.75)
			for j in 4:g.solid(Vector3(-.045+.03*j,-.27,.18),Vector3(.034,.045,.06),pale,.6,Vector3.ZERO,6))

# limbs: 0 the post. It swings about the shoulders, its long end drags behind.
static func bearer(z):
	var key="breed105/"
	var skin="7f6450"
	Rig.put(z,z.torso,key+"torso",SLICK,func(g):
		trunk(g,skin,1.)
		g.solid(Vector3(.09,.28,.12),Vector3(.13,.2,.1),"4d1b19",.7)
		for j in 3:g.solid(Vector3(0,.02+.05*j,0),Vector3(.37,.03,.3),"2f2b27",.98,Vector3(.05*sin(j*2.),0,.06*(j-1))))
	z.head.position=Vector3(0,.84,.1)
	Rig.put(z,z.head,key+"head",SLICK,func(g):
		skull(g,"9a8268",.05,"ffb45a","2c221c")
		# Barbed wire round the brow.
		for j in 12:
			var a=j*TAU/12.
			var b=a+TAU/12.
			g.rod(Vector3(sin(a)*.17,.1+.02*(j%2),cos(a)*.175-.01),Vector3(sin(b)*.17,.1+.02*((j+1)%2),cos(b)*.175-.01),.01,"8a8378",1.,4)
			g.rod(Vector3(sin(a)*.16,.1,cos(a)*.165),Vector3(sin(a)*.225,.14-.05*(j%2),cos(a)*.23),.009,"a39b8d",.1,4))
	for i in 2:
		var s=i*2-1
		z.arms[i].position=Vector3(.2*s,.6,-.02)
		Rig.put(z,z.arms[i],key+"arm%d"%i,SLICK,func(g):
			# Stretched along the crossarm and nailed there.
			var e=Vector3(.36*s,.05,-.02)
			var h=Vector3(.7*s,.08,-.05)
			g.solid(Vector3.ZERO,Vector3(.19,.18,.19),skin,.7)
			g.rod(Vector3.ZERO,e,.07,skin,.72,8)
			g.rod(e,h,.055,Color(skin).lightened(.06),.66,8)
			g.solid(h+Vector3(.05*s,0,.01),Vector3(.13,.06,.1),skin,.8)
			for j in 4:g.rod(h+Vector3(.1*s,-.01,-.03+.025*j),h+Vector3(.17*s,-.07,-.03+.03*j),.014,skin,.5,5)
			g.rod(h+Vector3(.03*s,-.05,.09),h+Vector3(.03*s,.03,-.06),.017,"8d8a82",.8,5)
			g.solid(h+Vector3(.03*s,-.055,.1),Vector3(.05,.05,.03),"6a645c",.8)
			for j in 3:g.rod(h+Vector3(0,-.05,.05),h+Vector3((-.02+.02*j)*s,-.24-.07*j,.05),.01,"7d1c18",.3,4))
	bare(z,key,skin,.95)
	z.limbs.append(Rig.add(z,z.pivot,key+"post",TIMBER,func(g):
		g.rod(Vector3(0,-.34,0),Vector3(0,2.9,0),.13,"6b5138",.8,9)
		for j in 5:g.rod(Vector3(.09*sin(j*2.),-.2+.6*j,.09*cos(j*2.)),Vector3(.1*sin(j*2.),.3+.6*j,.1*cos(j*2.)),.02,"4a3727",.8,4)
		g.box(Vector3(0,.0,.1),Vector3(2.05,.13,.12),"76593b")
		g.box(Vector3(0,.42,.1),Vector3(1.25,.11,.11),"6b5138")
		for s in [-1,1]:
			g.rod(Vector3(.08*s,-.02,.1),Vector3(.42*s,.42,.1),.03,"6d6a62",1.,5)
			for x in [.55,.92]:
				g.rod(Vector3(x*s,.06,.1),Vector3(x*s,.19,.1),.05,"a9b7ad",.6,7)
				g.rod(Vector3(x*s,.19,.1),Vector3(x*s,.23,.1),.03,"5d625e",.9,6)
			# Torn cable.
			var p=Vector3(.92*s,.2,.1)
			for j in 6:
				var q=p+Vector3((.04+.03*sin(j*2.))*s,.17,-.03+.05*sin(j*1.7))
				g.rod(p,q,.016,"26241f",1.,4)
				p=q
		g.rod(Vector3(0,1.02,.17),Vector3(0,1.46,.17),.15,"6e7672",.94,10)
		for y in [1.05,1.42]:g.rod(Vector3(0,y,.17),Vector3(0,y+.03,.17),.16,"4c5250",1.,10)
		for j in 4:g.rod(Vector3(0,-.12+.07*j,0),Vector3(0,-.08+.07*j,0),.15,"8d7a54",1.,8)
		# The end is chewed to splinters and dark with use.
		for j in 7:
			var a=j*TAU/7.
			g.rod(Vector3(sin(a)*.07,2.8,cos(a)*.07),Vector3(sin(a)*.1,3.02+.08*(j%3),cos(a)*.1),.035,"4a2a20" if j%2 else "7a5a3c",.08,4)
		g.rod(Vector3(0,2.45,0),Vector3(0,2.84,0),.115,"4b1f1a",.97,9)))

static func crow(g,k=1.):
	var ink="20222b"
	Beast.spine(g,[[-.2,.02,.02,.0],[-.12,.09,.08,.0],[.02,.13,.13,.0],[.12,.09,.1,.03],[.18,.09,.09,.05],[.23,.04,.04,.045]],ink,7)
	g.rod(Vector3(0,.045,.21),Vector3(0,.02,.32),.024,"6a6355",.1,5)
	for s in [-1,1]:
		g.solid(Vector3(.035*s,.065,.185),Vector3(.022,.022,.022),"ff5a38",.7,Vector3.ZERO,5)
		var a=Vector3(.04*s,.03,.08)
		var b=Vector3(.24*s*k,.12,.1)
		var c=Vector3(.46*s*k,.05,-.04)
		var d=Vector3(.2*s*k,.05,-.12)
		var e=Vector3(.03*s,.0,-.1)
		for t in [[a,b,d],[b,c,d],[a,d,e]]:
			g.tri(t[0],t[1],t[2],Color(ink).lightened(.05))
			g.tri(t[0],t[2],t[1],Color(ink))
		for j in 3:
			var f=c.lerp(d,j*.4)
			g.rod(f,f+Vector3(.06*s,-.01,-.09),.016,"2c2f3c",.1,4)
	g.solid(Vector3(0,-.005,-.25),Vector3(.1,.02,.16),ink,1.,Vector3(-.1,0,0),5)

# limbs: 0-13 loose crows. The coat only stands while the flock is together.
static func crows(z):
	var key="breed106/"
	var coat="40352c"
	Rig.put(z,z.torso,key+"coat",CLOTH,func(g):
		g.loft([[-.66,.62,.52,-.02],[-.4,.52,.44,0],[-.05,.42,.34,0],[.12,.38,.3,0],[.36,.5,.36,0],[.56,.58,.34,-.01],[.67,.36,.28,-.03]],coat,11)
		for j in 12:
			var a=j*TAU/12.
			var l=.24+.16*absf(sin(j*2.1))
			g.solid(Vector3(sin(a)*.29,-.68-l*.3,cos(a)*.24),Vector3(.16,l,.03),Color(coat).darkened(.12*(j%3)),.3,Vector3(-.2*cos(a),a,.2*sin(a)),5)
		# Open at the chest: nothing but wings in there.
		g.solid(Vector3(0,.28,.15),Vector3(.2,.62,.09),"14151b",.7)
		for j in 9:
			var s=-1 if j%2 else 1
			g.solid(Vector3(.05*s,.0+.07*j,.2),Vector3(.13,.17,.03),Color("262934").lightened(.05*(j%3)),.1,Vector3(.5,.3*s,.5*s),4)
		for s in [-1,1]:
			g.solid(Vector3(.15*s,.5,.13),Vector3(.13,.32,.05),Color(coat).lightened(.08),.5,Vector3(.1,0,-.35*s),5)
			for j in 5:g.solid(Vector3((.2+.05*j)*s,.66-.03*j,-.03),Vector3(.15,.24,.03),Color("262934").lightened(.04*(j%2)),.1,Vector3(-.5,.4*s,-(.9+.15*j)*s),4)
		for j in 3:g.solid(Vector3(.07,.1-.16*j,.215),Vector3(.035,.035,.02),"8a7350",.7,Vector3.ZERO,6))
	z.head.position=Vector3(0,.82,.05)
	Rig.put(z,z.head,key+"head",SLICK,func(g):
		# One great crow skull carries the hat.
		g.loft([[-.13,.16,.19,.03],[-.02,.27,.3,.02],[.09,.29,.32,-.01],[.17,.2,.22,-.03]],"d0c8b0",10)
		g.rod(Vector3(0,-.01,.13),Vector3(0,-.07,.42),.085,"b9ae92",.45,7)
		g.rod(Vector3(0,-.07,.42),Vector3(0,-.16,.5),.036,"8f846c",.05,6)
		g.rod(Vector3(0,-.09,.12),Vector3(0,-.14,.36),.05,"a0957a",.2,6)
		for s in [-1,1]:
			g.solid(Vector3(.1*s,.03,.12),Vector3(.11,.12,.08),"14151b",.8,Vector3(0,.7*s,0),8)
			g.solid(Vector3(.115*s,.03,.15),Vector3(.045,.045,.03),"ff4a2c",.7,Vector3(0,.7*s,0),6)
		g.solid(Vector3(0,.17,-.02),Vector3(.56,.03,.56),"2c2520",.96,Vector3(.08,0,.06),11)
		g.solid(Vector3(0,.27,-.03),Vector3(.32,.2,.32),"332b25",.8,Vector3(.08,0,.1),10)
		g.solid(Vector3(0,.2,-.02),Vector3(.335,.05,.335),"6d2a25",.97,Vector3(.08,0,.06),10)
		for j in 5:g.solid(Vector3(-.12+.06*j,-.12,-.09),Vector3(.1,.24,.03),"262934",.1,Vector3(-2.7,0,.2*(j-2)),4))
	for i in 2:
		var s=i*2-1
		z.arms[i].position=Vector3(.28*s,.56,0)
		Rig.put(z,z.arms[i],key+"arm",CLOTH,func(g):
			g.loft([[-.52,.2,.2,.1],[-.34,.18,.18,.04],[-.1,.2,.2,0],[.07,.17,.17,0]],coat,8)
			# A crow for a hand and feathers for a cuff.
			for j in 7:
				var a=j*TAU/7.
				g.solid(Vector3(sin(a)*.09,-.6,.12+cos(a)*.09),Vector3(.09,.26,.03),"262934",.1,Vector3(PI-.25*cos(a),a,0),4)
			inside(g,Vector3(0,-.68,.18),Vector3(.9,0,0),1.1,func():crow(g,.7)))
		z.thighs[i].visible=false
	for k in 14:z.limbs.append(Rig.add(z,z.pivot,key+"crow",SLICK,func(g):crow(g)))

# limbs: 0-1 forearms, 2 the gut it hangs by
static func lurker(z):
	var key="breed107/"
	var skin="8b7888"
	Rig.put(z,z.torso,key+"torso",SLICK,func(g):
		trunk(g,skin,1.05)
		g.solid(Vector3(0,.12,.08),Vector3(.2,.3,.16),"5b1d1e",.7)
		Beast.bristles(g,range(7).map(func(i):return Vector3(0,.05+.1*i,-.14)),"2a2228",.16,-.12)
		# Hooks of bone behind the shoulders.
		for s in [-1,1]:
			g.rod(Vector3(.14*s,.58,-.12),Vector3(.34*s,.78,-.26),.04,BONE,.7,6)
			g.rod(Vector3(.34*s,.78,-.26),Vector3(.42*s,.66,-.42),.028,BONE,.05,6))
	z.head.position=Vector3(0,.9,.06)
	Rig.put(z,z.head,key+"head",SLICK,func(g):
		g.loft([[-.06,.2,.22,-.02],[.04,.3,.3,-.02],[.14,.3,.31,-.04],[.23,.18,.2,-.06]],skin,10)
		# The face folds open like a flower.
		g.solid(Vector3(0,-.0,.1),Vector3(.24,.24,.12),"4a1216",.8,Vector3(-.2,0,0),9)
		for j in 5:
			var a=j*TAU/5.+PI*.5
			var out=Vector3(cos(a),sin(a),0)
			var root=out*.1+Vector3(0,0,.12)
			var tip=out*.3+Vector3(0,0,.27)
			var side=Vector3(-sin(a),cos(a),0)*.085
			var mid=root.lerp(tip,.5)
			for d in [1,-1]:
				var c=Color("a5575a") if d>0 else Color(skin).darkened(.08)
				var push=Vector3(0,0,.01*d)
				for t in [[root-side*.7,mid-side,mid+side],[root-side*.7,mid+side,root+side*.7],[mid-side,tip,mid+side]]:
					if d>0:g.tri(t[0]+push,t[1]+push,t[2]+push,c)
					else:g.tri(t[0]+push,t[2]+push,t[1]+push,c)
			for n in 3:g.rod(root.lerp(tip,.3+.25*n),root.lerp(tip,.3+.25*n)+Vector3(0,0,.07)-out*.02,.013,BONE,.05,4)
		for s in [-1,1]:g.solid(Vector3(.1*s,.14,.1),Vector3(.05,.05,.04),"ffe27a",.7,Vector3.ZERO,6))
	jointed(z,key,skin,.5,.56,1.05,.2,z.torso,Vector3(.27,.58,0))
	bare(z,key,skin,.95,.44,.47,.12)
	z.limbs.append(Rig.add(z,z.pivot,key+"gut",SLICK,func(g):
		var p=Vector3.ZERO
		for j in 22:
			var q=Vector3(.05*sin(j*.9),-.24*(j+1),.05*cos(j*1.2))
			g.rod(p,q,.058-.001*j,"9a5560" if j%2 else "84444f",1.05,6)
			if j%5==2:g.solid(q,Vector3(.16,.12,.15),"a5636b",.6,Vector3(0,j,0),7)
			p=q
		for j in 4:g.rod(Vector3(-.13+.05*j,.0,.1),Vector3(.13,-.02,-.1+.05*j),.045,"9a5560",1.,6)))

# limbs: 0 second head, 1 chain in flight, 2 chain round the arm
static func convict(z):
	var key="breed108/"
	var suit="b45f2c"
	var skin="a98474"
	Rig.put(z,z.torso,key+"torso",CLOTH,func(g):
		g.loft([[-.08,.38,.3,0],[.1,.4,.31,0],[.26,.36,.28,.01],[.44,.52,.35,.01],[.58,.62,.34,-.01],[.68,.5,.27,-.03]],suit,10)
		g.solid(Vector3(0,.08,0),Vector3(.42,.06,.33),"2f2924")
		g.solid(Vector3(0,.42,.17),Vector3(.22,.4,.06),skin,.5,Vector3(-.08,0,0))
		for j in 3:g.solid(Vector3(.0,.3+.09*j,.2),Vector3(.13-.02*j,.02,.02),RAW,.8,Vector3(0,0,.3*(j-1)))
		g.box(Vector3(0,.42,-.185),Vector3(.3,.13,.02),"d8cfb4",Vector3(-.05,0,.05))
		for j in 4:g.box(Vector3(-.09+.06*j,.42,-.2),Vector3(.03,.08,.012),"2c2622",Vector3(-.05,0,.05))
		for s in [-1,1]:g.solid(Vector3(.14*s,.7,0),Vector3(.2,.2,.2),skin,.8,Vector3(0,0,-.3*s)))
	z.head.position=Vector3(-.17,.9,.05)
	Rig.put(z,z.head,key+"head",SLICK,func(g):skull(g,skin,.07,"ffd27a"))
	var other=Rig.add(z,z.torso,key+"other",SLICK,func(g):
		skull(g,"8f7a70",.02,"ff5a38")
		# The second wears a muzzle.
		for j in 4:g.rod(Vector3(-.09+.06*j,-.17,.17),Vector3(-.09+.06*j,-.03,.215),.011,"77776f",1.,4)
		for y in [-.16,-.04]:g.rod(Vector3(-.13,y,.16),Vector3(.13,y,.16),.013,"77776f",1.,4)
		g.solid(Vector3(0,-.1,-.01),Vector3(.32,.045,.32),"3b2e26",.98,Vector3.ZERO,10)
		g.solid(Vector3(0,.19,-.03),Vector3(.23,.1,.24),"2b2320",.6))
	other.position=Vector3(.17,.9,.05)
	z.limbs.append(other)
	for i in 2:
		var s=i*2-1
		z.arms[i].position=Vector3(.33*s,.57,0)
		Rig.put(z,z.arms[i],key+"arm%d"%i,SLICK,func(g):
			Rig.arm(g,s,skin,skin,1.18)
			g.rod(Vector3(-.03*s,-.56,.11),Vector3(-.035*s,-.63,.135),.085,"8a8d88",1.,9))
		Rig.leg(z,i,key,suit,"2b2724",1.05)
	z.limbs.append(Rig.add(z,z.pivot,key+"chain",STEEL,func(g):
		# One metre long. The pose stretches it to the end of the blow.
		for j in 16:g.solid(Vector3(0,.012*sin(j*2.),(j+.5)/16.),Vector3(.075 if j%2 else .03,.03 if j%2 else .075,.078),Color("8b8d88").darkened(.12*(j%2)),.9,Vector3.ZERO,6)))
	z.limbs.append(Rig.add(z,z.arms[1],key+"coil",STEEL,func(g):
		for j in 15:
			var a=j*1.25
			g.solid(Vector3(-.02+.12*cos(a),-.3-.022*j,.04+.008*j+.12*sin(a)),Vector3(.075,.045,.06),Color("8b8d88").darkened(.12*(j%2)),.8,Vector3(.3,-a,.5),6)
		var p=Vector3(-.04,-.74,.2)
		for j in 7:
			g.solid(p-Vector3(0,.065*j,0),Vector3(.06 if j%2 else .025,.08,.025 if j%2 else .06),"8b8d88",.9,Vector3.ZERO,6)
		g.solid(p-Vector3(0,.55,0),Vector3(.24,.24,.24),"4a4d4e",.7,Vector3.ZERO,9)
		for j in 6:
			var o=Vector3(cos(j*TAU/6.),.35*(j%2*2-1),sin(j*TAU/6.)).normalized()
			g.rod(p-Vector3(0,.55,0)+o*.1,p-Vector3(0,.55,0)+o*.19,.03,"9a9a92",.05,5)))

# limbs: 0-7 arms that reach out of its front. Built small, worn at size 2.2.
static func wall(z):
	var key="breed109/"
	Rig.put(z,z.torso,key+"torso",MEAT,func(g):
		for j in 7:
			# Upright bundles of flesh side by side, taller towards the middle.
			var x=(j-3)*.205
			var h=.98-.05*absf(j-3)-.06*(j%2)
			g.loft([[0.,.24,.3,0],[.16,.27,.36,.01],[.45*h,.26,.31,.0],[.8*h,.25,.28,-.01],[h,.13,.16,-.02]].map(func(r):return r+[x]),["7e332c","8d3d33","74302b"][j%3],8)
		for j in 9:
			var x=-.6+.15*j
			g.rod(Vector3(x,.06,.15),Vector3(x+.05*sin(j*2.),.62+.1*(j%2),.155),.03,"b4604e" if j%2 else "5e2320",.6,5)
		# Faces that still try to scream.
		for j in 7:
			var at=[Vector3(-.5,.62,.15),Vector3(-.22,.8,.13),Vector3(.12,.58,.17),Vector3(.4,.76,.12),Vector3(.58,.4,.15),Vector3(-.36,.3,.18),Vector3(.2,.24,.18)][j]
			inside(g,at,Vector3(.15*sin(j*2.),.2*sin(j*1.3),.4*sin(j*2.7)),.62+.09*(j%3),func():skull(g,SKINS[(j*2+1)%6],.03+.04*(j%2),"ffd27a" if j%3==0 else ""))
		# Ribs lace the bundles together, teeth of bone stand along the top.
		for j in 6:
			var x=-.54+.2*j
			g.rod(Vector3(x,.46+.05*(j%2),.14),Vector3(x+.2,.5-.05*(j%2),.15),.022,BONE,.8,5)
		for j in 11:
			var x=-.62+.124*j
			g.rod(Vector3(x,.8-.09*absf(j-5)*.4,-.02),Vector3(x+.02*sin(j),1.06-.03*absf(j-5)+.05*(j%2),-.03),.035,BONE,.06,5)
		# The back was never closed. That is where it can be hurt.
		Beast.spine(g,[[-.2,1.05,.58,.46],[-.14,1.2,.7,.46]],"5b1517",12)
		for j in 9:
			var a=j*2.4
			g.solid(Vector3(sin(a)*.4,.47+cos(a)*.2,-.2),Vector3.ONE*(.17+.03*(j%3)),"e6b04e" if j%2 else "d8894a",.6,Vector3(j,0,.3))
		for j in 5:g.rod(Vector3(-.45+.22*j,.14,-.2),Vector3(-.4+.22*j,.0,-.24),.03,"c8767a",.4,5))
	z.head.position=Vector3(.02,.98,.05)
	Rig.put(z,z.head,key+"head",SLICK,func(g):inside(g,Vector3.ZERO,Vector3(.1,0,0),.95,func():skull(g,"c3a48f",.08,"ffb03a","2c2320")))
	for i in 2:
		var s=i*2-1
		z.arms[i].position=Vector3(.62*s,.66,.04)
		Rig.put(z,z.arms[i],key+"arm%d"%i,SLICK,func(g):Rig.arm(g,s,"94604f","a8705e",.86,.05))
		z.thighs[i].position=Vector3(.34*s,.2,0)
		z.calves[i].visible=false
		Rig.put(z,z.thighs[i],key+"feet",SLICK,func(g):
			for x in [-.2,.0,.2]:
				g.rod(Vector3(x,.05,0),Vector3(x+.01,-.15,.02),.07,"9b7565",.7,7)
				g.solid(Vector3(x+.01,-.17,.07),Vector3(.1,.06,.2),"8a6456",.75))
	for j in 8:
		var n=Rig.add(z,z.torso,key+"grasp%d"%(j%3),SLICK,func(g):grasp(g,SKINS[j%3],.44,j%3))
		n.position=[Vector3(-.58,.5,.12),Vector3(-.4,.74,.1),Vector3(-.12,.42,.14),Vector3(.02,.72,.1),Vector3(.3,.46,.14),Vector3(.52,.6,.1),Vector3(-.28,.2,.15),Vector3(.44,.2,.15)][j]
		z.limbs.append(n)

static func dress(z,id):
	if id<100:return Beast.dress(z,id)
	z.breed=id-80
	z.torso.scale=Vector3.ONE
	z.head.scale=Vector3.ONE
	z.scale=Vector3.ONE*SIZE[id-100]
	[twins,heap,walker,matron,infant,bearer,crows,lurker,convict,wall][id-100].call(z)
	pose(z,0.,0.)

# --- movement ---------------------------------------------------------------
static func biped(z,a,run,wide=0.,bend=0.):
	for i in 2:
		var s=i*2-1
		var f=a+i*PI
		z.thighs[i].rotation=Vector3(-.1-bend-.55*sin(f)*run,0,wide*s)
		z.calves[i].rotation=Vector3(.18+bend*1.75+.8*maxf(0.,cos(f))*run,0,-wide*s)

static func pose(z,dt,speed):
	var s=z.get_meta("breed") if z.has_meta("breed") else {}
	z.run_cycle+=dt*(3.2+speed*2.2)
	var a=z.run_cycle
	z.follow(s,dt)
	var cast=z.move
	var t=z.move_t
	var draw=z.move_draw
	var go=z.move_go
	var run=clampf(speed*.32,0.,1.)
	z.pivot.position=Vector3.ZERO
	z.pivot.rotation=Vector3.ZERO
	z.torso.position=Vector3(0,.9,0)
	z.torso.rotation=Vector3.ZERO
	# The walk turns every body to the player. A blow keeps its own line.
	if s.get("cast","") and dt>0.:z.rotation.y=lerp_angle(z.rotation.y,PI*.5-s.get("aim",PI*.5-z.rotation.y),.8)
	match z.breed:
		TWINS:join(z,s,a,run,cast,draw,go)
		HEAP:drag(z,s,a,run,draw,go)
		WALKER:stalk(z,s,a,run,t,draw,go)
		MATRON:waddle(z,s,a,run,draw,go)
		INFANT:toddle(z,s,a,run,cast,t,draw,go)
		BEARER:haul(z,s,a,run,t,draw)
		CROWS:flock(z,s,a,run,cast,t)
		LURKER:hang(z,s,a,run,cast,draw,go)
		CONVICT:whip(z,s,a,run,cast,t,draw,go)
		WALL:shuffle(z,s,a,run,draw,go)
		KENNEL:trot(z,a,run)
		HILL:crawl(z,a,run)

static func join(z,s,a,run,cast,draw,go):
	var half=s.get("half",0)
	for i in [0,4,5]:z.limbs[i].visible=not half
	z.limbs[6].visible=half!=0
	var bob=.03*absf(sin(a))*run
	var leap=sin(PI*clampf((z.move_t-.62)/.36,0.,1.)) if cast=="cross" else 0.
	z.pivot.position.y=.5*leap
	if half:
		z.torso.position=Vector3(0,.9+bob-.1*draw,0)
		z.torso.rotation=Vector3(.35+.35*draw+.2*leap,0,-.16+.07*sin(a))
		z.head.rotation=Vector3(-.4,.2*sin(a*.7),.2)
		for i in 2:z.arms[i].rotation=Vector3(-1.1-.6*draw-.7*go*float(cast=="cross")+.35*sin(a+i*PI)*run,0,(i*2-1)*.25)
		biped(z,a,run,.05,.2+.3*draw)
		for i in 2:z.thighs[i].position.x=.15*(i*2-1)
		return
	var other=z.limbs[0]
	var sway=.07*sin(a)*(.4+run)
	z.torso.position=Vector3(-.25,.9+bob,0)
	z.torso.rotation=Vector3(.14+.05*sin(a*.8)-.2*draw+.35*go,.18,.27+sway)
	other.position=Vector3(.25,.9+bob,0)
	other.rotation=Vector3(.18-.05*sin(a*.8)-.2*draw+.35*go,-.18,-.27+sway)
	z.head.rotation=Vector3(-.15+.1*sin(a*1.1)-.25*draw,.25*sin(a*.5),-.12)
	z.limbs[1].rotation=Vector3(-.05+.12*sin(a*.9+1.),-.25*sin(a*.4),.18)
	z.limbs[4].position=Vector3(0,.93+bob,-.01)
	z.limbs[4].rotation.z=sway
	z.limbs[5].rotation.x=-.2+.4*sin(a+PI*.5)*run
	# Four arms open like a trap and shut on whoever stands in front.
	for i in 2:
		var side=i*2-1
		var wide=(.35 if i==0 else .06)+1.15*draw*(1. if i==0 else .5)
		z.arms[i].rotation=Vector3(-.5-.75*draw-1.*go+.25*sin(a+i*PI)*run,0,side*(wide-.5*go))
		wide=(.35 if i==1 else .06)+1.15*draw*(1. if i==1 else .5)
		z.limbs[2+i].rotation=Vector3(-.42-.75*draw-1.*go+.25*sin(a+1.+i*PI)*run,0,side*(wide-.5*go))
	biped(z,a,run,.09,.05)
	for i in 2:z.thighs[i].position.x=.27*(i*2-1)

static func drag(z,s,a,run,draw,go):
	var full=s.get("mass",0)
	var eat=clampf(s.get("meal",0.)*1.6,0.,1.)
	z.torso.position=Vector3(0,.1+.05*absf(sin(a*.8))*run+.42*draw,-.1*draw+.35*go)
	z.torso.rotation=Vector3(.05*sin(a*.8)-.5*draw+.4*go+.12*eat*sin(a*3.),.06*sin(a*.5),.05*sin(a*.9))
	z.head.rotation=Vector3(-.12+.12*sin(a*1.1)-.35*draw+.3*eat,.25*sin(a*.6),.1*sin(a*.8))
	for i in 2:
		var side=i*2-1
		z.arms[i].rotation=Vector3(-1.15+.55*sin(a*.8+i*PI)*(.4+run)-1.3*draw+.7*go,0,side*(.3+.5*draw))
	for i in 6:
		var turn=[-1.15,1.15,-2.1,2.1,-.35,2.9][i]
		var n=z.limbs[i]
		n.rotation=Vector3(1.05+.35*sin(a*(1.1+.13*i)+i*2.)-.6*draw-.5*eat,turn,.3*sin(a*.9+i))
	for k in 4:
		var n=z.limbs[6+k]
		n.visible=k<full
		n.rotation.x=1.75+.08*sin(a*.9+k*2.)

static func stalk(z,s,a,run,t,draw,go):
	# A statue as long as somebody faces it.
	var still=float(s.get("seen",0.)>0.)*(1.-draw)*(1.-go)
	var live=1.-still
	z.torso.position=Vector3(0,1.55+.05*absf(sin(a*.7))*run-.12*draw,0)
	z.torso.rotation=Vector3(.32+.12*run-.18*draw+.42*go*(1.-smoothstep(.9,1.,t)),.12*sin(a*.7)*run,.05*sin(a*.7)*run)
	z.head.rotation=Vector3(-.3-.12*run+.3*still,.0,.32*still+.09*sin(a*3.1)*sin(a*.37)*live)
	for i in 2:
		var side=i*2-1
		var swing=sin(a*.7+i*PI)*run
		var strike=float(i==1)
		z.arms[i].rotation=Vector3(-.25+.5*swing*live-(.9*draw+1.35*go)*strike,0,side*(.13+.12*still+.3*draw*(1.-strike)))
		z.limbs[i].rotation=Vector3(-.45-.3*maxf(0.,swing)-1.5*draw*strike+.25*go*strike,0,-side*.05)
	# Long slow strides, the knees come up high.
	for i in 2:
		var f=a*.7+i*PI
		z.thighs[i].rotation=Vector3(-.22-.6*sin(f)*run,0,.03*(i*2-1))
		z.calves[i].rotation=Vector3(.3+.95*maxf(0.,cos(f))*run,0,0)
	z.limbs[2].rotation.x=-.2-.1*run+.05*sin(a)

static func waddle(z,s,a,run,draw,go):
	var small=s.get("small",false)
	z.torso.visible=not small
	if small:
		for n in [z.head]+z.arms+z.thighs:n.visible=false
	z.limbs[2].visible=small
	if small:
		z.scale=Vector3.ONE*.72
		z.limbs[2].position.y=.06*absf(sin(a*2.))
		z.limbs[2].rotation=Vector3(.12*sin(a*2.),.3*sin(a*1.3)*run,.12*sin(a*2.6))
		var k=1.+.16*sin(a*2.)
		z.limbs[2].scale=Vector3(1./sqrt(k),1./sqrt(k),k)
		return
	var burst=s.get("burst",false)
	z.limbs[0].visible=not burst
	z.limbs[1].visible=burst
	var low=.26*draw
	z.torso.position=Vector3(.05*sin(a)*run,.84+.02*absf(cos(a))*run-low,0)
	z.torso.rotation=Vector3(-.16-.3*draw+.16*go+(.4 if burst else 0.),.1*sin(a)*run,.1*sin(a)*run)
	z.head.rotation=Vector3(-.05-.45*draw+.4*go,.2*sin(a*.4),.1*sin(a*.6))
	var heave=1.+.02*sin(z.breath*1.4)+.1*draw*(1.+.3*sin(a*6.))-.24*go
	heave*=1.-.16*s.get("births",0)
	z.limbs[0].scale=Vector3(heave,heave,heave+.03*sin(z.breath*1.4+1.)+.06*draw-.06*go)
	z.limbs[0].rotation=Vector3(.25*draw,0,.05*sin(a))
	for i in 2:
		var side=i*2-1
		# The hands never leave the belly.
		z.arms[i].rotation=Vector3(-.95+.08*sin(a+i)-.1*draw,0,-side*(.12-.5*draw))
		if burst:z.arms[i].rotation=Vector3(-1.5+.4*sin(a+i*PI),0,side*.15)
	biped(z,a,run*.8,.2,.75*draw)

static func toddle(z,s,a,run,cast,t,draw,go):
	var dizzy=clampf((s.get("rest",0.)-.35)*2.5,0.,1.) if s.get("tired",false) else 0.
	var spin=0.
	var tuck=0.
	if cast=="roll":
		tuck=smoothstep(.05,.45,t)*smoothstep(0.,.8,z.move_left)
		spin=TAU*2.*smoothstep(.62,1.,t)-.35*draw
	var fast=run*(1.-tuck)
	z.torso.position=Vector3(0,.5+.04*absf(sin(a))*fast,-.05)
	z.torso.rotation=Vector3(-.1+.05*sin(a*2.)*fast,.12*sin(a)*fast,.08*sin(a)*fast)
	var cry=draw+.6*go if cast=="wail" else 0.
	if cast=="wail":
		z.torso.rotation.x=-.75*minf(1.,cry)
		z.torso.position.y=.5+.12*cry
	z.head.rotation=Vector3(-.12-.5*cry+1.*tuck+.05*sin(a*2.),.15*sin(a*.7)*(1.-tuck)+.05*sin(a*14.)*cry,.12*sin(a*.5))
	z.limbs[0].rotation.x=.16+.06*sin(a*2.)+.85*cry+.3*dizzy
	z.limbs[1].rotation=Vector3(0,.3*sin(a*.8),0)
	z.limbs[1].visible=tuck<.4
	for i in 2:
		var side=i*2-1
		var f=a+i*PI
		z.arms[i].rotation=Vector3(-.15-.5*sin(f)*fast-1.1*cry-.7*tuck,0,side*(.12+.9*cry-.2*tuck))
		z.limbs[2+i].rotation=Vector3(-.35-.5*maxf(0.,cos(f))*fast-1.1*tuck,0,0)
		f+=PI
		z.thighs[i].rotation=Vector3(-.75-.45*sin(f)*fast-1.*tuck,0,side*.22)
		z.calves[i].rotation=Vector3(1.35+.4*maxf(0.,cos(f))*fast+.5*tuck,0,0)
	if dizzy>0.:
		# Flat on its back, all four in the air.
		spin=PI*dizzy
		for i in 2:
			z.arms[i].rotation=Vector3(-.4+.5*sin(a*3.+i*2.),0,(i*2-1)*.7)
			z.thighs[i].rotation=Vector3(-.4+.4*sin(a*3.4+i*2.),0,(i*2-1)*.4)
	if spin!=0.:
		z.pivot.rotation.x=spin
		var mid=Vector3(0,.58,0)
		z.pivot.position=mid-Basis(Vector3.RIGHT,spin)*mid-Vector3(0,.1*dizzy,0)

static func haul(z,s,a,run,t,draw):
	# Pulled out of the ground and swung back over the head, not flicked there.
	var stuck=smoothstep(.0,.45,s.get("rest",0.)) if s.get("cast","")=="" else 0.
	var up=smoothstep(.04,.55,t)
	var down=smoothstep(.64,.92,t)
	# From behind the back, over the head, to the ground in front.
	var angle=-2.+2.*up+2.02*down if t>0. else lerpf(-2.+.03*sin(a*2.)*run,2.02,stuck)
	var bend=.42-.5*up*(1.-down)+.55*maxf(down,stuck)
	z.torso.position=Vector3(0,.9+.03*absf(sin(a))*run-.1*maxf(down,stuck),0)
	z.torso.rotation=Vector3(bend,.05*sin(a)*run,.05*sin(a)*run)
	z.head.rotation=Vector3(-.2-.4*up+.25*maxf(down,stuck),.22*sin(a*.6),.2*sin(a*.45))
	var post=z.limbs[0]
	post.position=z.torso.position+z.torso.basis*Vector3(0,.63,-.15)
	post.rotation=Vector3(angle,0,.03*sin(a)*run)
	for i in 2:
		# The crossarm turns with the post. The nailed arms follow it.
		z.arms[i].rotation=Vector3(0,.05*sin(a*2.+i)*(1.-stuck)+.12*stuck*sin(a*5.+i*2.),(i*2-1)*(.05+.12*stuck))
	biped(z,a,run,.07,.12+.35*maxf(down,stuck)+.1*draw)

static func flock(z,s,a,run,cast,t):
	# 1 while the flock is a man, 0 while it is only birds.
	var whole=1. if cast!="flurry" else maxf(1.-smoothstep(.02,.16,t),smoothstep(.84,.98,t))
	var shape=whole>.55
	z.torso.visible=shape
	z.torso.position=Vector3(0,1.06+.05*sin(a*.8),0)
	z.torso.rotation=Vector3(.1+.12*run,.08*sin(a*.5),.05*sin(a*.7))
	z.head.rotation=Vector3(.05*sin(a),.35*sin(a*.6),.12*sin(a*.43))
	for i in 2:z.arms[i].rotation=Vector3(-.35-.6*run+.12*sin(a+i*2.),0,(i*2-1)*(.3+.12*sin(a*.7+i)))
	for k in z.limbs.size():
		var n=z.limbs[k]
		var turn=k*2.4+a*(.42 if k%2 else -.34)
		var near=Vector3(sin(turn)*(.42+.12*sin(k*1.7)),.35+1.6*fposmod(k*.618,1.)+.1*sin(a+k),cos(turn)*(.4+.1*cos(k*2.3)))
		var far=Vector3(sin(turn*1.9)*(1.+.9*fposmod(k*.37,1.)),.7+1.7*fposmod(k*.618+a*.06,1.),cos(turn*1.9)*(1.+.9*fposmod(k*.71,1.)))
		n.position=far.lerp(near,whole)
		var ahead=signf(.5-float(k%2==0)) if shape else 1.
		n.rotation=Vector3(-.15+.2*sin(a+k),turn*(1. if shape else 1.9)+PI*.5*ahead,.45*ahead)
		# Wings beat by squeezing the span.
		var beat=sin(a*(3.4 if shape else 5.)+k*1.7)
		var size=.86 if shape else 1.25
		n.scale=Vector3(size*(.72+.3*beat),size*(1.+.7*beat),size)

static func hang(z,s,a,run,cast,draw,go):
	var high=s.get("high",0.)
	var grab=s.get("hold",0.)>0.
	z.limbs[2].visible=high>.08
	z.limbs[2].position=Vector3(0,.02,0)
	z.pivot.rotation=Vector3(PI*smoothstep(.1,.8,high),PI*smoothstep(.1,.8,high),0)
	z.pivot.position.y=2.95*high+.16*sin(a*.6)*high
	if high>.45:
		# Head down on its rope, arms ready.
		z.pivot.rotation.z=.1*sin(a*.55)
		z.torso.position=Vector3(0,.9,0)
		z.torso.rotation=Vector3(-.25-.3*draw,.3*sin(a*.3),.0)
		z.head.rotation=Vector3(-.75-.2*draw,.35*sin(a*.5),0)
		for i in 2:
			var side=i*2-1
			z.arms[i].rotation=Vector3(-2.35-.35*draw+.12*sin(a+i*2.),0,side*(.35+.4*draw))
			z.limbs[i].rotation=Vector3(-.7+.55*draw+.1*sin(a*1.3+i),0,0)
			z.thighs[i].position=Vector3(.12*side,.91,0)
			z.thighs[i].rotation=Vector3(-.5*i,0,side*.05)
			z.calves[i].rotation=Vector3(1.*i,0,0)
		return
	var low=1.-high*2.
	z.torso.position=Vector3(0,.62+.03*absf(sin(a))*run,-.16)
	z.torso.rotation=Vector3(.95*low-.3*float(grab),.1*sin(a)*run,.06*sin(a)*run)
	z.head.rotation=Vector3(-.85,.25*sin(a*.7),0)
	for i in 2:
		var side=i*2-1
		var f=a+i*PI
		z.arms[i].rotation=Vector3(-1.05-.5*sin(f)*run-.55*float(grab),0,side*(.4-.3*float(grab)))
		z.limbs[i].rotation=Vector3(-.35-.4*maxf(0.,cos(f))*run-.6*float(grab),0,-side*.2)
		z.thighs[i].position=Vector3(.14*side,.62,-.16)
		z.thighs[i].rotation=Vector3(-1.25+.45*sin(f)*run,0,side*.35)
		z.calves[i].rotation=Vector3(1.75,0,0)

static func whip(z,s,a,run,cast,t,draw,go):
	var flying=cast in ["lash","lead"]
	var reach=smoothstep(.65,1.,t)*smoothstep(0.,1.,z.move_left) if flying else 0.
	z.torso.position=Vector3(0,.9+.035*absf(sin(a))*run,0)
	z.torso.rotation=Vector3(.28+.12*run-.25*draw+.35*go,.1*sin(a)*run-.55*draw+.5*go,.05*sin(a)*run)
	# The first head aims the first blow, the second head the next one.
	var eager=float(cast=="lash")
	var wise=float(cast=="lead")
	z.head.rotation=Vector3(-.2-.3*draw*eager,.35*sin(a*.6)*(1.-eager),.22+.1*sin(a*1.7))
	z.limbs[0].rotation=Vector3(-.2-.3*draw*wise,.35*sin(a*.5+2.)*(1.-wise),-.22+.1*sin(a*1.4+1.))
	z.head.position.z=.05+.1*draw*eager
	z.limbs[0].position.z=.05+.1*draw*wise
	z.arms[0].rotation=Vector3(-.7+.55*sin(a)*run,0,-.2)
	z.arms[1].rotation=Vector3(-.5-.55*sin(a)*run-2.1*draw-1.05*go,0,.2+.5*draw)
	z.limbs[2].rotation=Vector3(0,0,.12*sin(a*1.4))
	var chain=z.limbs[1]
	chain.visible=flying and reach>.02
	z.limbs[2].visible=not chain.visible
	if chain.visible:
		var span=s.from.distance_to(s.to)/z.scale.x
		chain.position=Vector3(.28,1.1-.3*reach,.35)
		chain.rotation=Vector3(.05+.3*(1.-reach),-.28/maxf(1.,span),0)
		chain.scale=Vector3(1.6,1.6,maxf(.05,span*reach))
	biped(z,a,run*1.2,.05,.1+.15*draw)

static func shuffle(z,s,a,run,draw,go):
	if s.has("yaw"):z.rotation.y=PI*.5-s.yaw
	var fallen=smoothstep(.0,.6,s.get("rest",0.)) if s.get("cast","")=="" else 0.
	var lean=1.05*maxf(go,fallen)
	z.torso.position=Vector3(0,.16+.015*absf(sin(a))*run+.05*draw,.1*lean)
	z.torso.rotation=Vector3(-.3*draw+lean,.03*sin(a*.5),.035*sin(a)*run)
	z.head.rotation=Vector3(-.1-.4*draw-.35*lean,.3*sin(a*.6),.15*sin(a*.5))
	for i in 2:
		var side=i*2-1
		z.arms[i].rotation=Vector3(-1.05-.7*draw+.25*sin(a*.9+i*2.),0,side*(.35+.3*draw))
		z.thighs[i].rotation=Vector3(.35*sin(a*1.3+i*PI)*run,0,0)
	for j in 8:
		z.limbs[j].rotation=Vector3(1.25+.35*sin(a*(.8+.09*j)+j*2.)-.3*draw,.5*sin(j*2.6)+.2*sin(a*.6+j),.4*sin(j*1.7))

static func rest(z,node,turn,w):
	if is_instance_valid(node) and z.is_ancestor_of(node):node.rotation=node.rotation.lerp(turn,w)

# The last pose. reactions_body.gd rolls the whole body over, this folds it.
static func lie(z,u):
	if z.breed<TWINS:return Beast.lie(z,u)
	var fold=smoothstep(.05,.9,u)
	var w=fold*.3
	z.rotation.x=0.
	z.rotation.z=0.
	z.pivot.position=z.pivot.position.lerp(Vector3.ZERO,w)
	match z.breed:
		TWINS,WALKER,MATRON,BEARER,CONVICT,LURKER:
			if z.has_meta("breed") and z.get_meta("breed").get("small",false):
				z.limbs[2].rotation.z=lerpf(z.limbs[2].rotation.z,PI*.9,w)
				z.limbs[2].position.y=lerpf(z.limbs[2].position.y,.28,w)
				return
			# On the back, whatever it carried beside it.
			z.rotation.x=-1.5*fold
			z.pivot.rotation=z.pivot.rotation.lerp(Vector3.ZERO,w)
			rest(z,z.torso,Vector3(.04,0,.1),fold)
			for i in 2:
				rest(z,z.arms[i],Vector3(-.3+.5*i,0,(i*2-1)*(.9-.4*i)),w)
				rest(z,z.thighs[i],Vector3(-.2*i,0,(i*2-1)*.2),w)
				rest(z,z.calves[i],Vector3(.5*i,0,0),w)
			match z.breed:
				TWINS:
					rest(z,z.limbs[0],Vector3(.1,0,-.5),w)
					rest(z,z.limbs[5],Vector3(-.5,0,0),w)
				BEARER:rest(z,z.limbs[0],Vector3(.0,0,.2),w)
				LURKER:z.limbs[2].visible=false
				CONVICT:z.limbs[1].visible=false
		HEAP,HILL:
			z.torso.scale=z.torso.scale.lerp(Vector3(1.18,.6,1.18),w)
			for i in 6:rest(z,z.limbs[i],Vector3(1.75,z.limbs[i].rotation.y,.2),w)
			for i in 2:rest(z,z.arms[i],Vector3(-1.4,0,(i*2-1)*.9),w)
		INFANT:
			z.pivot.rotation.x=lerpf(z.pivot.rotation.x,0.,w)
			z.torso.position.y=lerpf(z.torso.position.y,.3,w)
			rest(z,z.torso,Vector3(.05,0,1.5),fold)
			rest(z,z.head,Vector3(.3,.2,.2),fold)
			rest(z,z.limbs[0],Vector3(.6,0,0),w)
			for i in 2:
				rest(z,z.arms[i],Vector3(-1.,0,(i*2-1)*.4),w)
				z.thighs[i].position=z.thighs[i].position.lerp(Vector3(.12*(i*2-1),.2+.1*i,-.4),w)
				rest(z,z.thighs[i],Vector3(-1.2,0,1.3),w)
		CROWS:
			# The coat falls flat. What is left of the flock lies around it.
			z.torso.visible=true
			z.torso.position=z.torso.position.lerp(Vector3(0,.12,.3),w)
			rest(z,z.torso,Vector3(-1.5,0,.2),fold)
			z.torso.scale=z.torso.scale.lerp(Vector3(1.1,1.,.42),w)
			for i in 2:rest(z,z.arms[i],Vector3(0,0,(i*2-1)*1.1),w)
			for k in z.limbs.size():
				var n=z.limbs[k]
				n.visible=k<8
				n.position=n.position.lerp(Vector3(sin(k*2.4)*(.6+.12*(k%4)),.09,cos(k*2.4)*(.6+.1*(k%3))),w)
				rest(z,n,Vector3(0,k*1.3,2.7 if k%2 else .3),w)
				n.scale=n.scale.lerp(Vector3.ONE*.95,w)
		WALL:
			rest(z,z.torso,Vector3(1.42,0,.03),fold)
			z.torso.position=z.torso.position.lerp(Vector3(0,.17,.05),w)
			for i in 2:rest(z,z.arms[i],Vector3(-1.5,0,(i*2-1)*.8),w)
		KENNEL:
			z.rotation.z=1.5*fold
			for i in 2:
				rest(z,z.arms[i],Vector3(-.4-.3*i,0,0),w)
				rest(z,z.thighs[i],Vector3(.1+.3*i,0,0),w)
			for i in [2,5,6]:rest(z,z.limbs[i],Vector3(.7,0,0),w)

# --- the two Alphas -----------------------------------------------------------
const FRAME=[.86,Vector3(.27,-.06,.44),Vector3(.21,.78,-.52),1.4]
static func titan(z,id):
	for n in z.torso.get_children():
		if str(n.get_meta("salvage",["",""])[1]).begins_with("7boss"):n.visible=false
	z.breed=id-14
	z.torso.scale=Vector3.ONE
	z.head.scale=Vector3.ONE
	z.scale=Vector3.ONE*TITAN[id-44]
	[kennel,hill][id-44].call(z)
	pose(z,0.,0.)

static func socket(z,id,side,at,fn):
	var n=Rig.add(z,z.torso,"socket%d/%d"%[id,side],SLICK,fn)
	n.position=at
	z.sockets.append(n)

static func muzzle(g,skin,bald):
	Beast.spine(g,[[-.16,.3,.3,-.02],[.0,.38,.36,.02],[.12,.33,.29,.03],[.24,.23,.19,.0],[.4,.2,.15,-.01],[.46,.13,.1,-.01]],BONE if bald else skin,10)
	g.solid(Vector3(0,.01,.46),Vector3(.11,.08,.06),DARK,.8)
	Beast.spine(g,[[.12,.21,.04,-.085],[.42,.16,.04,-.085]],GUM,8)
	Beast.teeth(g,Vector3(0,-.085,.2),.09,.22,11,.085,-1.)
	for s in [-1,1]:
		if bald:
			g.solid(Vector3(.11*s,.08,.16),Vector3(.11,.11,.1),DARK,.8)
			g.solid(Vector3(.125*s,.08,.2),Vector3(.045,.045,.04),"9dff6a",.8,Vector3.ZERO,6)
		else:
			Beast.eye(g,Vector3(.12*s,.09,.18),.03,"ff7a2e")
			g.solid(Vector3(.15*s,-.03,.04),Vector3(.12,.22,.2),"94453a",.75,Vector3(.2,0,.1*s))
			for j in 3:g.solid(Vector3(.1*s,.0,.26+.05*j),Vector3(.05,.05,.03),"5b2824",.6,Vector3(0,0,.4),6)
		g.solid(Vector3(.17*s,.2,-.05),Vector3(.09,.26,.06),"3a2826",.1,Vector3(-.5,0,-.4*s),5)
		g.rod(Vector3(.07*s,-.09,.36),Vector3(.075*s,-.26,.38),.018,BONE,.05,5)

static func chops(g):
	Beast.spine(g,[[-.06,.27,.12,-.03],[.14,.24,.11,-.045],[.38,.17,.08,-.035],[.43,.11,.05,-.03]],"6a2f28",9)
	Beast.spine(g,[[.04,.18,.03,.015],[.37,.12,.03,.005]],GUM,8)
	Beast.teeth(g,Vector3(0,.0,.19),.08,.2,11,.08,1.)
	g.solid(Vector3(0,.035,.22),Vector3(.09,.03,.26),"a84a4c",.7)

# limbs: 0-1 shins, 2 jaw, 3-4 side heads, 5-6 their jaws, 7 tail
static func kennel(z):
	var key="mantle44/"
	var skin="6e3a34"
	var meat="9a4c40"
	Rig.put(z,z.torso,key+"torso",MEAT,func(g):
		Beast.spine(g,[[-.68,.24,.26,.02],[-.54,.44,.44,.0],[-.28,.42,.44,.02],[.0,.52,.56,.0],[.26,.7,.66,.02],[.46,.78,.66,.06],[.62,.6,.48,.12]],skin,12)
		Beast.ribs(g,.27,.0,-.14,.2,5,.24)
		for s in [-1,1]:
			for i in 4:g.rod(Vector3((.16+.02*i)*s,.22-.07*i,-.4),Vector3((.26+.02*i)*s,.26-.08*i,.3),.05,meat if i%2 else "b0594a",.8,6)
			g.solid(Vector3(.3*s,.16,.42),Vector3(.24,.36,.36),meat,.7,Vector3(.4,0,-.25*s))
			# Teats of a mother that still nurses.
			for i in 3:g.solid(Vector3(.09*s,-.26,-.26+.16*i),Vector3(.13,.13,.13),"c98276",.4,Vector3(PI,0,0))
			# Two necks more than there should be.
			g.rod(Vector3(.16*s,.1,.46),Vector3(.44*s,.2,.76),.17,skin,.72,9)
			for i in 3:g.solid(Vector3((.22+.08*i)*s,.24+.03*i,.54+.09*i),Vector3(.06,.12,.08),BONE,.2,Vector3(-.4,.5*s,0),6)
		g.rod(Vector3(0,.12,.5),Vector3(0,.34,.8),.17,skin,.75,9)
		for i in 11:g.rod(Vector3(0,.22+.012*i,-.56+.1*i),Vector3(0,.42+.026*i-.02*maxf(0,i-8),-.64+.1*i),.045,BONE,.05,6)
		# Collars and torn chains of the kennel.
		for s in [-1,0,1]:
			var a=Vector3(.3*s,.16 if s else .22,.6 if s else .64)
			var b=Vector3(.33*s,.17 if s else .245,.645 if s else .68)
			g.rod(a,b,.175 if s else .18,"2b2622",1.,11)
			for i in 7:
				var o=Vector3(cos(i*.9),sin(i*.9),0)
				g.rod(a+o*.16,a+o*.26,.026,"9a9a92",.05,5)
		for i in 7:g.solid(Vector3(-.05+.02*i,-.04-.09*i,.66),Vector3(.055,.1,.03 if i%2 else .06),"77776f",.9))
	z.head.position=Vector3(0,.4,.86)
	Rig.put(z,z.head,key+"head",MEAT,func(g):muzzle(g,skin,false))
	Beast.legs(z,key,FRAME,skin,meat,.08)
	z.limbs.append(Rig.add(z,z.head,key+"jaw",MEAT,func(g):chops(g)))
	z.limbs[2].position=Vector3(0,-.1,.02)
	for i in 2:
		var s=i*2-1
		var n=Rig.add(z,z.torso,key+"head%d"%i,MEAT,func(g):muzzle(g,Color(skin).darkened(.12),i==1))
		n.position=Vector3(.47*s,.24,.8)
		n.scale=Vector3.ONE*.9
		z.limbs.append(n)
	for i in 2:
		var n=Rig.add(z,z.limbs[3+i],key+"jaw",MEAT,func(g):chops(g))
		n.position=Vector3(0,-.1,.02)
		z.limbs.append(n)
	z.limbs.append(Rig.add(z,z.torso,key+"tail",MEAT,func(g):
		var p=Vector3.ZERO
		for i in 7:
			var q=p+Vector3(.02*sin(i),.06-.022*i,-.11)
			g.rod(p,q,.05-.005*i,skin if i%2 else meat,.85,6)
			g.rod(q,q+Vector3(0,.09,-.03),.02,BONE,.05,5)
			p=q))
	z.limbs[7].position=Vector3(0,.08,-.66)
	# The litter grows on her flanks.
	for s in [-1,1]:
		socket(z,44,s,Vector3(.32*s,.04,-.3),func(g):
			g.solid(Vector3.ZERO,Vector3(.28,.36,.44),"d08a5a",.65,Vector3(.1,0,-.2*s),10)
			g.solid(Vector3(.05*s,.0,.0),Vector3(.24,.26,.34),"f0b060",.7,Vector3(.1,0,-.2*s),9)
			for j in 4:g.rod(Vector3(.14*s,.13,-.14+.09*j),Vector3(.15*s,-.14,-.12+.08*j),.02,"8a2f2b",.6,5)
			g.solid(Vector3(.13*s,.0,.02),Vector3(.09,.14,.2),"5a241f",.5,Vector3(.6,0,0)))

# limbs: 0-5 waving arms, 6-8 bodies that slide on it
static func hill(z):
	var key="mantle45/"
	Rig.put(z,z.torso,key+"torso",SLICK,func(g):
		g.loft([[-.12,1.25,1.2,0],[.1,1.4,1.36,0],[.4,1.12,1.1,-.02],[.72,.78,.8,-.05],[1.0,.5,.5,-.08],[1.16,.2,.22,-.08]],"5e322c",13)
		for ring in 2:
			for k in 7-ring*2:
				var a=k*TAU/(7-ring*2)+.4*ring+.2
				var r=.34-.12*ring
				inside(g,Vector3(sin(a)*r,.52+.42*ring,cos(a)*r-.04*ring),Vector3(0,a,0),1.,func():
					inside(g,Vector3.ZERO,Vector3(2.35+.15*sin(k*2.),0,.35*sin(k*1.7+ring)),.94,func():corpse(g,k+ring*3)))
		for k in 9:
			var a=k*2.4
			g.solid(Vector3(sin(a)*.5,.2+.09*(k%5),cos(a)*.48),Vector3(.22,.18,.22),RAW,.6,Vector3(k,0,.4))
		# Grave markers and a rib cage of some larger thing.
		for k in 4:
			var a=k*1.7+.9
			var p=Vector3(sin(a)*.34,.86,cos(a)*.3-.1)
			g.rod(p,p+Vector3(sin(a)*.2,.5,cos(a)*.12),.03,"75603f",.9,5)
			g.rod(p+Vector3(sin(a)*.14-.1*cos(a),.36,cos(a)*.08+.1*sin(a)),p+Vector3(sin(a)*.14+.1*cos(a),.36,cos(a)*.08-.1*sin(a)),.024,"75603f",.9,5)
		for s in [-1,1]:
			for j in 4:
				g.rod(Vector3(.2*s,1.02-.1*j,-.1+.1*j),Vector3(.52*s,.9-.12*j,.02+.12*j),.04,BONE,.9,6)
				g.rod(Vector3(.52*s,.9-.12*j,.02+.12*j),Vector3(.46*s,.6-.12*j,.16+.12*j),.036,BONE,.1,6))
	z.head.position=Vector3(0,.92,.3)
	Rig.put(z,z.head,key+"head",SLICK,func(g):
		# Three faces run together into one.
		inside(g,Vector3(0,.02,.04),Vector3(.05,0,0),1.7,func():skull(g,"b9a08c",.11,"ff8a3a"))
		inside(g,Vector3(-.27,-.02,-.03),Vector3(0,-.6,.35),1.25,func():skull(g,"9d8d84",.06,"ff8a3a"))
		inside(g,Vector3(.27,.03,-.03),Vector3(0,.6,-.3),1.25,func():skull(g,"a99c8a",.02,"","2c2320"))
		for j in 6:g.rod(Vector3(-.12+.05*j,.32,-.05),Vector3(-.2+.08*j,.56+.05*(j%2),-.12),.04,BONE,.05,5))
	for i in 2:
		var s=i*2-1
		z.arms[i].position=Vector3(.58*s,.62,.2)
		Rig.put(z,z.arms[i],key+"arm%d"%i,SLICK,func(g):
			# An arm put together from three men.
			inside(g,Vector3(0,.05,0),Vector3(PI,0,.12*s),.9,func():corpse(g,3+i))
			inside(g,Vector3(.02*s,-.42,.08),Vector3(PI-.45,.8,0),.8,func():corpse(g,6+i))
			g.rod(Vector3.ZERO,Vector3(0,-.55,.06),.17,"6d3b33",.85,8)
			g.rod(Vector3(0,-.5,.05),Vector3(0,-.98,.3),.15,"7a463b",.8,8)
			for j in 5:g.rod(Vector3((-.1+.05*j)*s,-.96,.3),Vector3((-.16+.08*j)*s,-1.12,.5),.04,BONE,.08,6))
		z.thighs[i].visible=false
	for i in 6:
		var n=Rig.add(z,z.torso,key+"grasp%d"%(i%3),SLICK,func(g):grasp(g,SKINS[i%3],.6,i%3))
		var a=i*TAU/6.+.5
		n.position=Vector3(sin(a)*(.5-.2*(i%2)),.42+.42*(i%2),cos(a)*(.5-.2*(i%2)))
		z.limbs.append(n)
	for k in 3:
		var n=Rig.add(z,z.torso,key+"slide%d"%k,SLICK,func(g):corpse(g,k+11))
		n.scale=Vector3.ONE*.9
		z.limbs.append(n)
	for s in [-1,1]:
		socket(z,45,s,Vector3(.5*s,.72,-.28),func(g):
			# Gas trapped in the pile glows through the skin.
			g.solid(Vector3.ZERO,Vector3(.4,.44,.4),"c9b24a",.6,Vector3(.2,0,-.3*s),10)
			g.solid(Vector3(.03*s,.06,0),Vector3(.3,.36,.3),"f2e07a",.6,Vector3(.2,0,-.3*s),9)
			for j in 6:g.rod(Vector3(cos(j)*.19,-.16,sin(j)*.19),Vector3(cos(j+.5)*.13,.17,sin(j+.5)*.13),.02,"7a3a2c",.5,5))

static func trot(z,a,run):
	var row=FRAME
	z.torso.position=Vector3(0,row[0]+.025*absf(sin(a))*run+.01*sin(z.breath),0)
	z.torso.rotation=Vector3(.05*sin(a*2.)*run,.05*sin(a)*run,.03*sin(a)*run)
	z.head.rotation=Vector3(.12+.07*sin(a*2.)*run,.14*sin(a*.31),.06*sin(a*.5))
	for i in 2:
		var side=i*2-1
		z.limbs[3+i].rotation=Vector3(.16+.08*sin(a*.7+i*2.),side*(.42+.12*sin(a*.37+i)),.08*sin(a*.6+i))
		z.limbs[5+i].rotation.x=.16+.09*sin(a*1.3+i*2.)
		var f=a+i*PI
		var h=a+(1-i)*PI
		z.arms[i].rotation=Vector3(.3-.5*sin(f)*run,0,.03*side)
		z.limbs[i].rotation=Vector3(-.6+.8*maxf(0.,cos(f))*run,0,0)
		z.thighs[i].rotation=Vector3(-.45-.5*sin(h)*run,0,0)
		z.calves[i].rotation=Vector3(.8+.7*maxf(0.,cos(h))*run,0,0)
	z.limbs[2].rotation.x=.14+.06*sin(z.breath*1.3)
	z.limbs[7].rotation=Vector3(.2+.1*sin(a),.4*sin(a*1.1),0)

static func crawl(z,a,run):
	z.torso.position=Vector3(0,.14+.05*absf(sin(a*.7))*run,0)
	z.torso.rotation=Vector3(.05+.05*sin(a*.7)*run,.05*sin(a*.4),.04*sin(a*.5))
	z.head.rotation=Vector3(-.1+.08*sin(a*.8),.2*sin(a*.4),.06*sin(a*.6))
	for i in 2:z.arms[i].rotation=Vector3(-.85+.5*sin(a*.7+i*PI)*(.3+run),0,(i*2-1)*.35)
	for i in 6:
		var turn=i*TAU/6.+.5
		z.limbs[i].rotation=Vector3(.75+.4*sin(a*(.9+.1*i)+i*2.),turn,.3*sin(a*.8+i))
	for k in 3:
		# The dead roll down its sides and are pulled up again.
		var turn=k*TAU/3.+a*.05
		var h=fposmod(a*.035+k*.37,1.)
		var r=.12+.46*h
		z.limbs[6+k].position=Vector3(sin(turn)*r,1.12-.8*h,cos(turn)*r-.05)
		z.limbs[6+k].rotation=Vector3(1.9+.3*sin(a*.6+k),turn,.6)

# Extra movement of the Alphas during their own blows, after alpha.gd.
static func blow(z,t,cast):
	if not cast:return
	var draw=smoothstep(0.,.5,t)*(1.-smoothstep(.68,.88,t))
	var go=smoothstep(.64,.8,t)
	if z.breed==KENNEL:
		z.torso.position.z-=.3*draw-.35*go
		z.torso.position.y-=.12*draw
		z.torso.rotation.x+=.14*draw-.1*go
		z.head.rotation.x-=.35*draw
		z.limbs[2].rotation.x+=.75*draw
		for i in 2:
			z.limbs[3+i].rotation.y=(i*2-1)*(.42+.35*draw-.25*go)
			z.limbs[5+i].rotation.x+=.7*maxf(draw,go*.5)
			z.arms[i].rotation.x-=.35*go
		return
	z.torso.rotation.x+=-.34*draw+.42*go*float(cast=="heave")
	z.torso.scale=Vector3(1.-.08*draw+.1*go,1.+.2*draw-.14*go,1.-.08*draw+.1*go)
	if t>=.97:z.torso.scale=Vector3.ONE
	z.head.rotation.x-=.4*draw
	for i in 2:z.arms[i].rotation=Vector3(-.85-1.9*draw-.5*go,0,(i*2-1)*(.35+.45*draw))
