extends RefCounted
# Bodies of the beasts and monsters (90-99). They stand on the shared skeleton
# (torso, head, arms, thighs, calves), so tearing apart, salvage and wreckage
# work as for everyone else. Forelegs are the arms, their shins are limbs 0, 1.
const Rig=preload("res://old/breed_rig.gd")
const FLESH=Rig.FLESH
const MEAT=Rig.MEAT
const CLOTH=Rig.CLOTH
const SLICK=Rig.SLICK
enum {HOUND=10,MASTIFF,RATS,TUSKER,BEAR,CENTIPEDE,SPIDER,MAW,STAG,BAT}
const SIZE=[1.12,1.3,1.05,1.32,1.42,1.12,1.18,1.42,1.26,1.2]
const BONE="d9cda6"
const GUM="6d1f22"
const DARK="231f1f"
const RAW="94342b"
# Four-legged frames: torso height, shoulder (from torso), hip (from ground), leg width.
const QUAD={
	HOUND:[.76,Vector3(.15,-.05,.36),Vector3(.13,.74,-.44),.8],
	MASTIFF:[.84,Vector3(.25,-.06,.42),Vector3(.2,.76,-.5),1.32],
	TUSKER:[.74,Vector3(.23,-.1,.36),Vector3(.2,.62,-.5),1.12],
	BEAR:[.98,Vector3(.31,-.08,.5),Vector3(.27,.84,-.56),1.75],
	STAG:[1.2,Vector3(.15,-.08,.4),Vector3(.15,1.16,-.46),.78]}

# --- shared shapes ----------------------------------------------------------
# A loft along Z. Rings: z, width, height, y.
static func spine(g,rings,col,sides=10,at=Vector3.ZERO):
	var old=g.frame
	g.frame=old*Transform3D(Basis(Vector3.RIGHT,PI*.5),at)
	g.loft(rings.map(func(r):return [r[0],r[1],r[2],-r[3],r[4] if r.size()>4 else 0.]),col,sides)
	g.frame=old

static func eye(g,p,r,col="ff9a2e"):
	g.solid(p,Vector3.ONE*r*2.1,DARK,.7,Vector3(.3,.2,.1),6)
	g.solid(p+Vector3(signf(p.x)*r*.5,r*.1,r*.62),Vector3.ONE*r*1.05,col,.8)

# Teeth round a muzzle that points along +Z.
static func teeth(g,c,wide,deep,n,length,up):
	for i in n:
		var a=lerpf(-1.45,1.45,float(i)/(n-1.))
		var at=c+Vector3(sin(a)*wide,0,cos(a)*deep)
		var l=length*(1.5 if absf(absf(a)-.62)<.24 else .75+.2*sin(i*2.3))
		g.rod(at,at+Vector3(sin(a)*.01,up*l,.012),.016+l*.05,BONE,.08,5)

static func ribs(g,x,y,from,to,n,drop=.24):
	for s in [-1,1]:
		for i in n:
			var z=lerpf(from,to,float(i)/maxf(1.,n-1.))
			var a=Vector3(x*.55*s,y+.13,z)
			var b=Vector3(x*1.04*s,y-.02,z+.02)
			var c=Vector3(x*.72*s,y-drop,z+.05)
			g.rod(a,b,.021,BONE,.95,5)
			g.rod(b,c,.02,Color(BONE).darkened(.08),.5,5)

static func bristles(g,rows,col,length,lean=-.12):
	for i in rows.size():
		for j in 3:
			var p=rows[i]+Vector3((j-1)*.045,0,.02*(j%2))
			g.rod(p,p+Vector3((j-1)*.05,length*(.7+.3*absf(sin(i*1.7+j))),lean),.02,Color(col).lightened(.05*(i%3)),.08,4)

static func flap(g,p,w,h,col,tilt):
	g.solid(p,Vector3(w,h,.022),col,.55,tilt,6)

static func chunk(g,p,size,col=RAW):
	g.solid(p,size,Color(col).darkened(.25),.8,Vector3(.2,p.z*3.,.1))
	g.solid(p*Vector3(1.05,1.02,1.),size*Vector3(1.05,.62,.62),col,.7,Vector3(.1,.4,p.x*2.))

# --- four legs ----------------------------------------------------------------
static func paw(g,p,w,col,claw):
	g.solid(p+Vector3(0,.035,.04)*w,Vector3(.14,.075,.2)*w,col,.8)
	for j in 3:
		var at=p+Vector3((j-1)*.045,.03,.12)*w
		g.solid(at,Vector3(.05,.055,.08)*w,Color(col).lightened(.05),.7)
		g.rod(at+Vector3(0,0,.03)*w,at+Vector3(0,-.02,.05+claw)*w,.014*w,BONE,.1,5)

static func hoof(g,p,w):
	for s in [-1,1]:g.solid(p+Vector3(.026*s,.04,.03)*w,Vector3(.05,.09,.11)*w,"2c2622",.7,Vector3(-.2,0,0),6)

static func legs(z,key,row,skin,meat,claw=.05,hooves=false):
	var w=row[3]
	var fore=(row[0]+row[1].y)*.523
	var hind=row[2].y*.543
	for i in 2:
		var s=i*2-1
		z.arms[i].position=row[1]*Vector3(s,1,1)
		Rig.put(z,z.arms[i],key+"fore%d"%i,MEAT,func(g):
			g.solid(Vector3(0,.0,-.01),Vector3(.17,.26,.24)*w,skin,.8,Vector3(.2,0,.12*s))
			g.rod(Vector3(0,.02,0),Vector3(0,-fore*.62,.01),.092*w,skin,.72,8)
			g.rod(Vector3(0,-fore*.55,.01),Vector3(0,-fore,0),.066*w,Color(meat),.85,8)
			g.rod(Vector3(.045*s*w,-.02,.05*w),Vector3(.03*s*w,-fore*.7,.045*w),.03*w,meat,.6,5)
			g.solid(Vector3(0,-fore,-.015),Vector3(.1,.1,.11)*w,Color(skin).darkened(.15),.8))
		var shin=Rig.add(z,z.arms[i],key+"shin%d"%i,MEAT,func(g):
			g.rod(Vector3.ZERO,Vector3(0,-fore*.9,0),.058*w,skin,.66,7)
			g.rod(Vector3(0,-.04,.03*w),Vector3(0,-fore*.8,.026*w),.022*w,BONE,.8,5)
			if hooves:hoof(g,Vector3(0,-fore,0),w*1.2)
			else:paw(g,Vector3(0,-fore,0),w,Color(skin).darkened(.12),claw))
		shin.position=Vector3(0,-fore,0)
		z.limbs.append(shin)
		z.thighs[i].position=row[2]*Vector3(s,1,1)
		Rig.put(z,z.thighs[i],key+"thigh%d"%i,MEAT,func(g):
			g.solid(Vector3(0,-.02,.02),Vector3(.2,.33,.33)*w,skin,.72,Vector3(-.2,0,.08*s))
			g.rod(Vector3(0,0,.01),Vector3(0,-hind*.66,0),.125*w,skin,.6,8)
			g.rod(Vector3(0,-hind*.58,0),Vector3(0,-hind*1.02,0),.078*w,meat,.9,8)
			g.rod(Vector3(.05*s*w,.02,.08*w),Vector3(.03*s*w,-hind*.75,.04*w),.034*w,meat,.6,5)
			g.solid(Vector3(0,-hind,0),Vector3(.1,.11,.12)*w,Color(skin).darkened(.15),.8))
		z.calves[i].position=Vector3(0,-hind,0)
		Rig.put(z,z.calves[i],key+"calf%d"%i,MEAT,func(g):
			# Down and back to the hock, then forward into the foot.
			var hock=Vector3(0,-hind*.52,-.1*w)
			g.rod(Vector3.ZERO,hock,.07*w,meat,.6,7)
			g.rod(hock,Vector3(0,-hind*.93,-.03),.045*w,skin,.85,7)
			g.solid(hock,Vector3(.08,.1,.1)*w,Color(skin).darkened(.15),.6)
			if hooves:hoof(g,Vector3(0,-hind,-.03),w*1.2)
			else:paw(g,Vector3(0,-hind,-.03),w,Color(skin).darkened(.12),claw))

# A jaw as its own node, always limb 2 of a four-legged body.
static func jaw(z,key,at,fn):
	var n=Rig.add(z,z.head,key+"jaw",MEAT,fn)
	n.position=at
	z.limbs.append(n)

static func tail(z,key,at,fn):
	var n=Rig.add(z,z.torso,key+"tail",MEAT,fn)
	n.position=at
	z.limbs.append(n)

static func hound(z):
	var skin="7d2b27"
	var hide="39292a"
	Rig.put(z,z.torso,"breed90/torso",MEAT,func(g):
		spine(g,[[-.6,.13,.16,.03],[-.5,.25,.28,.01],[-.32,.27,.32,.0],[-.12,.22,.26,.05],[.08,.31,.38,.0],[.28,.37,.47,-.03],[.44,.33,.42,.02],[.58,.24,.28,.12],[.7,.2,.22,.2]],skin,10)
		ribs(g,.185,.0,-.08,.3,6,.21)
		# What is left of the hide lies along the back and hangs off the flanks.
		spine(g,[[-.54,.1,.05,.12],[-.3,.17,.07,.15],[.0,.16,.07,.17],[.3,.24,.09,.2],[.55,.17,.09,.25]],hide,8)
		for s in [-1,1]:
			flap(g,Vector3(.17*s,-.02,-.4),.2,.24,hide,Vector3(.1,1.35*s,.25*s))
			flap(g,Vector3(.2*s,.12,.38),.2,.2,hide,Vector3(-.2,1.3*s,.3*s))
			g.solid(Vector3(.14*s,.05,.52),Vector3(.09,.2,.16),RAW,.7,Vector3(.6,0,.1*s))
		for i in 9:g.solid(Vector3(0,.17+.02*sin(i*.9)+.008*i,-.5+i*.115),Vector3(.042,.075,.05),BONE,.35,Vector3(-.35,0,0),6)
		bristles(g,[Vector3(0,.23,.2),Vector3(0,.25,.32),Vector3(0,.28,.44),Vector3(0,.31,.55)],DARK,.13)
		g.solid(Vector3(0,-.17,-.13),Vector3(.13,.09,.22),"5b1d20",.7))
	z.head.position=Vector3(0,.25,.7)
	Rig.put(z,z.head,"breed90/head",MEAT,func(g):
		spine(g,[[-.12,.2,.22,-.02],[.0,.25,.24,.02],[.1,.21,.2,.02],[.2,.14,.13,-.005],[.36,.105,.09,-.02],[.4,.07,.06,-.02]],skin,9)
		g.solid(Vector3(0,.1,.02),Vector3(.17,.07,.22),hide,.6)
		g.solid(Vector3(0,.0,.4),Vector3(.075,.055,.05),DARK,.8)
		spine(g,[[.12,.13,.03,-.055],[.36,.09,.03,-.06]],GUM,8)
		teeth(g,Vector3(0,-.055,.18),.058,.2,11,.055,-1.)
		for s in [-1,1]:
			eye(g,Vector3(.085*s,.055,.12),.027)
			g.solid(Vector3(.1*s,.17,-.05),Vector3(.075,.2,.05),hide,.15,Vector3(-.5,0,-.35*s),5)
			g.solid(Vector3(.085*s,.0,.1),Vector3(.06,.12,.14),RAW,.7,Vector3(.5,0,0))
			for j in 2:g.rod(Vector3(.05*s,-.05,.24+.05*j),Vector3(.054*s,-.17-.05*j,.25+.05*j),.008,"8e1a17",.3,4))
	legs(z,"breed90/",QUAD[HOUND],skin,"a5463a",.05)
	jaw(z,"breed90/",Vector3(0,-.06,.06),func(g):
		spine(g,[[-.04,.15,.08,-.02],[.12,.115,.065,-.035],[.3,.075,.045,-.035]],Color(skin).darkened(.12),8)
		spine(g,[[.0,.1,.02,.01],[.28,.06,.02,-.005]],GUM,6)
		teeth(g,Vector3(0,-.012,.12),.05,.17,10,.05,1.)
		g.rod(Vector3(0,.01,.1),Vector3(.02,-.0,.34),.024,"b3484a",.5,6))
	tail(z,"breed90/",Vector3(0,.05,-.58),func(g):
		var p=Vector3.ZERO
		for i in 6:
			var q=p+Vector3(.01*sin(i),.05-.018*i,-.1)
			g.rod(p,q,.034-.0045*i,skin if i%2 else hide,.85,6)
			g.solid(q+Vector3(0,.02,0),Vector3(.03,.04,.04),BONE,.4)
			p=q)

static func mastiff(z):
	var skin="6d4a46"
	var meat="94645a"
	Rig.put(z,z.torso,"breed91/torso",MEAT,func(g):
		spine(g,[[-.66,.24,.26,.0],[-.52,.42,.42,-.02],[-.25,.4,.42,-.0],[.0,.5,.54,-.02],[.25,.62,.66,.0],[.46,.6,.64,.05],[.64,.46,.48,.12],[.78,.36,.38,.14]],skin,11)
		# Bare muscle in bundles.
		for s in [-1,1]:
			for i in 5:g.rod(Vector3((.17+.02*i)*s,.2-.075*i,-.34+.03*i),Vector3((.25+.018*i)*s,.24-.08*i,.3),.05,meat if i%2 else "9c4a3d",.85,6)
			g.solid(Vector3(.26*s,.16,.44),Vector3(.2,.34,.34),meat,.7,Vector3(.4,0,-.25*s))
			for i in 3:g.rod(Vector3(.1*s,-.27,.05+.14*i),Vector3(.26*s,-.1,.02+.14*i),.018,BONE,.7,5)
		for i in 10:g.solid(Vector3(0,.2+.018*i,-.56+i*.125),Vector3(.07,.1+.008*i,.07),BONE,.25,Vector3(-.3,0,0),6)
		# Collar of a guard dog, grown into the neck.
		spine(g,[[.6,.53,.55,.12],[.7,.47,.49,.13]],"2e2a27",12)
		for i in 9:
			var a=i*TAU/9.
			var out=Vector3(cos(a),sin(a),0)
			g.rod(Vector3(0,.125,.65)+out*.24,Vector3(0,.125,.655)+out*.36,.034,"9a9a92",.05,6)
		for i in 5:g.solid(Vector3(.05+.03*i,-.18-.09*i,.68-.02*i),Vector3(.05,.1,.03 if i%2 else .06),"77776f",.9,Vector3(0,.2*i,.25)))
	z.head.position=Vector3(0,.17,.84)
	Rig.put(z,z.head,"breed91/head",MEAT,func(g):
		spine(g,[[-.14,.34,.34,-.01],[.02,.42,.38,.02],[.14,.36,.31,.02],[.24,.27,.2,-.0],[.36,.25,.17,-.01],[.42,.18,.12,-.01]],skin,10)
		for s in [-1,1]:
			g.solid(Vector3(.17*s,-.02,.05),Vector3(.13,.25,.2),meat,.75,Vector3(.2,0,.1*s))
			g.solid(Vector3(.1*s,-.06,.36),Vector3(.12,.13,.12),"7a332c",.7)
			eye(g,Vector3(.13*s,.085,.2),.03,"ffdf7a")
			g.solid(Vector3(.18*s,.17,-.02),Vector3(.06,.09,.09),"5b2824",.4,Vector3(-.3,0,-.5*s))
		g.solid(Vector3(0,.01,.43),Vector3(.12,.08,.06),DARK,.8)
		g.solid(Vector3(0,.18,.06),Vector3(.13,.07,.24),BONE,.6,Vector3(.12,0,0))
		spine(g,[[.14,.25,.04,-.09],[.38,.2,.04,-.09]],GUM,8)
		teeth(g,Vector3(0,-.09,.2),.11,.19,11,.075,-1.))
	legs(z,"breed91/",QUAD[MASTIFF],skin,meat,.05)
	jaw(z,"breed91/",Vector3(0,-.1,.02),func(g):
		spine(g,[[-.06,.32,.14,-.03],[.14,.29,.13,-.05],[.36,.22,.1,-.04],[.41,.14,.06,-.03]],"763229",9)
		spine(g,[[.04,.22,.03,.02],[.36,.16,.03,.01]],GUM,8)
		teeth(g,Vector3(0,.01,.18),.1,.19,11,.085,1.)
		for s in [-1,1]:g.rod(Vector3(.08*s,-.06,.34),Vector3(.085*s,-.2,.35),.012,"cfc7a0",.2,4))
	tail(z,"breed91/",Vector3(0,.08,-.64),func(g):
		g.rod(Vector3.ZERO,Vector3(0,.05,-.13),.05,skin,.7,7)
		g.solid(Vector3(0,.05,-.14),Vector3(.05,.06,.05),BONE,.5))

static func rat(g,k,at=Vector3.ZERO,yaw=0.):
	var old=g.frame
	g.frame=old*Transform3D(Basis(Vector3.UP,yaw),at)
	var fur=["4b4038","5d4b40","3b3634","6c5648"][k%4]
	spine(g,[[-.17,.06,.06,.075],[-.11,.15,.15,.09],[.0,.16,.17,.1],[.09,.11,.12,.1],[.15,.1,.1,.1],[.22,.05,.05,.085],[.25,.02,.02,.08]],fur,8)
	g.solid(Vector3(.0,.1,-.03),Vector3(.165,.07,.1),RAW if k%2 else "8b3b2c",.6,Vector3(0,0,.5 if k%3 else -.6))
	var p=Vector3(0,.07,-.17)
	for i in 4:
		var q=p+Vector3(.035*sin(i*1.8+k),-.012,-.075)
		g.rod(p,q,.015-.0028*i,"b98579",.8,5)
		p=q
	for s in [-1,1]:
		g.solid(Vector3(.045*s,.155,.11),Vector3(.05,.055,.02),"a9776b",.6,Vector3(-.2,0,-.3*s),6)
		g.solid(Vector3(.034*s,.115,.18),Vector3(.02,.02,.02),"ff5a38",.8)
		for zz in [-.1,.1]:g.rod(Vector3(.05*s,.07,zz),Vector3(.08*s,.0,zz+.035),.02,"a9776b",.5,5)
	g.rod(Vector3(0,.075,.23),Vector3(0,.045,.24),.011,BONE,.5,4)
	g.frame=old

static func rats(z):
	# A knot of rats grown together by the tails, and the loose ones round it.
	Rig.put(z,z.torso,"breed92/torso",SLICK,func(g):
		g.solid(Vector3(0,.08,0),Vector3(.34,.16,.32),"7a3a33",.6)
		for i in 5:rat(g,i,Vector3(sin(i*1.26)*.16,.05+.05*(i%2),cos(i*1.26)*.16),i*1.26)
		for i in 7:
			var a=i*.9
			g.rod(Vector3(sin(a)*.12,.2,cos(a)*.12),Vector3(sin(a+1.7)*.12,.24+.03*(i%2),cos(a+1.7)*.12),.018,"b98579",.8,5))
	z.head.position=Vector3(0,.12,.12)
	Rig.put(z,z.head,"breed92/head",SLICK,func(g):
		g.frame=Transform3D(Basis.from_scale(Vector3.ONE*1.5),Vector3.ZERO)
		rat(g,3))
	for i in 2:
		z.calves[i].visible=false
		Rig.put(z,z.arms[i],"breed92/rat0",SLICK,func(g):rat(g,0))
		Rig.put(z,z.thighs[i],"breed92/rat1",SLICK,func(g):rat(g,1))
	for i in 9:
		var k=i%4
		z.limbs.append(Rig.add(z,z.pivot,"breed92/rat%d"%k,SLICK,func(g):rat(g,k)))

static func tusker(z):
	var skin="5b463c"
	var hide="362b28"
	Rig.put(z,z.torso,"breed93/torso",MEAT,func(g):
		spine(g,[[-.72,.2,.24,.0],[-.6,.4,.44,-.02],[-.3,.5,.56,-.03],[.0,.56,.66,.0],[.26,.58,.78,.05],[.48,.5,.7,.05],[.66,.4,.5,.0]],skin,11)
		g.solid(Vector3(.0,-.27,-.05),Vector3(.38,.16,.8),"8a6a57",.7)
		for s in [-1,1]:
			chunk(g,Vector3(.25*s,-.02,-.3),Vector3(.1,.32,.34))
			for i in 3:g.rod(Vector3(.23*s,.12,-.4+.11*i),Vector3(.3*s,-.12,-.38+.11*i),.02,BONE,.8,5)
			g.solid(Vector3(.23*s,.12,.36),Vector3(.16,.44,.36),Color(skin).darkened(.1),.7,Vector3(.2,0,-.12*s))
			flap(g,Vector3(.27*s,-.12,.08),.24,.24,hide,Vector3(0,1.45*s,.2*s))
		bristles(g,range(9).map(func(i):return Vector3(0,.18+.032*i-.004*maxf(0,i-6)*i,-.52+i*.125)),"1f1a19",.2,-.09)
		# Fungus feeds on the rump.
		for i in 6:
			var p=Vector3(.17*sin(i*2.4),.2+.03*cos(i*1.7),-.48+.05*(i%3))
			g.rod(p,p+Vector3(.02,.09,0),.018,"c9bd98",.8,5)
			g.solid(p+Vector3(.02,.1,0),Vector3(.12,.05,.12),"9c6b3c" if i%2 else "8a8f4a",.35))
	z.head.position=Vector3(0,-.02,.68)
	Rig.put(z,z.head,"breed93/head",MEAT,func(g):
		spine(g,[[-.12,.4,.5,.02],[.04,.4,.46,.0],[.2,.29,.32,-.06],[.38,.2,.21,-.12],[.5,.17,.17,-.14]],skin,10)
		g.solid(Vector3(0,.18,.06),Vector3(.24,.1,.34),BONE,.55,Vector3(.3,0,0))
		g.solid(Vector3(0,-.14,.52),Vector3(.18,.17,.05),"8c5b4e",.9)
		for s in [-1,1]:
			g.solid(Vector3(.04*s,-.14,.55),Vector3(.04,.055,.02),DARK,.7)
			eye(g,Vector3(.155*s,.06,.2),.026,"ff7a3a")
			g.solid(Vector3(.2*s,.24,-.02),Vector3(.13,.2,.05),hide,.2,Vector3(-.4,0,-.7*s),5)
			var a=Vector3(.1*s,-.22,.36)
			var b=Vector3(.23*s,-.2,.5)
			var c=Vector3(.29*s,-.02,.58)
			g.rod(a,b,.05,BONE,.8,7)
			g.rod(b,c,.04,Color(BONE).lightened(.1),.65,7)
			g.rod(c,Vector3(.25*s,.15,.56),.026,Color(BONE).lightened(.15),.05,7)
			g.rod(Vector3(.09*s,-.2,.28),Vector3(.18*s,-.1,.34),.028,BONE,.1,6))
	legs(z,"breed93/",QUAD[TUSKER],skin,"79513f",.03,true)
	jaw(z,"breed93/",Vector3(0,-.2,.06),func(g):
		spine(g,[[-.04,.24,.13,-.02],[.2,.17,.09,-.04],[.4,.12,.06,-.04]],hide,8)
		teeth(g,Vector3(0,-.01,.2),.06,.18,8,.05,1.))
	tail(z,"breed93/",Vector3(0,.1,-.7),func(g):
		g.rod(Vector3.ZERO,Vector3(.02,-.02,-.14),.024,skin,.7,5)
		g.rod(Vector3(.02,-.02,-.14),Vector3(.0,-.2,-.18),.017,skin,.7,5)
		g.solid(Vector3(0,-.23,-.18),Vector3(.05,.1,.05),DARK,.3))

static func bear(z):
	var fur="4a3a30"
	var lit="66503f"
	Rig.put(z,z.torso,"breed94/torso",MEAT,func(g):
		spine(g,[[-.8,.34,.36,-.02],[-.66,.62,.62,-.02],[-.36,.72,.76,-.02],[-.02,.74,.8,.0],[.3,.8,.92,.05],[.56,.74,.86,.1],[.78,.54,.62,.12],[.92,.42,.46,.12]],fur,12)
		for s in [-1,1]:
			# One flank has rotted open.
			g.solid(Vector3(.33*s,.14,.52),Vector3(.24,.6,.5),lit,.7,Vector3(.25,0,-.2*s))
			g.solid(Vector3(.31*s,.0,-.54),Vector3(.2,.52,.42),lit,.7,Vector3(-.1,0,-.1*s))
			for i in 9:
				var p=Vector3((.34+.03*sin(i*2.))*s,.22-.09*(i%4),-.4+.11*i)
				g.solid(p,Vector3(.09,.2,.14),fur if i%2 else lit,.12,Vector3(.5,.1*i,.35*s),5)
		g.solid(Vector3(.35,-.03,.08),Vector3(.1,.44,.46),"5b1d1e",.8)
		for i in 5:
			g.rod(Vector3(.3,.22,-.1+.1*i),Vector3(.42,.02,-.09+.1*i),.028,BONE,.95,6)
			g.rod(Vector3(.42,.02,-.09+.1*i),Vector3(.33,-.24,-.06+.1*i),.026,BONE,.5,6)
		bristles(g,range(9).map(func(i):return Vector3(.05*sin(i*2.),.36+.022*i,-.55+i*.15)),"2c221e",.16,-.1)
		# Hunters tried.
		for i in 3:
			var p=Vector3(-.2+.13*i,.42,-.05+.2*i)
			g.rod(p-Vector3(0,.1,0),p+Vector3(-.07+.05*i,.42,-.18),.016,"8a6b43",.9,5)
			for d in [-1,1]:g.solid(p+Vector3(-.065+.05*i+.02*d,.38,-.165),Vector3(.05,.12,.012),"b04a35",.4,Vector3(.4,0,.2*d),4)
		for i in 4:g.solid(Vector3(-.36,.1-.1*i,.2+.03*i),Vector3(.03,.05,.3),"7d211d",.4,Vector3(.35,0,0)))
	z.head.position=Vector3(0,.14,.98)
	Rig.put(z,z.head,"breed94/head",MEAT,func(g):
		spine(g,[[-.16,.44,.46,.0],[.02,.52,.48,.03],[.16,.42,.38,.02],[.27,.27,.24,-.03],[.44,.23,.18,-.05],[.5,.15,.11,-.05]],fur,11)
		# The left half is skull.
		g.solid(Vector3(-.13,.08,.12),Vector3(.26,.28,.28),BONE,.7,Vector3(.1,0,.1))
		g.solid(Vector3(-.17,.08,.24),Vector3(.1,.1,.08),DARK,.8)
		g.solid(Vector3(-.17,.08,.27),Vector3(.045,.045,.04),"ff5d34",.8)
		eye(g,Vector3(.16,.09,.22),.03,"ffb84a")
		g.solid(Vector3(0,-.02,.52),Vector3(.13,.09,.06),DARK,.8)
		for s in [-1,1]:
			g.solid(Vector3(.21*s,.26,-.02),Vector3(.15,.15,.08),fur if s>0 else "2f2521",.6,Vector3(-.2,0,-.3*s))
			g.solid(Vector3(.2*s,-.1,.02),Vector3(.16,.26,.26),lit,.5,Vector3(.3,0,0))
		spine(g,[[.12,.27,.05,-.13],[.46,.18,.05,-.13]],GUM,8)
		teeth(g,Vector3(0,-.13,.24),.1,.23,11,.095,-1.))
	legs(z,"breed94/",QUAD[BEAR],fur,lit,.14)
	jaw(z,"breed94/",Vector3(0,-.13,.04),func(g):
		spine(g,[[-.06,.34,.16,-.04],[.18,.25,.12,-.06],[.44,.17,.08,-.05]],"3a2d26",9)
		spine(g,[[.04,.2,.03,.02],[.42,.12,.03,-.005]],GUM,8)
		teeth(g,Vector3(0,.0,.2),.085,.23,10,.09,1.)
		g.solid(Vector3(0,.03,.24),Vector3(.09,.03,.26),"9f4548",.7))
	tail(z,"breed94/",Vector3(0,.12,-.8),func(g):g.solid(Vector3(0,0,-.03),Vector3(.16,.16,.16),fur,.5))

static func stag(z):
	var skin="6b5541"
	var pale="a08a68"
	Rig.put(z,z.torso,"breed98/torso",MEAT,func(g):
		spine(g,[[-.62,.16,.2,.04],[-.52,.32,.36,.02],[-.28,.33,.38,.0],[-.02,.31,.42,-.01],[.24,.36,.5,-.02],[.44,.32,.46,.04],[.56,.23,.36,.14]],skin,10)
		g.solid(Vector3(0,-.22,.05),Vector3(.2,.1,.6),pale,.6)
		ribs(g,.18,.02,-.2,.26,7,.24)
		for s in [-1,1]:chunk(g,Vector3(.14*s,-.02,.02),Vector3(.08,.3,.4),"6d2a25")
		# Neck.
		g.rod(Vector3(0,.1,.44),Vector3(0,.44,.68),.17,skin,.66,9)
		g.rod(Vector3(0,.4,.65),Vector3(0,.64,.76),.115,Color(skin).darkened(.08),.85,9)
		for i in 5:g.solid(Vector3(0,.24+.09*i,.47+.045*i),Vector3(.05,.09,.07),BONE,.4,Vector3(-.7,0,0),6)
		Rig.weeds(g,Vector3(0,.26,.62),.24,6,.34)
		Rig.weeds(g,Vector3(0,.2,-.2),.36,8,.36,"6b7338")
		for i in 5:
			var p=Vector3(.12*sin(i*2.2),.2,-.42+.17*i)
			g.solid(p,Vector3(.12,.05,.14),"5f6f34",.5)
			g.rod(p,p+Vector3(.03*sin(i),.2,-.05),.018,"5a4630",.15,5))
	z.head.position=Vector3(0,.68,.8)
	Rig.put(z,z.head,"breed98/head",MEAT,func(g):
		spine(g,[[-.12,.2,.22,-.01],[.0,.24,.24,.0],[.14,.18,.18,-.02],[.32,.12,.12,-.055],[.42,.09,.08,-.065]],BONE,9)
		g.solid(Vector3(0,.03,-.06),Vector3(.25,.22,.16),skin,.7)
		g.solid(Vector3(0,-.05,.42),Vector3(.06,.05,.04),DARK,.8)
		spine(g,[[.05,.13,.03,-.1],[.38,.07,.03,-.12]],GUM,8)
		teeth(g,Vector3(0,-.1,.16),.055,.2,9,.055,-1.)
		for s in [-1,1]:
			g.solid(Vector3(.1*s,.035,.1),Vector3(.075,.085,.09),DARK,.8)
			g.solid(Vector3(.115*s,.035,.115),Vector3(.04,.04,.04),"9dff6a",.8)
			g.solid(Vector3(.17*s,.05,-.08),Vector3(.18,.07,.04),skin,.2,Vector3(0,.3*s,.3*s),5)
			# Antlers: a beam in three bends, a tine at each.
			var pts=[Vector3(.07*s,.12,-.04),Vector3(.24*s,.36,-.16),Vector3(.45*s,.58,-.13),Vector3(.52*s,.86,.02),Vector3(.44*s,1.05,.13)]
			for i in 4:g.rod(pts[i],pts[i+1],.043-.007*i,"b9a67c",.82,6)
			for i in 4:
				var p=pts[i].lerp(pts[i+1],.55)
				g.rod(p,p+Vector3(-.02*s,.2-.02*i,.24),.028-.003*i,BONE,.08,6)
				if i:g.rod(p,p+Vector3(.17*s,.16,-.1),.024,BONE,.08,6)
			# What the last runs left there.
			flap(g,Vector3(.4*s,.42,-.1),.13,.24,"8d3a30" if s>0 else "4c5a63",Vector3(.1,.4,.2*s)))
	legs(z,"breed98/",QUAD[STAG],skin,"8a4436",.03,true)
	jaw(z,"breed98/",Vector3(0,-.09,.02),func(g):
		spine(g,[[-.03,.14,.07,-.02],[.18,.09,.05,-.04],[.34,.06,.04,-.045]],"b8a77f",7)
		teeth(g,Vector3(0,-.01,.14),.04,.17,8,.045,1.))
	tail(z,"breed98/",Vector3(0,.1,-.6),func(g):g.solid(Vector3(0,-.05,-.03),Vector3(.09,.18,.07),pale,.4,Vector3(.4,0,0)))

# --- many legs -----------------------------------------------------------------
static func ringlet(g,k):
	var skin=["a7776a","96695f","b58675"][k%3]
	spine(g,[[-.25,.2,.17,.0],[-.16,.36,.27,.0],[.02,.4,.3,.01],[.17,.33,.25,.01],[.25,.22,.18,.0]],skin,10)
	# Plates of bone over the back, a human rib cage under the skin.
	for i in 2:g.solid(Vector3(0,.13,-.1+.18*i),Vector3(.34,.07,.2),"6f5a4a" if i else "7d6753",.6,Vector3(-.2,0,0))
	ribs(g,.19,.0,-.12,.14,3,.14)
	for s in [-1,1]:
		var a=Vector3(.17*s,-.03,.02)
		var b=Vector3(.42*s,.13,.07-.05*(k%2))
		var c=Vector3(.58*s,-.3,.05)
		g.solid(a,Vector3(.13,.13,.13),skin,.7)
		g.rod(a,b,.05,skin,.8,7)
		g.rod(b,c,.043,Color(skin).lightened(.06),.6,7)
		for j in 3:g.rod(c,c+Vector3((.03+.03*j)*s,-.04,.09-.07*j),.015,skin,.4,5)

static func centipede(z):
	Rig.put(z,z.torso,"breed95/torso",SLICK,func(g):
		ringlet(g,0)
		# The front rears up as a human chest.
		g.frame=Transform3D(Basis(Vector3.RIGHT,.0),Vector3(0,.08,.2))
		g.loft([[-.1,.34,.28,0],[.08,.38,.27,.05],[.26,.46,.28,.1],[.4,.4,.25,.12],[.5,.17,.17,.13]],"b58675",10)
		for s in [-1,1]:
			for j in 4:g.rod(Vector3(.2*s,.12+.075*j,.1),Vector3(.03*s,.08+.075*j,.24),.017,BONE,.7,5)
		g.solid(Vector3(0,.13,.2),Vector3(.16,.2,.05),"5b1d1e",.7))
	z.head.position=Vector3(0,.68,.36)
	Rig.put(z,z.head,"breed95/head",SLICK,func(g):
		g.loft([[-.12,.18,.2,.03],[-.02,.25,.29,.03],[.1,.28,.31,.0],[.2,.17,.2,-.02]],"c2947f",10)
		g.solid(Vector3(0,-.07,.17),Vector3(.15,.14,.07),"4d1518",.8)
		Rig.fangs(g,Vector3(0,-.02,.13),.06,.06,7,.05,-1.)
		for s in [-1,1]:
			eye(g,Vector3(.075*s,.07,.15),.026,"f3efc4")
			eye(g,Vector3(.115*s,.14,.1),.018,"f3efc4")
			# Mandibles.
			g.rod(Vector3(.1*s,-.09,.12),Vector3(.24*s,-.13,.27),.036,"4a2f28",.8,6)
			g.rod(Vector3(.24*s,-.13,.27),Vector3(.05*s,-.16,.42),.03,"2f1f1c",.05,6)
			for j in 3:g.rod(Vector3(.05*s,.19,.02),Vector3((.17+.06*j)*s,.36+.05*j,.22-.1*j),.012,"5a3a2f",.2,4))
	for i in 2:
		var s=i*2-1
		z.arms[i].position=Vector3(.22*s,.42,.3)
		Rig.put(z,z.arms[i],"breed95/arm%d"%i,SLICK,func(g):
			var e=Vector3(.14*s,-.26,.06)
			g.rod(Vector3.ZERO,e,.06,"b58675",.75,7)
			g.rod(e,Vector3(.04*s,-.42,.34),.045,"c2947f",.6,7)
			for j in 3:g.rod(Vector3(.04*s,-.42,.34),Vector3((.04+.05*(j-1))*s,-.52,.5),.018,"3a2925",.05,5))
		z.thighs[i].visible=false
	for j in 7:
		var k=j%3
		z.limbs.append(Rig.add(z,z.pivot,"breed95/seg%d"%(k if j<6 else 3),SLICK,func(g):
			ringlet(g,k)
			if j==6:
				for s in [-1,1]:
					g.rod(Vector3(.08*s,.02,-.22),Vector3(.2*s,.1,-.48),.035,"4a2f28",.7,6)
					g.rod(Vector3(.2*s,.1,-.48),Vector3(.1*s,.22,-.7),.024,"2f1f1c",.05,6)))

static func spider(z):
	var skin="a98a7c"
	Rig.put(z,z.torso,"breed96/torso",SLICK,func(g):
		spine(g,[[-.3,.2,.2,.03],[-.12,.42,.34,.02],[.12,.5,.36,.0],[.32,.4,.3,.02],[.44,.22,.2,.03]],skin,11)
		# Swollen abdomen full of eggs.
		g.solid(Vector3(0,.2,-.62),Vector3(.72,.66,.78),"b38a62",.62,Vector3(.35,0,0))
		g.solid(Vector3(0,.2,-.62),Vector3(.78,.36,.84),"9d6f55",.8,Vector3(.35,0,0))
		for i in 11:
			var a=i*2.4
			var p=Vector3(sin(a)*.32,.3+.18*cos(i*1.3),-.62+cos(a)*.34)
			g.solid(p,Vector3.ONE*(.12+.03*(i%3)),"e3c77a" if i%3 else "c9d26a",.7,Vector3(i,.3,0))
		for i in 6:g.solid(Vector3(0,.2,-.2+.1*i),Vector3(.06,.09,.06),BONE,.4,Vector3(-.3,0,0),6)
		ribs(g,.24,.0,-.1,.26,5,.16)
		for s in [-1,1]:g.solid(Vector3(.1*s,-.14,.1),Vector3(.16,.1,.3),RAW,.7))
	z.head.position=Vector3(0,.05,.5)
	Rig.put(z,z.head,"breed96/head",SLICK,func(g):
		# A human head hung upside down.
		g.loft([[-.17,.15,.19,-.0],[-.08,.27,.3,.0],[.03,.28,.3,.02],[.12,.2,.22,.04],[.17,.12,.12,.05]],"c5a392",10)
		g.solid(Vector3(0,.09,.15),Vector3(.15,.1,.08),"4d1518",.8)
		Rig.fangs(g,Vector3(0,.06,.12),.06,.07,7,.06,1.)
		for i in 6:
			var s=-1 if i%2 else 1
			eye(g,Vector3((.05+.03*(i/2))*s,-.03-.045*(i/2),.15-.025*(i/2)),.024-.004*(i/2),"ff3f2b")
		for i in 7:g.rod(Vector3(-.09+.03*i,-.15,-.02),Vector3(-.11+.036*i,-.36-.04*(i%3),.02),.014,"2c2422",.3,4)
		for s in [-1,1]:
			g.rod(Vector3(.1*s,.1,.1),Vector3(.17*s,.02,.28),.035,"3b2824",.8,6)
			g.rod(Vector3(.17*s,.02,.28),Vector3(.07*s,-.14,.36),.026,"241817",.05,6))
	var leg=func(g):
		# Hip, a high knee, then a spike of bone to the ground.
		g.solid(Vector3(.02,0,0),Vector3(.16,.16,.16),skin,.7)
		g.rod(Vector3.ZERO,Vector3(.46,.42,0),.066,skin,.72,7)
		g.solid(Vector3(.46,.42,0),Vector3(.11,.12,.11),"7d5f55",.7)
		g.rod(Vector3(.46,.42,0),Vector3(.82,-.1,0),.05,"b99787",.6,7)
		g.rod(Vector3(.8,-.07,0),Vector3(.98,-.6,0),.034,BONE,.06,6)
		for i in 4:g.rod(Vector3(.5+.08*i,.36-.12*i,0),Vector3(.56+.09*i,.46-.12*i,.03*(i%2*2-1)),.011,DARK,.1,4)
		g.solid(Vector3(.2,.2,.03),Vector3(.18,.06,.06),RAW,.6,Vector3(0,0,.74))
	for i in 2:
		z.thighs[i].visible=false
		z.arms[i].position=Vector3(.17*(i*2-1),.02,.3)
		Rig.put(z,z.arms[i],"breed96/leg",SLICK,leg)
	for i in 6:
		var n=Rig.add(z,z.torso,"breed96/leg",SLICK,leg)
		n.position=Vector3(.2*(i%2*2-1),.02,.16-.16*(i/2))
		z.limbs.append(n)

static func maw(z):
	var skin="9a5a4c"
	Rig.put(z,z.torso,"breed97/torso",MEAT,func(g):
		# A belly that is one lower jaw.
		g.loft([[-.2,.5,.44,0],[-.05,.82,.7,.0],[.14,.98,.86,.03],[.3,1.0,.9,.05],[.36,.88,.78,.05]],skin,12)
		g.loft([[.3,.78,.68,.05],[.375,.8,.7,.05]],GUM,12)
		teeth(g,Vector3(0,.33,.05),.42,.38,17,.2,1.)
		teeth(g,Vector3(0,.33,.05),.33,.29,12,.13,1.)
		for i in 10:
			var a=i*2.4
			g.solid(Vector3(sin(a)*.42,.02+.1*sin(i*1.9),cos(a)*.37),Vector3(.16,.15,.16),"b57462" if i%2 else "7c4238",.6,Vector3(i,0,.4))
		for s in [-1,1]:
			for i in 3:g.rod(Vector3(.16*s+.09*i*s,-.06,.36-.05*i),Vector3(.2*s+.1*i*s,.2,.43-.07*i),.024,"c98d78",.5,5))
	z.head.position=Vector3(0,.36,-.32)
	Rig.put(z,z.head,"breed97/head",MEAT,func(g):
		g.frame=Transform3D(Basis.IDENTITY,Vector3(0,0,.35))
		g.loft([[.0,.92,.84,.0],[.12,1.02,.94,.0],[.32,.92,.84,-.03],[.5,.62,.58,-.06],[.6,.3,.28,-.08]],skin,12)
		g.loft([[-.02,.72,.66,.0],[.05,.78,.7,.0]],GUM,12)
		teeth(g,Vector3(0,.02,.0),.42,.4,17,.22,-1.)
		# Small eyes in a brow, and the faces it has swallowed.
		for i in 5:eye(g,Vector3(-.24+.12*i,.4+.05*sin(i*1.6),.36-.05*absf(i-2.)),.036 if i%2 else .05,"ffb03a")
		for i in 3:
			var a=[-1.9,1.9,3.1][i]
			var p=Vector3(sin(a)*.4,.3,cos(a)*.37)
			g.solid(p,Vector3(.24,.3,.2),"c39079",.7,Vector3(0,a,0))
			var out=Vector3(sin(a),0,cos(a))
			for d in [-1,1]:g.solid(p+out*.1+out.cross(Vector3.UP)*.05*d+Vector3.UP*.04,Vector3(.045,.05,.045),DARK,.8)
			g.solid(p+out*.1-Vector3.UP*.07,Vector3(.07,.08,.07),DARK,.8)
		for i in 8:
			var a=i*.8
			g.rod(Vector3(sin(a)*.2,.54,-.06+cos(a)*.18),Vector3(sin(a)*.28,.68+.04*(i%2),-.08+cos(a)*.26),.03,BONE,.06,5))
	z.limbs.append(Rig.add(z,z.torso,"breed97/tongue",SLICK,func(g):
		var p=Vector3.ZERO
		for i in 7:
			var q=p+Vector3(.03*sin(i*1.4),.06-.035*i,.13)
			g.rod(p,q,.1-.009*i,"b84a52" if i%2 else "a53f48",.92,8)
			g.solid(q-Vector3(0,.05,0),Vector3(.06,.05,.05),"d98a86",.6)
			p=q))
	z.limbs[0].position=Vector3(0,.36,.02)
	for i in 2:
		var s=i*2-1
		z.arms[i].position=Vector3(.48*s,.16,.12)
		Rig.put(z,z.arms[i],"breed97/arm%d"%i,MEAT,func(g):Rig.arm(g,s,"8b4d41",skin,.86,.1))
		z.thighs[i].position=Vector3(.25*s,.74,0)
		Rig.put(z,z.thighs[i],"breed97/thigh",MEAT,func(g):
			g.loft([[-.42,.2,.22,.02],[-.25,.29,.33,0],[-.04,.36,.4,0],[.08,.26,.3,0]],skin,9))
		z.calves[i].position=Vector3(0,-.4,0)
		Rig.put(z,z.calves[i],"breed97/calf",MEAT,func(g):
			g.loft([[-.3,.22,.24,.02],[-.12,.23,.26,0],[.04,.2,.22,0]],"8b4d41",9)
			g.solid(Vector3(0,-.31,.07),Vector3(.3,.1,.4),"7c4238",.75)
			for j in 4:g.rod(Vector3(-.105+.07*j,-.31,.25),Vector3(-.12+.08*j,-.335,.34),.026,BONE,.1,5))

static func bat(z):
	var skin="70504a"
	Rig.put(z,z.torso,"breed99/torso",SLICK,func(g):
		spine(g,[[-.5,.1,.1,-.02],[-.36,.22,.2,-.01],[-.12,.28,.27,.0],[.12,.4,.36,.0],[.28,.36,.32,.02],[.4,.2,.2,.05]],skin,10)
		ribs(g,.2,-.02,-.1,.22,5,.15)
		for i in 8:g.solid(Vector3(0,.13+.012*i,-.4+.09*i),Vector3(.045,.08,.045),BONE,.35,Vector3(-.3,0,0),6)
		for s in [-1,1]:
			g.solid(Vector3(.17*s,.09,.22),Vector3(.18,.2,.2),"83605a",.7)
			bristles(g,[Vector3(.08*s,.16,.2),Vector3(.1*s,.15,.1)],DARK,.12))
	z.head.position=Vector3(0,.1,.44)
	Rig.put(z,z.head,"breed99/head",SLICK,func(g):
		spine(g,[[-.08,.2,.2,.0],[.04,.25,.25,.02],[.15,.2,.2,.0],[.24,.1,.1,-.02]],"8a675d",9)
		g.solid(Vector3(0,.05,.23),Vector3(.09,.1,.04),"5b3b36",.5)
		spine(g,[[.06,.15,.07,-.09],[.2,.09,.05,-.09]],GUM,8)
		teeth(g,Vector3(0,-.06,.1),.055,.12,9,.06,-1.)
		for s in [-1,1]:
			eye(g,Vector3(.08*s,.06,.15),.022,"ff8a3a")
			# Ears as big as the head.
			g.solid(Vector3(.13*s,.22,-.02),Vector3(.15,.34,.035),skin,.12,Vector3(-.2,.3*s,-.35*s),6)
			g.solid(Vector3(.128*s,.2,.005),Vector3(.09,.25,.03),"b07a6a",.12,Vector3(-.2,.3*s,-.35*s),6))
	for i in 2:
		var s=i*2-1
		z.arms[i].position=Vector3(.17*s,.08,.2)
		Rig.put(z,z.arms[i],"breed99/wing%d"%i,SLICK,func(g):
			var elbow=Vector3(.42*s,.12,.16)
			var wrist=Vector3(.86*s,.05,.3)
			g.rod(Vector3.ZERO,elbow,.05,skin,.7,7)
			g.rod(elbow,wrist,.038,skin,.7,7)
			g.rod(wrist,wrist+Vector3(.03*s,.06,.13),.022,BONE,.08,5)
			var tips=[Vector3(1.62*s,-.02,.16),Vector3(1.5*s,-.08,-.28),Vector3(1.14*s,-.1,-.56),Vector3(.62*s,-.08,-.62),Vector3(.08*s,-.04,-.56)]
			for t in 3:g.rod(wrist,tips[t],.022,"8a675d",.3,5)
			g.rod(elbow,tips[3],.018,"8a675d",.3,5)
			var roots=[wrist,wrist,wrist.lerp(elbow,.8),elbow]
			for t in 4:
				# The skin sags between the fingers and is torn at the hem.
				var a=tips[t]
				var b=tips[t+1]
				var hem=(a+b)*.5
				hem=hem.lerp(roots[t],.2)-Vector3(0,.03,0)
				var next=roots[t+1] if t<3 else Vector3.ZERO
				for tri in [[roots[t],a,hem],[roots[t],hem,b],[roots[t],b,next]]:
					var c=Color("97604f").lightened(.06*(t%2))
					g.tri(tri[0],tri[1],tri[2],c)
					g.tri(tri[0],tri[2],tri[1],c.darkened(.12))
				g.rod(roots[t],hem,.008,"6d2a28",.4,4))
		z.thighs[i].position=Vector3(.09*s,0,-.34)
		Rig.put(z,z.thighs[i],"breed99/leg",SLICK,func(g):
			g.rod(Vector3.ZERO,Vector3(0,-.2,-.07),.045,skin,.6,6)
			g.rod(Vector3(0,-.2,-.07),Vector3(0,-.36,.03),.028,skin,.8,6)
			for j in 3:g.rod(Vector3(0,-.36,.03),Vector3((j-1)*.05,-.44,.1),.014,BONE,.1,5))
		z.calves[i].visible=false

static func dress(z,id):
	z.breed=id-80
	z.torso.scale=Vector3.ONE
	z.head.scale=Vector3.ONE
	z.scale=Vector3.ONE*SIZE[id-90]
	var skin=load("res://old/pelt.gd")
	Rig.bare=skin.on and skin.BEASTS.has(id)
	[hound,mastiff,rats,tusker,bear,centipede,spider,maw,stag,bat][id-90].call(z)
	if Rig.bare:skin.cover(z,skin.BEASTS[id])
	Rig.bare=false
	pose(z,0.,0.)

# --- movement -------------------------------------------------------------------
static func pose(z,dt,speed):
	var s=z.get_meta("breed") if z.has_meta("breed") else {}
	z.run_cycle+=dt*(3.4+speed*2.2)
	var a=z.run_cycle
	z.follow(s,dt)
	var cast=z.move
	var t=z.move_t
	var draw=z.move_draw
	var go=z.move_go
	var run=clampf(speed*.32,0.,1.)
	z.pivot.position=Vector3.ZERO
	z.pivot.rotation=Vector3.ZERO
	z.torso.position.x=0.
	z.torso.position.z=0.
	if QUAD.has(z.breed):four(z,s,a,run,cast,t,draw,go)
	else:
		match z.breed:
			RATS:swarm(z,s,a,run,draw,go)
			CENTIPEDE:crawl(z,s,a,run,draw,go)
			SPIDER:skitter(z,a,run,cast,t,draw,go)
			MAW:gape(z,s,a,run,draw,go)
			BAT:flap_wings(z,a,cast,t,draw,go)
	# Whatever came down with the last move settles on its legs.
	if z.move_land>0. and z.breed!=BAT:
		z.torso.position.y-=.11*z.move_land
		z.head.rotation.x+=.22*z.move_land

static func four(z,s,a,run,cast,t,draw,go):
	var row=QUAD[z.breed]
	var hip=row[2]
	var air=sin(PI*clampf((t-.62)/.38,0.,1.)) if cast=="pounce" else 0.
	var rear=(1.05*draw if cast=="maul" else 0.)-(.18*go if cast=="maul" else 0.)
	var charging=go if cast in ["gore","charge","gallop"] else 0.
	var dazed=smoothstep(.9,1.4,s.get("rest",0.))
	run=0. if z.flesh else maxf(run,charging)
	var phase=a*(1.+.6*charging)
	var tilt=-rear+.05*sin(phase*2.)*run+.14*draw*float(cast!="maul")-.32*air
	var low=-.12*draw*float(cast!="maul")-.07*dazed
	z.pivot.position.y=air*.85
	z.torso.rotation=Vector3(tilt,.05*sin(phase)*run,.035*sin(phase)*run)
	# The body turns about its hips, so rearing lifts the chest.
	var back=Vector3(0,row[0]-hip.y,-hip.z)
	z.torso.position=Vector3(0,hip.y,hip.z)+Basis(Vector3.RIGHT,tilt)*back+Vector3(0,low+.025*absf(sin(phase))*run+.008*sin(z.breath),0)
	var bite=(.55*draw if cast!="maul" else .7*draw)+.35*air
	z.limbs[2].rotation.x=.1+.05*sin(z.breath*1.3)+bite
	var nod={HOUND:.12,MASTIFF:.12,TUSKER:.25,BEAR:.18,STAG:.3}[z.breed]
	z.head.rotation=Vector3(nod-tilt*.6+.07*sin(phase*2.)*run-.3*bite+(.55*maxf(draw,charging) if cast in ["gore","gallop"] else 0.)+.35*dazed,.1*sin(a*.31)*(1.-run)+.2*sin(a*2.)*dazed,.06*sin(a*.5))
	z.limbs[3].rotation=Vector3(.25*run+.12*sin(a),.35*sin(a*1.3),0)
	for i in 2:
		var side=i*2-1
		var f=phase+i*PI
		var h=phase+(1-i)*PI+.5*charging
		var reach=.62*run
		var swing=sin(f)*reach
		var lift=maxf(0.,cos(f))*run
		z.arms[i].rotation=Vector3(.3-swing-tilt*.85-1.15*air-.5*rear+low*.8+(.9*sin(t*30.+i)*0.),0,.03*side)
		z.limbs[i].rotation=Vector3(-.6+.9*lift+.7*air-low*2.4,0,0)
		if cast=="maul":
			# Up on the hind legs, then both paws come down one after the other.
			z.arms[i].rotation=Vector3(lerpf(.3,-1.5-.35*i,maxf(draw,go*.6))+1.1*go*(1. if i else .7),0,side*(.35*draw-.25*go))
			z.limbs[i].rotation.x=-.5-.3*draw
		swing=sin(h)*reach
		lift=maxf(0.,cos(h))*run
		z.thighs[i].rotation=Vector3(-.45-swing+.9*air-low*1.6,0,0)
		z.calves[i].rotation=Vector3(.8+.75*lift+.35*air+low*-2.6,0,0)

static func swarm(z,s,a,run,draw,go):
	var left=clampf(float(z.health)/maxf(1.,z.vitality),0.,1.)
	z.torso.position.y=.05+.04*absf(sin(a))+.16*draw
	z.torso.rotation=Vector3(.08*sin(a*1.4),a*.12,.08*cos(a*1.1))
	z.head.rotation=Vector3(-.3+.2*sin(a*1.7)-.4*draw,-a*.12,0)
	var spread=1.-.5*draw+.75*go
	var list=z.limbs+z.thighs+z.arms
	for i in list.size():
		var n=list[i]
		var turn=i*2.4+.35*sin(a*.23+i)
		var r=(.34+.42*fposmod(i*.618,1.)+.05*sin(a*.7+i*2.))*spread
		var p=Vector3(sin(turn)*r,.1*maxf(0.,sin(a*1.5+i*1.9))*(.35+run)+.3*go*absf(sin(i*3.)),cos(turn)*r)
		if n.get_parent()==z.torso:p=z.torso.basis.inverse()*(p-z.torso.position)
		n.position=p
		n.rotation=Vector3(-.2*sin(a*1.5+i*1.9),.5*sin(a*.6+i*1.3)*(1.-.5*run)+(turn+PI if draw>.1 else 0.),0)
		if n.get_parent()==z.torso:n.rotation.y-=z.torso.rotation.y
		# The heap thins out as it takes damage.
		n.visible=i<ceili(list.size()*(.2+.8*left))

static func crawl(z,s,a,run,draw,go):
	var gait=.35+.65*run
	z.torso.position=Vector3(.1*sin(a*.9)*gait,.4+.12*draw,0)
	z.torso.rotation=Vector3(-.12-.5*draw+.75*go,.22*cos(a*.9)*gait,.1*sin(a*1.8)*gait)
	z.head.rotation=Vector3(.1-.4*draw-.35*go,.2*sin(a*.6),.14*sin(a*.5))
	for i in 2:z.arms[i].rotation=Vector3(-.5-.9*draw+.5*go+.2*sin(a*1.3+i*PI),0,(i*2-1)*(.1+.5*draw-.3*go))
	var keep=s.get("rings",7)
	var last=Vector3(z.torso.position.x,0,-.1)
	for j in z.limbs.size():
		var n=z.limbs[j]
		# Each ring follows the one before, so a wave runs down the body.
		var x=.24*sin(a*.9-(j+1)*.75)*gait+.1*(j+1)*sin(a*.21)*.35
		var at=Vector3(x,.34+.045*sin(a*1.8-j*1.1)*gait,-.42*(j+1))
		n.position=at
		n.rotation=Vector3(0,atan2(last.x-at.x,last.z-at.z),.2*sin(a*1.8-j*1.5)*gait)
		n.visible=j<keep-1 or j==6 and keep==7
		last=at

static func skitter(z,a,run,cast,t,draw,go):
	var air=sin(PI*clampf((t-.62)/.38,0.,1.)) if cast=="pounce" else 0.
	z.pivot.position.y=1.1*air
	z.torso.position.y=.62-.16*draw+.03*sin(a*2.)*run+.012*sin(z.breath)
	z.torso.rotation=Vector3((.3 if cast=="web" else -.18)*draw-.35*air,.04*sin(a),.05*sin(a*.7))
	if cast=="web":z.torso.rotation.x-=.5*go
	z.head.rotation=Vector3(.15*sin(a*.7)-.2*draw,.2*sin(a*.4),.25*sin(a*.33))
	var list=z.arms+z.limbs
	for i in list.size():
		var side=i%2*2-1
		var rank=i/2
		var f=a*1.5+rank*PI*.5+(i%2)*PI
		var yaw=[.95,.35,-.2,-.8][rank]
		var n=list[i]
		var lift=maxf(0.,cos(f))*run
		var y=yaw+.34*sin(f)*run+(.35*draw if rank==0 else 0.)
		var up=.42*lift+.22*draw*float(rank>0)+(1.05*draw+.3*go if rank==0 else 0.)-.45*air
		n.rotation=Vector3(0,(-y if side>0 else PI+y),up)

static func gape(z,s,a,run,draw,go):
	var open=maxf(draw,smoothstep(0.,.25,1.-absf(s.get("gape",0.)-.5)*2.) if s.has("gape") else 0.)
	z.torso.position.y=.86+.03*sin(a)*run+.012*sin(z.breath)
	z.torso.rotation=Vector3(.06-.1*open+.45*go,.05*sin(a),.09*sin(a)*run)
	z.head.rotation=Vector3(-.12-.05*sin(z.breath*1.2)-.95*open+.2*go,0,.03*sin(a))
	z.limbs[0].rotation=Vector3(-.1-.25*open+.1*sin(a*2.),.25*sin(a*(1.+3.*open)),0)
	z.limbs[0].scale=Vector3(1,1,.7+.75*open)
	for i in 2:
		var side=i*2-1
		z.arms[i].rotation=Vector3(-.5-.7*open+.3*sin(a+i*PI)*run,0,side*(.3+.4*open))
		var f=a+i*PI
		z.thighs[i].rotation=Vector3(-.12-.45*sin(f)*run,0,0)
		z.calves[i].rotation=Vector3(.12+.6*maxf(0.,cos(f))*run,0,0)

static func flap_wings(z,a,cast,t,draw,go):
	var dive=go*(1.-smoothstep(.93,1.,t)) if cast=="swoop" else 0.
	var beat=sin(a*2.1)
	z.torso.position.y=1.55+.1*sin(a*2.1+1.6)+.45*draw-1.*dive
	z.torso.rotation=Vector3(-.5-.3*draw+.75*dive,.06*sin(a*.5),.1*sin(a*.7))
	z.head.rotation=Vector3(.4+.2*draw-.45*dive,.15*sin(a*.6),0)
	for i in 2:
		var side=i*2-1
		z.arms[i].rotation=Vector3(0,side*(.15+.75*dive),side*(.12+.62*beat*(1.-dive)+.3*draw))
		z.thighs[i].position=Vector3(.09*side,z.torso.position.y-.14,-.3)
		z.thighs[i].rotation=Vector3(.7+.15*sin(a+i)-1.3*dive,0,0)

# The last pose. reactions_body.gd rolls the whole body over, this folds it.
static func lie(z,u):
	var fold=smoothstep(.1,.9,u)
	# A limb that was shot off flies on its own and is freed when it lands.
	var on=func(n):return is_instance_valid(n) and z.is_ancestor_of(n)
	if QUAD.has(z.breed):
		for i in 2:
			if not [z.arms[i],z.thighs[i],z.limbs[i],z.calves[i]].all(on):continue
			z.arms[i].rotation=z.arms[i].rotation.lerp(Vector3(-.35-.3*i,0,(i*2-1)*.1),fold*.3)
			z.thighs[i].rotation=z.thighs[i].rotation.lerp(Vector3(.1+.3*i,0,(i*2-1)*.1),fold*.3)
			z.limbs[i].rotation.x=lerpf(z.limbs[i].rotation.x,-.2,fold*.3)
			z.calves[i].rotation.x=lerpf(z.calves[i].rotation.x,.4,fold*.3)
		if on.call(z.limbs[2]):z.limbs[2].rotation.x=lerpf(z.limbs[2].rotation.x,.75,fold*.3)
		return
	z.rotation.x=0.
	z.rotation.z=0.
	match z.breed:
		RATS:
			z.torso.position.y=.02
			for n in (z.limbs+z.thighs+z.arms).filter(on):n.rotation.z=lerpf(n.rotation.z,PI*.5,fold*.3)
		CENTIPEDE:
			z.torso.position.y=lerpf(z.torso.position.y,.16,fold*.3)
			z.torso.rotation.x=lerpf(z.torso.rotation.x,.9,fold*.3)
			for j in z.limbs.size():
				if not on.call(z.limbs[j]):continue
				z.limbs[j].position.y=lerpf(z.limbs[j].position.y,.17,fold*.3)
				z.limbs[j].rotation.z=lerpf(z.limbs[j].rotation.z,PI if j%2 else .3,fold*.2)
		SPIDER:
			# On its back with the legs drawn in.
			z.torso.position.y=lerpf(z.torso.position.y,.42,fold*.3)
			z.torso.rotation.z=lerpf(z.torso.rotation.z,PI*.94,fold*.3)
			for n in (z.arms+z.limbs).filter(on):n.rotation.z=lerpf(n.rotation.z,1.05,fold*.25)
		MAW:
			z.torso.position.y=lerpf(z.torso.position.y,.3,fold*.3)
			z.torso.rotation.x=lerpf(z.torso.rotation.x,.35,fold*.3)
			if on.call(z.head):z.head.rotation.x=lerpf(z.head.rotation.x,.1,fold*.3)
			for i in 2:
				if not on.call(z.thighs[i]):continue
				z.thighs[i].rotation=z.thighs[i].rotation.lerp(Vector3(-1.45,.0,(i*2-1)*.5),fold*.3)
				z.thighs[i].position.y=lerpf(z.thighs[i].position.y,.28,fold*.3)
		BAT:
			z.torso.position.y=lerpf(z.torso.position.y,.14,fold*.4)
			z.torso.rotation.x=lerpf(z.torso.rotation.x,.05,fold*.3)
			for i in 2:
				if not on.call(z.arms[i]) or not on.call(z.thighs[i]):continue
				z.arms[i].rotation=z.arms[i].rotation.lerp(Vector3(0,(i*2-1)*.35,(i*2-1)*-.05),fold*.3)
				z.thighs[i].position.y=lerpf(z.thighs[i].position.y,.12,fold*.4)
				z.thighs[i].rotation.x=lerpf(z.thighs[i].rotation.x,1.5,fold*.3)
