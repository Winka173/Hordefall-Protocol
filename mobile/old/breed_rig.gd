extends RefCounted
# Bodies of the drowned (80-84) and the fused (85-89). They keep the shared
# skeleton, so falling, tearing apart and salvage work as for everyone else.
const Geo=preload("res://old/geometry.gd")
const FLESH=Geo.Paint.BODY+Geo.Paint.HOST
const MEAT=Geo.Paint.BODY+Geo.Paint.MUTATION
const CLOTH=Geo.Paint.BURLAP
const STEEL=Geo.Paint.MACHINE
const SLICK=Geo.Paint.BODY+Geo.Paint.GROWTH
const SIZE=[1.16,1.2,1.22,1.24,1.18,1.36,1.12,1.2,1.14,1.22]
# Six of the ten are men in heavy gear, so their frames differ on purpose.
const FRAME=[Vector3(1.12,1.04,1.1),Vector3.ONE,Vector3(1.16,.94,1.16),Vector3.ONE,Vector3(.9,1.14,.9),Vector3(1.12,1.02,1.1),Vector3(.92,.94,.92),Vector3(.86,1.2,.86),Vector3(1.04,.88,1.04),Vector3(1.24,.86,1.24)]
const IRON="4d5356"
const DARK="24282b"
const BRASS="b58a3f"
const RUST="8b4b2c"
const WEED="58702f"
const SHELL="cbc1a4"
const PALE="93aaa0"
const DEEP="3f5e5c"
const GLOW="9ff7dd"
const HOT="ffb14a"
const ARC="a5f3ff"

# Set while a beast is dressed that wears one skin: its joints stay bare.
static var bare=false
static func put(z,node,key,paint,fn):
	if bare:return node
	var id=str(z.kind)+key
	if not z.models.has(id):
		var g=Geo.new()
		g.soft=preload("res://old/flesh.gd").on
		fn.call(g)
		z.models[id]=g.mesh(paint)
	node.mesh=z.models[id]
	node.set_meta("salvage",["body",id])
	return node

static func add(z,parent,key,paint,fn):
	var node=MeshInstance3D.new()
	parent.add_child(node)
	return put(z,node,key,paint,fn)

# --- shared details -------------------------------------------------------
static func hose(g,points,r,col,rib=""):
	for i in points.size()-1:
		g.rod(points[i],points[i+1],r,col,.96,6)
		if rib:g.solid(points[i+1],Vector3.ONE*r*2.5,rib,.9,Vector3(0,i,.4),6)

static func weeds(g,p,span,n,length,col=WEED):
	for i in n:
		var x=span*(float(i)/maxf(1.,n-1.)-.5)
		var top=p+Vector3(x,.02*sin(i*2.7),.02*cos(i*3.1))
		var mid=top+Vector3(.03*sin(i*1.9),-length*(.5+.12*sin(i*2.3)),.035*cos(i*1.3))
		var end=mid+Vector3(.045*sin(i*3.3),-length*(.42+.2*cos(i*1.7)),.02)
		g.rod(top,mid,.026,Color(col).darkened(.09*(i%3)),.86,4)
		g.rod(mid,end,.023,Color(col).lightened(.07*(i%2)),.12,4)

static func barnacles(g,p,spread,n,out=Vector3(0,0,1)):
	for i in n:
		var a=i*2.4
		var side=out.cross(Vector3.UP).normalized() if absf(out.y)<.9 else Vector3.RIGHT
		var up=side.cross(out)
		var at=p+(side*cos(a)+up*sin(a))*spread*sqrt((i+.5)/n)
		var r=.022+.014*(i%3)
		g.rod(at-out*.01,at+out*(r*1.5),r,Color(SHELL).darkened(.08*(i%3)),.55,6)
		g.rod(at+out*(r*1.5),at+out*(r*1.55),r*.4,DARK,.8,5)

static func bolts(g,list,r=.021,col="8d8f88"):
	for p in list:g.solid(p,Vector3.ONE*r*2.,col,.7,Vector3(.3,.5,.2),6)

static func fangs(g,c,wide,deep,n,length,up=1.):
	for i in n:
		var a=lerpf(-1.25,1.25,float(i)/(n-1.))
		var at=c+Vector3(sin(a)*wide,0,cos(a)*deep)
		g.rod(at,at+Vector3(sin(a)*.012,up*length*(.72+.28*absf(sin(i*2.1))),.02),.017,"e9dfba",.08,5)

# Upper arm, forearm and a hand with bent fingers.
static func arm(g,s,col,skin,w=1.,claw=0.):
	var elbow=Vector3(.02*s,-.31,-.015)
	var wrist=Vector3(-.04*s,-.665,.15)
	g.loft([[-.3,.15*w,.165*w,-.01],[-.18,.19*w,.21*w,0],[-.05,.225*w,.235*w,-.01],[.06,.2*w,.2*w,-.015],[.11,.09*w,.1*w,-.02]],col,8)
	g.solid(elbow,Vector3(.15,.13,.17)*w,Color(col).darkened(.18),.85)
	g.rod(elbow,elbow.lerp(wrist,.52),.083*w,skin,1.12,8)
	g.rod(elbow.lerp(wrist,.5),wrist,.09*w,Color(skin).darkened(.05),.62,8)
	g.solid(wrist+Vector3(-.012*s,-.07,.03),Vector3(.125*w,.15,.12*w),skin,.86)
	for j in 4:
		var root=wrist+Vector3(-.05*s+.034*j*s,-.13,.045+.012*(j%2))
		var knuckle=root+Vector3(.005*s,-.075,.035)
		g.rod(root,knuckle,.02*w,skin,.9,5)
		g.rod(knuckle,knuckle+Vector3(0,-.05-claw*.5,.03+claw),.018*w+.006*int(claw>0.),"d9cda2" if claw>0. else skin,.1 if claw>0. else .7,5)

static func leg(z,i,key,col,boot,w=1.):
	put(z,z.thighs[i],key+"thigh",CLOTH,func(g):
		g.loft([[-.47,.16*w,.17*w,.012],[-.36,.18*w,.2*w,.01],[-.2,.215*w,.235*w,-.006],[-.05,.235*w,.255*w,-.014],[.04,.2*w,.22*w,-.02]],col,8)
		for j in 3:g.solid(Vector3(.02,-.12-j*.11,.1*w),Vector3(.13*w,.03,.05),Color(col).darkened(.2),.8,Vector3(.2,0,.18*(j%2*2-1))))
	put(z,z.calves[i],key+"shin",CLOTH,func(g):
		g.loft([[-.36,.135*w,.145*w,0],[-.22,.15*w,.165*w,-.014],[-.1,.175*w,.185*w,-.018],[.01,.155*w,.175*w,0]],Color(col).darkened(.07),8)
		g.loft([[-.485,.2*w,.33,.07],[-.43,.205*w,.33,.066],[-.38,.185*w,.24,.035],[-.29,.17*w,.17,.004]],boot,8)
		g.solid(Vector3(0,-.48,.066),Vector3(.21*w,.04,.345),DARK,.96)
		g.box(Vector3(0,-.345,.09),Vector3(.15*w,.022,.03),"8a7a58"))

# --- the drowned ----------------------------------------------------------
static func ribbed(g,skin,belly):
	g.loft([[-.07,.40,.31,0],[.06,.43,.33,.005],[.2,.36,.27,.015],[.38,.48,.36,.01],[.54,.55,.36,-.02],[.64,.44,.29,-.04],[.72,.2,.21,-.03]],skin,10)
	g.solid(Vector3(0,.13,.115),Vector3(.27,.25,.12),belly,.8)
	for s in [-1,1]:
		for j in 4:
			var y=.29+j*.075
			g.rod(Vector3(.225*s,y+.02,-.02),Vector3(.15*s,y-.01,.165),.021,SHELL,.9,5)
			g.rod(Vector3(.15*s,y-.01,.165),Vector3(.03*s,y-.03,.195),.019,SHELL,.5,5)
	for j in 6:g.solid(Vector3(0,.02+j*.115,-.17-.012*sin(j*1.1)),Vector3(.075,.07,.08),Color(skin).darkened(.2),.6)

static func diver(z):
	var suit="857447"
	put(z,z.torso,"breed80/torso",CLOTH,func(g):
		g.loft([[-.07,.47,.40,0],[.08,.53,.45,0],[.2,.47,.39,.01],[.36,.55,.43,.01],[.54,.62,.44,-.01],[.66,.50,.38,-.02]],suit,10)
		for j in 4:g.solid(Vector3(.02*sin(j*2.),.02+j*.13,.21),Vector3(.34-.03*j,.026,.05),"5d5033",.8,Vector3(.1,0,.12*(j%2*2-1)))
		g.solid(Vector3(0,.13,0),Vector3(.57,.075,.48),"3b3022")
		for x in [-.17,0,.17]:g.solid(Vector3(x,.125,.245),Vector3(.12,.13,.06),"62686a",.86)
		weeds(g,Vector3(0,.09,.24),.46,8,.27)
		weeds(g,Vector3(0,.62,-.24),.5,7,.42)
		barnacles(g,Vector3(-.2,.36,.2),.12,11))
	add(z,z.torso,"breed80/corselet",STEEL,func(g):
		g.solid(Vector3(0,.645,0),Vector3(.66,.13,.54),BRASS,.74)
		g.solid(Vector3(0,.72,0),Vector3(.44,.06,.42),"8f6a2e",.95,Vector3.ZERO,10)
		bolts(g,range(10).map(func(i):return Vector3(.3*cos(i*TAU/10.),.665,.24*sin(i*TAU/10.))),.024,"6d5226")
		g.solid(Vector3(0,.4,.235),Vector3(.33,.25,.075),"6a7072",.86)
		g.box(Vector3(0,.4,.28),Vector3(.2,.05,.012),"3d4243")
		for s in [-1,1]:g.box(Vector3(.13*s,.53,.22),Vector3(.05,.2,.035),"3b3022",Vector3(.2,0,.12*s))
		# Air bottle with a torn line.
		g.rod(Vector3(.1,.08,-.3),Vector3(.1,.56,-.3),.115,RUST,.95,10)
		g.rod(Vector3(.1,.56,-.3),Vector3(.1,.66,-.3),.05,BRASS,.8,8)
		for y in [.17,.45]:g.rod(Vector3(.1,y,-.3),Vector3(.1,y+.035,-.3),.123,DARK,1.,10)
		hose(g,[Vector3(.1,.68,-.3),Vector3(-.02,.8,-.36),Vector3(-.2,.73,-.38),Vector3(-.31,.52,-.36),Vector3(-.27,.33,-.42)],.032,"2d3230","59605b"))
	put(z,z.head,"breed80/helm",STEEL,func(g):
		g.loft([[-.17,.36,.36,0],[-.1,.45,.45,0],[.03,.51,.51,0],[.16,.45,.45,0],[.25,.27,.27,0],[.29,.1,.1,0]],BRASS,12)
		g.rod(Vector3(0,.02,.2),Vector3(0,.02,.29),.155,"8b672c",1.,10)
		g.rod(Vector3(0,.02,.29),Vector3(0,.02,.297),.122,"17201e",1.,10)
		for x in [-.05,.05]:g.solid(Vector3(x,.035,.3),Vector3(.046,.05,.014),GLOW,.8)
		for x in [-.07,0,.07]:g.rod(Vector3(x,-.09,.315),Vector3(x,.13,.315),.011,"6d5226",1.,5)
		for y in [-.03,.07]:g.rod(Vector3(-.115,y,.315),Vector3(.115,y,.315),.011,"6d5226",1.,5)
		for s in [-1,1]:
			g.rod(Vector3(.2*s,.04,.05),Vector3(.275*s,.04,.065),.1,"8b672c",1.,9)
			g.rod(Vector3(.275*s,.04,.065),Vector3(.28*s,.04,.066),.075,"26322f",1.,9)
		g.rod(Vector3(0,.27,-.02),Vector3(0,.35,-.02),.045,"6d5226",.9,8)
		g.box(Vector3(0,.36,-.02),Vector3(.17,.026,.04),"6d5226",Vector3(0,.5,0))
		weeds(g,Vector3(0,.2,-.2),.34,6,.34)
		barnacles(g,Vector3(.16,.14,.14),.07,7,Vector3(.6,.4,.6).normalized()))
	for i in 2:
		leg(z,i,"breed80/",suit,"5d6365",1.18)
	put(z,z.arms[1],"breed80/chain",CLOTH,func(g):
		arm(g,1,suit,"4f4630",1.12)
		for j in 13:
			var a=j*1.3
			var y=-.24-j*.026
			g.solid(Vector3(.0-.004*j+.115*cos(a),y,.05+.008*j+.115*sin(a)),Vector3(.06,.045,.075),"5a5046" if j%2 else "77604a",.8,Vector3(.3,-a,.5),6))
	put(z,z.arms[0],"breed80/hook",CLOTH,func(g):
		arm(g,-1,suit,"4f4630",1.12)
		var shank=Vector3(.02,-.72,.2)
		g.rod(shank,shank+Vector3(0,-.32,.13),.045,RUST,.9,8)
		g.solid(shank,Vector3(.15,.09,.15),IRON)
		var last=shank+Vector3(0,-.32,.13)
		for j in 7:
			var a=.4+j*.5
			var next=shank+Vector3(0,-.39-.15*sin(a),.3-.17*cos(a)+.05)
			g.rod(last,next,.05-.004*j,"8f5a38" if j%2 else RUST,.92,7)
			last=next
		g.rod(last,last+Vector3(0,.13,-.05),.05,"c4b79a",.05,6)
		g.rod(last+Vector3(0,.03,-.02),last+Vector3(0,.01,-.13),.03,"c4b79a",.05,5))

static func undertow(z):
	var skin="6f8f8a"
	put(z,z.torso,"breed81/torso",SLICK,func(g):
		g.loft([[-.12,.3,.26,0],[.06,.43,.3,0],[.24,.5,.36,0],[.44,.62,.4,.01],[.6,.56,.36,0],[.76,.36,.31,0]],skin,10)
		g.loft([[-.1,.2,.1,.1],[.2,.34,.12,.13],[.55,.4,.12,.14],[.7,.24,.1,.12]],"b8bfa2",8)
		# Sail along the spine, held up by bone rays.
		for j in 8:
			var y=-.06+j*.105
			var h=.13+.17*sin((j+1.)*.36)
			var root=Vector3(0,y,-.16)
			g.rod(root,root+Vector3(0,-.05,-h),.017,SHELL,.3,5)
			if j<7:
				var next=Vector3(0,y+.105,-.16)
				var h2=.13+.17*sin((j+2.)*.36)
				for d in [1,-1]:
					var a=[root,root+Vector3(0,-.05,-h),next+Vector3(0,-.05,-h2)]
					var b=[root,next+Vector3(0,-.05,-h2),next]
					for t in [a,b]:
						if d<0:t.reverse()
						g.tri(t[0],t[1],t[2],Color("46706f").lightened(.09*(j%2)))
		for s in [-1,1]:
			for j in 3:g.solid(Vector3(.2*s,.56+.05*j,.06-.06*j),Vector3(.02,.13,.05),"7c2f33",.8,Vector3(.3,.2*s,.4*s))
		barnacles(g,Vector3(.16,.3,-.13),.1,8,Vector3(.4,0,-1).normalized()))
	put(z,z.head,"breed81/head",FLESH,func(g):
		g.loft([[-.1,.38,.36,.03],[0,.46,.46,.07],[.1,.44,.42,.05],[.2,.28,.26,-.01]],skin,10)
		g.solid(Vector3(0,.02,.31),Vector3(.38,.13,.3),"82a199",.7)
		g.solid(Vector3(0,-.02,.29),Vector3(.33,.05,.28),"4b2126",.9)
		fangs(g,Vector3(0,-.02,.24),.17,.2,11,.09,-1.)
		for s in [-1,1]:
			g.solid(Vector3(.17*s,.13,.18),Vector3(.12,.11,.12),"2a3a38",.7)
			g.solid(Vector3(.185*s,.155,.215),Vector3(.066,.062,.06),"f3e58c",.8)
			for j in 3:g.rod(Vector3(.2*s,.05,-.03),Vector3((.36+.04*j)*s,.12-.09*j,-.2),.022,"46706f",.1,5))
	add(z,z.head,"breed81/jaw",FLESH,func(g):
		g.loft([[-.09,.26,.34,.17],[-.02,.36,.44,.15]],"9fae96",9)
		fangs(g,Vector3(0,-.03,.17),.15,.2,11,.11)).position=Vector3(0,-.07,.03)
	for i in 2:
		var s=i*2-1
		put(z,z.arms[i],"breed81/arm%d"%i,FLESH,func(g):
			arm(g,s,skin,"7e9d93",.95,.08)
			# Webbing between long fingers.
			for j in 4:
				var root=Vector3(-.04*s,-.76,.18)
				var out=root+Vector3((j-1.5)*.11*s,-.22-.03*(j%2),.13)
				g.rod(root,out,.021,"6f8f8a",.4,5)
				if j<3:
					var other=root+Vector3((j-.5)*.11*s,-.22-.03*((j+1)%2),.13)
					g.tri(root,out,other,Color("4d7a77"))
					g.tri(root,other,out,Color("4d7a77"))
			g.solid(Vector3(.1*s,-.45,-.06),Vector3(.03,.26,.17),"46706f",.4,Vector3(.4,0,.2*s)))
		z.thighs[i].visible=false
	# The legs have grown together into a sculling tail.
	var last=z.torso
	for j in 3:
		var tail=add(z,last,"breed81/tail%d"%j,SLICK,func(g):
			var w=[.32,.25,.17][j]
			g.loft([[-.36,w*.74,w*.74,0],[-.18,w*.95,w*.95,0],[0,w,w,0]],Color(skin).darkened(.05*j),9)
			g.solid(Vector3(0,-.18,-w*.62),Vector3(.025,.3,.13),"46706f",.6)
			if j==2:
				for d in [-1,1]:g.solid(Vector3(.11*d,-.44,0),Vector3(.23,.3,.03),"4d7a77",.25,Vector3(0,0,-.5*d),6)
			g.solid(Vector3(0,-.18,w*.4),Vector3(w*.55,.32,.05),"b8bfa2",.8))
		tail.position=Vector3(0,-.08 if j==0 else -.34,0)
		z.limbs.append(tail)
		last=tail

static func bloat(z):
	var skin="64796a"
	put(z,z.torso,"breed82/torso",SLICK,func(g):
		g.loft([[-.1,.5,.44,.02],[.02,.6,.5,.02],[.5,.66,.5,-.05],[.66,.58,.42,-.06],[.78,.3,.27,-.02]],skin,11)
		for s in [-1,1]:
			g.solid(Vector3(.26*s,.62,-.08),Vector3(.3,.24,.34),Color(skin).darkened(.12),.7)
			g.box(Vector3(.2*s,.36,.17),Vector3(.06,.56,.05),"3d3426",Vector3(-.18,0,.12*s))
		weeds(g,Vector3(0,.6,-.28),.5,8,.36)
		barnacles(g,Vector3(-.28,.62,.06),.1,9,Vector3(-1,.3,.2).normalized()))
	# Kept apart: it swells before the burst and hangs empty afterwards.
	var sac=add(z,z.torso,"breed82/sac",SLICK,func(g):
		g.loft([[-.4,.34,.3,.04],[-.32,.62,.56,.05],[-.14,.86,.78,.06],[.06,.9,.82,.05],[.24,.74,.68,.02],[.36,.4,.4,-.03]],"7f9f90",14)
		for j in 9:
			var a=-1.1+j*.28
			var p=Vector3(sin(a)*.42,.2,cos(a)*.38+.05)
			var q=Vector3(sin(a*1.1)*.45,-.08+.05*sin(j*2.),cos(a*1.1)*.43+.055)
			var r=Vector3(sin(a*1.16)*.33,-.3,cos(a*1.16)*.29+.05)
			g.rod(p,q,.016,"3f6d78",.9,5)
			g.rod(q,r,.014,"3f6d78",.3,5)
		for j in 3:g.solid(Vector3(.12*(j-1),.02-.1*(j%2),.455),Vector3(.12,.17,.03),"a9c9b6",.6,Vector3(.1,0,.2*(j-1)),7)
		# Wooden bungs hammered into old wounds.
		for v in [Vector3(.27,.06,.33),Vector3(-.2,-.15,.38)]:
			g.rod(v,v+v.normalized()*.09,.055,"6b4a2f",.85,7)
			g.rod(v+v.normalized()*.09,v+v.normalized()*.1,.062,RUST,1.,7))
	sac.position=Vector3(0,.23,.2)
	z.limbs.append(sac)
	put(z,z.head,"breed82/head",FLESH,func(g):
		g.loft([[-.17,.33,.33,.03],[-.08,.42,.4,.03],[.05,.38,.36,.01],[.16,.24,.25,-.02]],skin,10)
		g.solid(Vector3(0,-.07,.19),Vector3(.2,.15,.1),"1f2b2d",1.05,Vector3(-.2,0,0),9)
		g.rod(Vector3(0,-.07,.2),Vector3(0,-.075,.35),.085,IRON,1.1,9)
		g.rod(Vector3(0,-.075,.35),Vector3(0,-.075,.355),.07,"142021",1.,9)
		g.rod(Vector3(0,-.02,.29),Vector3(0,.09,.31),.018,RUST,1.,6)
		for j in 3:g.rod(Vector3(0,.09,.31),Vector3(.075*cos(j*2.1),.09,.31+.075*sin(j*2.1)),.014,"a8322a",1.,5)
		for s in [-1,1]:
			g.solid(Vector3(.1*s,.075,.15),Vector3(.12,.08,.08),"2a3a38",.8)
			g.solid(Vector3(.1*s,.075,.185),Vector3(.05,.04,.03),"f0e6b0",.8)
		weeds(g,Vector3(0,.15,-.08),.28,6,.28))
	for i in 2:
		put(z,z.arms[i],"breed82/arm%d"%i,FLESH,func(g):arm(g,i*2-1,skin,"7b8c78",1.25))
		leg(z,i,"breed82/","5a6a5c","3c4038",1.3)

static func stalker(z):
	var skin="566f69"
	put(z,z.torso,"breed83/torso",SLICK,func(g):
		ribbed(g,skin,"78867b")
		# A cloak of river weed hides the outline.
		for row in [[.66,.6,11,.6],[.5,.52,9,.55],[.3,.44,8,.5]]:
			for j in row[2]:
				var a=lerpf(1.7,4.6,float(j)/(row[2]-1.))
				var top=Vector3(sin(a)*row[1]*.5,row[0],cos(a)*.24)
				var mid=top+Vector3(sin(a)*.1,-row[3]*.55,cos(a)*.12)
				g.rod(top,mid,.036,Color(WEED).darkened(.08*((j+int(row[0]*10))%4)),.8,4)
				g.rod(mid,mid+Vector3(.05*sin(j*2.),-row[3]*(.4+.15*sin(j*1.7)),.05*cos(j)),.03,Color("7b8a3e").darkened(.1*(j%3)),.1,4))
	put(z,z.head,"breed83/head",FLESH,func(g):
		g.loft([[-.2,.16,.2,.08],[-.1,.25,.29,.06],[.04,.28,.33,.01],[.17,.24,.28,-.04],[.24,.1,.12,-.06]],"8b9f94",10)
		g.solid(Vector3(0,-.13,.17),Vector3(.19,.13,.07),"241d1e",.9)
		fangs(g,Vector3(0,-.075,.12),.08,.1,8,.1,-1.)
		fangs(g,Vector3(0,-.19,.12),.075,.09,7,.08)
		for s in [-1,1]:
			g.solid(Vector3(.075*s,.045,.16),Vector3(.095,.1,.05),"15201f",.8)
			g.solid(Vector3(.075*s,.045,.182),Vector3(.05,.055,.03),GLOW,.75)
		for j in 13:
			var a=j*TAU/13.
			if absf(angle_difference(a,PI*.5))<.62:continue
			var top=Vector3(.13*cos(a),.17,.14*sin(a)-.03)
			var mid=top+Vector3(.075*cos(a),-.22,.075*sin(a))
			g.rod(top,mid,.04,Color(WEED).darkened(.1*(j%3)),.8,4)
			g.rod(mid,mid+Vector3(.03*cos(a),-.28-.07*(j%3),.02*sin(a)),.034,"7b8a3e",.1,4))
	for i in 2:
		var s=i*2-1
		put(z,z.arms[i],"breed83/arm%d"%i,FLESH,func(g):
			arm(g,s,skin,"8b9f94",.78,.05)
			for j in 3:
				var root=Vector3(-.05*s+.05*j*s,-.79,.2)
				var bend=root+Vector3(.02*j*s,-.17,.1)
				g.rod(root,bend,.026,"6f7f74",.8,6)
				g.rod(bend,bend+Vector3(-.03*s,-.24,.17),.031,"d8cfa8",.04,6)
			weeds(g,Vector3(0,-.3,0),.16,4,.36))
		leg(z,i,"breed83/",skin,"3a4a45",.8)

static func lantern(z):
	var skin="5d5f78"
	put(z,z.torso,"breed84/torso",SLICK,func(g):
		g.loft([[-.08,.42,.4,.01],[.08,.6,.56,.03],[.26,.68,.62,.03],[.46,.6,.54,0],[.6,.46,.4,-.02],[.7,.36,.34,0]],skin,11)
		g.loft([[-.04,.3,.14,.2],[.14,.46,.16,.25],[.34,.44,.16,.25],[.5,.3,.12,.21]],"a5a08f",9)
		for s in [-1,1]:
			for j in 3:g.rod(Vector3(.27*s,.28+j*.13,-.08),Vector3((.46-.04*j)*s,.36+j*.15,-.28),.026,"8f7fa0",.08,5)
		for j in 6:g.rod(Vector3(0,.08+j*.11,-.26),Vector3(0,.19+j*.12,-.42+.02*j),.026,"8f7fa0",.08,5)
		weeds(g,Vector3(0,.02,.2),.4,7,.24)
		for j in 7:g.solid(Vector3(.2*sin(j*2.4),.14+.06*j,.27-.02*j),Vector3(.034,.034,.03),GLOW,.7))
	put(z,z.head,"breed84/head",FLESH,func(g):
		g.loft([[-.06,.5,.42,.1],[.05,.58,.54,.1],[.17,.54,.5,.05],[.28,.34,.34,-.03]],skin,11)
		g.solid(Vector3(0,-.05,.12),Vector3(.46,.05,.42),"3b1c2c",.95,Vector3.ZERO,10)
		fangs(g,Vector3(0,-.05,.13),.235,.24,13,.17,-1.)
		for s in [-1,1]:
			g.solid(Vector3(.21*s,.17,.21),Vector3(.12,.12,.1),"191b26",.8)
			g.solid(Vector3(.225*s,.18,.245),Vector3(.055,.055,.045),"f7f2c4",.8)
			g.solid(Vector3(.3*s,.05,-.05),Vector3(.05,.22,.24),"8f7fa0",.3,Vector3(0,0,-.5*s))
		hose(g,[Vector3(0,.27,-.02),Vector3(0,.48,.0),Vector3(0,.62,.12),Vector3(0,.64,.3),Vector3(0,.55,.44)],.03,"7d7894","5d5f78"))
	# The lower jaw drops wide open while the lamp charges.
	z.limbs.append(add(z,z.head,"breed84/jaw",FLESH,func(g):
		g.loft([[-.2,.3,.3,.18],[-.12,.5,.48,.17],[-.02,.55,.52,.15]],"77758c",11)
		g.solid(Vector3(0,-.01,.15),Vector3(.42,.04,.4),"5a2438",.95,Vector3.ZERO,10)
		fangs(g,Vector3(0,-.02,.17),.225,.22,13,.2)))
	z.limbs[0].position=Vector3(0,-.07,-.02)
	var lamp=add(z,z.head,"breed84/lamp",STEEL,func(g):
		g.solid(Vector3.ZERO,Vector3(.15,.19,.15),"eafff0",.6,Vector3.ZERO,8)
		g.solid(Vector3(0,.02,0),Vector3(.19,.12,.19),GLOW,.8,Vector3(.2,.4,0),8)
		for j in 5:g.rod(Vector3(0,.09,0),Vector3(.1*cos(j*1.26),-.12,.1*sin(j*1.26)),.012,"5d5f78",.6,4))
	lamp.position=Vector3(0,.48,.46)
	z.limbs.append(lamp)
	for i in 2:
		var s=i*2-1
		put(z,z.arms[i],"breed84/arm%d"%i,FLESH,func(g):
			arm(g,s,skin,"77758c",.86,.05)
			g.solid(Vector3(.09*s,-.4,-.07),Vector3(.025,.3,.17),"8f7fa0",.4,Vector3(.3,0,.2*s)))
		leg(z,i,"breed84/","4a4c60","30323f",.98)

# --- the fused ------------------------------------------------------------
static func plate(g,p,size,tilt,col):
	var old=g.frame
	g.frame=old*Transform3D(Basis.from_euler(tilt),p)
	g.solid(Vector3.ZERO,size,col,.93)
	g.box(Vector3(0,size.y*.41,size.z*.42),Vector3(size.x*.92,size.y*.07,size.z*.4),Color(col).darkened(.35))
	g.box(Vector3(0,-size.y*.41,size.z*.42),Vector3(size.x*.92,size.y*.07,size.z*.4),Color(col).darkened(.35))
	g.box(Vector3(size.x*.12,0,size.z*.53),Vector3(size.x*.5,size.y*.12,.012),"a9793a",Vector3(0,0,.5))
	g.box(Vector3(-size.x*.2,-size.y*.15,size.z*.53),Vector3(size.x*.22,size.y*.07,.012),"8a8f8d",Vector3(0,0,-.8))
	for x in [-.39,.39]:
		for y in [-.27,.27]:g.solid(Vector3(size.x*x,size.y*y,size.z*.55),Vector3(.045,.045,.03),"9aa09c",.8,Vector3(PI*.5,0,0),6)
	g.frame=old

static func wounds(g,skin):
	g.loft([[-.07,.45,.36,0],[.07,.49,.39,0],[.22,.43,.35,.01],[.4,.56,.41,.01],[.57,.62,.4,-.02],[.67,.48,.33,-.03],[.74,.23,.23,-.02]],skin,10)
	for j in 5:
		var x=.13*sin(j*2.1)
		g.solid(Vector3(x,.12+j*.11,.19),Vector3(.15,.05,.05),"6d2a22",.7,Vector3(.1,0,.5*sin(j*1.7)))
		g.box(Vector3(x,.12+j*.11,.225),Vector3(.03,.09,.012),"b9b09a",Vector3(0,0,.4*(j%2*2-1)))

static func plated(z):
	var skin="8d5a49"
	put(z,z.torso,"breed85/torso",MEAT,func(g):
		wounds(g,skin)
		g.solid(Vector3(0,.1,0),Vector3(.55,.1,.47),"2f2a26")
		for s in [-1,1]:g.solid(Vector3(.3*s,.56,-.02),Vector3(.33,.3,.38),Color(skin).darkened(.08),.7))
	add(z,z.torso,"breed85/frame",STEEL,func(g):
		for s in [-1,1]:
			g.rod(Vector3(.2*s,.02,-.24),Vector3(.24*s,.74,-.27),.036,IRON,1.,6)
			g.rod(Vector3(.24*s,.74,-.27),Vector3(.34*s,.76,.02),.03,IRON,1.,6)
			g.rod(Vector3(.12*s,.3,-.3),Vector3(.12*s,.72,-.36),.062,"6a4a35",.92,8)
			g.rod(Vector3(.12*s,.72,-.36),Vector3(.15*s,.95,-.42),.05,DARK,1.12,8)
		for y in [.16,.4,.62]:g.rod(Vector3(-.24,y,-.27),Vector3(.24,y,-.27),.025,"6e7473",1.,6)
		g.solid(Vector3(0,.36,-.32),Vector3(.3,.34,.16),"5b3f30",.9)
		hose(g,[Vector3(.16,.3,-.36),Vector3(.3,.2,-.3),Vector3(.34,.28,-.05)],.024,"2a2d30","b5713e"))
	put(z,z.head,"breed85/helm",STEEL,func(g):
		g.loft([[-.19,.31,.33,.03],[-.08,.42,.44,.03],[.1,.44,.46,0],[.22,.36,.38,-.02],[.28,.2,.22,-.03]],"5d6153",9)
		plate(g,Vector3(0,.0,.21),Vector3(.38,.32,.06),Vector3(-.1,0,0),"6c6f5b")
		g.box(Vector3(0,.045,.262),Vector3(.29,.05,.02),"0f1112")
		for s in [-1,1]:g.box(Vector3(.075*s,.045,.272),Vector3(.065,.026,.012),HOT)
		for j in 4:g.box(Vector3(-.075+.05*j,-.09,.262),Vector3(.022,.09,.014),"16181a"))
	# Four slabs, each its own piece so that it can be shot off.
	for row in [["chest",Vector3(.56,.4,.09),Vector3(0,.5,.24),Vector3(-.16,0,0),"66705a"],["belly",Vector3(.5,.33,.09),Vector3(0,.12,.25),Vector3(.12,0,0),"746049"],["left",Vector3(.36,.42,.1),Vector3(-.38,.62,.02),Vector3(-.2,-1.05,.12),"5f6a6d"],["right",Vector3(.36,.42,.1),Vector3(.38,.62,.02),Vector3(-.2,1.05,-.12),"7a4634"]]:
		var n=add(z,z.torso,"breed85/"+row[0],STEEL,func(g):plate(g,Vector3.ZERO,row[1],Vector3.ZERO,row[4]))
		n.position=row[2]
		n.rotation=row[3]
		z.limbs.append(n)
	put(z,z.arms[0],"breed85/arm0",MEAT,func(g):arm(g,-1,skin,"a46a55",1.24))
	put(z,z.arms[1],"breed85/ram",STEEL,func(g):
		g.loft([[-.3,.17,.18,0],[-.12,.23,.25,0],[.08,.22,.22,-.015]],skin,8)
		g.rod(Vector3(0,-.24,0),Vector3(-.03,-.5,.09),.12,IRON,1.05,8)
		g.rod(Vector3(-.03,-.5,.09),Vector3(-.04,-.62,.13),.075,"b3b5ac",1.,8)
		g.solid(Vector3(-.045,-.75,.18),Vector3(.32,.26,.3),"585f61",.9,Vector3(.35,0,0))
		for j in 3:g.solid(Vector3(-.145+j*.1,-.89,.23),Vector3(.075,.12,.2),"8e928c",.3,Vector3(.35,0,0),4)
		bolts(g,[Vector3(.12,-.7,.2),Vector3(-.2,-.7,.2),Vector3(.1,-.4,.14)],.026))
	for i in 2:leg(z,i,"breed85/","4b4a3b","2b2a28",1.28)

static func trooper(z):
	var cloth="5c6545"
	put(z,z.torso,"breed86/torso",CLOTH,func(g):
		g.loft([[-.07,.42,.34,0],[.08,.46,.37,0],[.22,.4,.32,.01],[.42,.52,.38,.01],[.57,.57,.38,-.02],[.67,.42,.31,-.03],[.74,.2,.2,-.02]],cloth,10)
		for s in [-1,1]:
			g.box(Vector3(.15*s,.36,.185),Vector3(.06,.54,.04),"2f3029",Vector3(-.03,0,.12*s))
			g.solid(Vector3(.15*s,.25,.215),Vector3(.13,.15,.09),"7a7350",.9)
			g.solid(Vector3(.26*s,.58,.02),Vector3(.24,.18,.32),"4a5239",.75)
		g.box(Vector3(0,.4,.215),Vector3(.3,.055,.03),"2f3029")
		g.solid(Vector3(0,.4,.235),Vector3(.1,.1,.035),"a08a52",.9)
		g.solid(Vector3(0,.09,0),Vector3(.49,.08,.41),"2f3029")
		g.solid(Vector3(.06,.52,.19),Vector3(.16,.13,.05),"6d2a22",.6,Vector3(0,0,.5)))
	z.limbs.append(add(z,z.torso,"breed86/pack",STEEL,func(g):
		g.solid(Vector3(0,.42,-.3),Vector3(.38,.5,.2),"6d7274",.86)
		g.box(Vector3(0,.52,-.41),Vector3(.25,.13,.02),"c56a2c")
		for j in 3:g.box(Vector3(-.075+j*.075,.35,-.41),Vector3(.035,.15,.02),DARK)
		for s in [-1,1]:
			# The right nozzle hangs by its lines.
			var lean=.42 if s>0 else .08
			var top=Vector3(.27*s,.62,-.33)
			var low=top+Vector3(lean*.42*s,-.5,-.03)
			g.rod(top,low,.105,"8b8f8b" if s<0 else "765541",1.04,10)
			g.rod(top,top+Vector3(0,.12,0),.105,"b0592a",.3,10)
			g.rod(low,low+(low-top).normalized()*.13,.082,"33363a",1.5,10)
			g.rod(low+(low-top).normalized()*.131,low+(low-top).normalized()*.136,.1,HOT,1.,10)
			for y in [.25,.7]:g.rod(top.lerp(low,y),top.lerp(low,y+.06),.114,DARK,1.,10)
			g.solid(top+Vector3(.13*s,-.12,-.03),Vector3(.2,.24,.022),"565c5e",.4,Vector3(0,.3*s,-.35*s),4)
		hose(g,[Vector3(.2,.72,-.3),Vector3(.33,.82,-.32),Vector3(.44,.66,-.36),Vector3(.42,.44,-.38)],.021,"b5713e","2a2d30")))
	put(z,z.head,"breed86/helm",STEEL,func(g):
		g.loft([[-.19,.19,.22,.07],[-.1,.26,.28,.05],[.02,.29,.32,0]],"9b7a61",9)
		g.loft([[.02,.42,.43,-.015],[.12,.43,.46,-.01],[.24,.32,.35,-.02],[.29,.15,.17,-.03]],"586143",10)
		g.box(Vector3(0,.045,.2),Vector3(.36,.115,.06),DARK)
		for s in [-1,1]:
			g.rod(Vector3(.08*s,.045,.21),Vector3(.08*s,.045,.255),.062,"3a3f41",.95,8)
			g.rod(Vector3(.08*s,.045,.255),Vector3(.08*s,.045,.262),.046,HOT if s<0 else "42382f",1.,8)
			g.solid(Vector3(.2*s,-.02,.01),Vector3(.045,.24,.16),"4a5239",.9)
		g.solid(Vector3(0,-.13,.15),Vector3(.21,.12,.12),"2c2f30",.85)
		g.rod(Vector3(.07,-.14,.17),Vector3(.12,-.17,.26),.045,"565c5e",1.,8)
		g.rod(Vector3(-.17,.12,-.12),Vector3(-.2,.47,-.17),.01,DARK,.6,4))
	for i in 2:
		put(z,z.arms[i],"breed86/arm%d"%i,CLOTH,func(g):arm(g,i*2-1,cloth,"8a6048",.98,.04))
		leg(z,i,"breed86/",cloth,"2b2a28",1.)
		# Spring struts take the landing.
		add(z,z.calves[i],"breed86/strut",STEEL,func(g):
			for s in [-1,1]:
				g.rod(Vector3(.1*s,.0,-.04),Vector3(.11*s,-.4,-.03),.02,"8b8f8b",1.,6)
				for j in 5:g.solid(Vector3(.105*s,-.1-j*.055,-.035),Vector3(.06,.02,.06),"b0592a" if j%2 else IRON,1.,Vector3.ZERO,7)
			g.solid(Vector3(0,-.2,.1),Vector3(.16,.22,.05),"565c5e",.85)
			g.solid(Vector3(0,-.5,.07),Vector3(.25,.03,.4),IRON,.9))

static func coil(z):
	var skin="7f6f73"
	put(z,z.torso,"breed87/torso",MEAT,func(g):
		wounds(g,skin)
		g.solid(Vector3(0,.08,0),Vector3(.52,.11,.44),"30312f")
		for s in [-1,1]:g.solid(Vector3(.27*s,.57,-.01),Vector3(.27,.22,.33),"5b4b51",.75))
	add(z,z.torso,"breed87/coils",STEEL,func(g):
		g.solid(Vector3(0,.33,.2),Vector3(.33,.29,.15),"59626a",.88)
		for j in 3:g.box(Vector3(-.09+j*.09,.33,.285),Vector3(.045,.19,.015),"1b2124")
		g.box(Vector3(0,.33,.293),Vector3(.23,.035,.012),ARC)
		g.solid(Vector3(0,.32,-.28),Vector3(.44,.46,.18),"4a4f55",.9)
		for s in [-1,1]:
			# Ribbed insulators carry a stack of copper up and out.
			var base=Vector3(.17*s,.5,-.3)
			var way=Vector3(.26*s,1.,-.22).normalized()
			g.rod(base,base+way*.62,.05,"353a3e",.8,8)
			for j in 9:
				var p=base+way*(.06+j*.052)
				g.rod(p,p+way*.028,.115-.007*j,"b9683a" if j%2 else "8a4a2b",.96,10)
			var top=base+way*.62
			for j in 9:
				var a=j*TAU/9.
				var side=way.cross(Vector3.FORWARD).normalized()
				var up=side.cross(way)
				g.rod(top+(side*cos(a)+up*sin(a))*.15,top+(side*cos(a+.7)+up*sin(a+.7))*.15,.042,"a9b3b5",1.,6)
			g.solid(top+way*.07,Vector3(.09,.1,.09),ARC,.6)
			hose(g,[Vector3(.15*s,.22,.24),Vector3(.32*s,.18,.16),Vector3(.33*s,.32,-.1),Vector3(.2*s,.42,-.28)],.024,"23272c","b9683a"))
	put(z,z.head,"breed87/head",MEAT,func(g):
		g.loft([[-.18,.17,.21,.07],[-.1,.25,.27,.05],[.03,.3,.33,.01],[.15,.27,.29,-.02],[.22,.12,.14,-.03]],"9a878a",10)
		g.solid(Vector3(0,-.12,.17),Vector3(.15,.07,.05),"2a1717",.9)
		g.box(Vector3(0,.045,.15),Vector3(.33,.095,.07),"3a4046")
		for s in [-1,1]:
			g.rod(Vector3(.07*s,.045,.18),Vector3(.07*s,.045,.21),.045,ARC,.9,8)
			g.rod(Vector3(.12*s,.17,-.02),Vector3(.19*s,.36,-.07),.021,"8d9599",.8,6)
			g.solid(Vector3(.195*s,.37,-.07),Vector3.ONE*.055,ARC,.7)
		g.box(Vector3(0,.14,0),Vector3(.32,.03,.32),"3a4046")
		for j in 5:g.solid(Vector3(-.1+j*.05,.2,-.05),Vector3(.03,.05,.05),"b9683a",.8))
	for i in 2:
		var s=i*2-1
		put(z,z.arms[i],"breed87/arm%d"%i,MEAT,func(g):
			arm(g,s,skin,"5f5358",1.05)
			for j in 4:
				g.rod(Vector3(-.01*s*j,-.36-j*.075,.03+j*.03),Vector3(-.01*s*j,-.385-j*.075,.035+j*.03),.105-.006*j,"b9683a",1.,9)
			g.rod(Vector3(-.05*s,-.76,.2),Vector3(-.05*s,-.98,.3),.03,"a9b3b5",.3,6)
			g.rod(Vector3(.03*s,-.76,.2),Vector3(.05*s,-.96,.28),.026,"a9b3b5",.3,6))
		leg(z,i,"breed87/","47434a","26282b",1.05)

static func sprayer(z):
	var suit="ad8429"
	put(z,z.torso,"breed88/torso",CLOTH,func(g):
		g.loft([[-.08,.5,.42,0],[.08,.56,.47,0],[.24,.51,.42,.01],[.44,.59,.44,.01],[.6,.58,.4,-.02],[.7,.4,.32,-.02],[.76,.3,.28,0]],suit,10)
		for j in 3:g.solid(Vector3(0,.03+j*.17,.2),Vector3(.4-.04*j,.03,.05),"8c6a20",.8,Vector3(.1,0,.1*(j%2*2-1)))
		g.box(Vector3(.02,.32,.225),Vector3(.028,.62,.02),"3b3a34")
		g.solid(Vector3(0,.14,0),Vector3(.6,.07,.5),"33342f")
		g.solid(Vector3(-.13,.47,.225),Vector3(.19,.17,.03),"21221f",.95)
		# Three slashes instead of the printed hazard sign.
		for j in 3:g.box(Vector3(-.18+j*.05,.47,.245),Vector3(.022,.11,.01),"e5c84f",Vector3(0,0,-.4))
		g.solid(Vector3(.15,.2,.22),Vector3(.2,.22,.03),"6d3a26",.6,Vector3(0,0,.4))
		g.solid(Vector3(.15,.2,.235),Vector3(.1,.13,.03),"93503e",.6,Vector3(0,0,.4)))
	z.limbs.append(add(z,z.torso,"breed88/tanks",STEEL,func(g):
		for s in [-1,1]:
			g.rod(Vector3(.14*s,.05,-.34),Vector3(.14*s,.62,-.34),.135,"7d9488" if s<0 else "71877c",1.,12)
			g.rod(Vector3(.14*s,.62,-.34),Vector3(.14*s,.72,-.34),.135,"9fb0a4",.45,12)
			for y in [.12,.5]:g.rod(Vector3(.14*s,y,-.34),Vector3(.14*s,y+.045,-.34),.143,DARK,1.,12)
			g.box(Vector3(.14*s,.33,-.48),Vector3(.13,.13,.012),"e2dcc0")
			g.box(Vector3(.14*s,.33,-.488),Vector3(.03,.1,.01),"b23b28",Vector3(0,0,.7))
		g.rod(Vector3(-.14,.74,-.34),Vector3(.14,.74,-.34),.03,BRASS,1.,7)
		g.rod(Vector3(0,.74,-.34),Vector3(0,.84,-.34),.022,IRON,1.,6)
		g.solid(Vector3(0,.85,-.34),Vector3(.15,.025,.15),"b23b28",1.,Vector3.ZERO,8)
		hose(g,[Vector3(.14,.7,-.34),Vector3(.32,.66,-.3),Vector3(.42,.5,-.14),Vector3(.43,.36,.04)],.033,"23272a","4d5356")))
	put(z,z.head,"breed88/hood",CLOTH,func(g):
		g.loft([[-.2,.38,.36,0],[-.08,.47,.46,.01],[.1,.47,.47,0],[.24,.36,.38,-.03],[.31,.16,.2,-.05]],suit,10)
		g.solid(Vector3(0,.04,.2),Vector3(.35,.27,.08),"24272a",.95)
		g.solid(Vector3(0,.045,.24),Vector3(.29,.2,.03),"4c6f68",.95)
		g.box(Vector3(-.05,.1,.258),Vector3(.13,.022,.006),"dff0df",Vector3(0,0,.3))
		g.rod(Vector3(.05,-.04,.257),Vector3(.14,.1,.258),.006,"17201f",1.,4)
		for s in [-1,1]:
			g.solid(Vector3(.065*s,.045,.254),Vector3(.045,.045,.012),"ffd66b",.8)
			g.rod(Vector3(.09*s,-.12,.2),Vector3(.13*s,-.14,.31),.066,IRON,1.,9)
			g.rod(Vector3(.13*s,-.14,.31),Vector3(.132*s,-.141,.316),.05,"191c1e",1.,9))
	put(z,z.arms[0],"breed88/arm0",CLOTH,func(g):arm(g,-1,suit,"30322e",1.1))
	put(z,z.arms[1],"breed88/lance",CLOTH,func(g):
		arm(g,1,suit,"30322e",1.1)
		var a=Vector3(-.03,-.5,.02)
		var b=Vector3(-.05,-.95,.42)
		g.rod(a,b,.05,"6b7274",1.,9)
		g.rod(b,b+(b-a).normalized()*.16,.062,DARK,1.5,10)
		g.rod(b+(b-a).normalized()*.161,b+(b-a).normalized()*.167,.075,"d6f07a",1.,10)
		for t in [.2,.45,.7]:g.rod(a.lerp(b,t),a.lerp(b,t+.06),.064,BRASS,1.,9)
		g.box(a.lerp(b,.5)+Vector3(0,-.09,-.02),Vector3(.035,.15,.05),DARK,Vector3(.6,0,0)))
	for i in 2:leg(z,i,"breed88/",suit,"26282a",1.14)

static func mine(g,p,tilt=Vector3.ZERO,live=true):
	var old=g.frame
	g.frame=old*Transform3D(Basis.from_euler(tilt),p)
	g.solid(Vector3.ZERO,Vector3(.36,.09,.36),"56603f",.86,Vector3.ZERO,10)
	g.solid(Vector3(0,.055,0),Vector3(.24,.05,.24),"3c4230",.9,Vector3.ZERO,10)
	for j in 3:
		var a=j*TAU/3.
		g.solid(Vector3(.17*cos(a),.03,.17*sin(a)),Vector3(.08,.07,.08),IRON,.8,Vector3(0,-a,0))
	g.solid(Vector3(0,.09,0),Vector3(.08,.05,.08),"ff5a36" if live else "7c3a2c",.8,Vector3.ZERO,7)
	g.box(Vector3(.08,.083,.04),Vector3(.1,.01,.03),"c7a53f",Vector3(0,.7,0))
	g.frame=old

static func sapper(z):
	var suit="6b6a52"
	put(z,z.torso,"breed89/torso",CLOTH,func(g):
		g.loft([[-.1,.56,.48,0],[.08,.63,.53,.01],[.26,.58,.48,.01],[.46,.64,.48,.01],[.6,.62,.44,-.02],[.68,.46,.38,-.02]],suit,10)
		for j in 5:g.solid(Vector3(0,.02+j*.115,.21),Vector3(.44-.03*j,.09,.09),Color("7d7a5d").darkened(.06*(j%2)),.88)
		# Blast collar.
		for j in 9:
			var a=j*TAU/9.
			g.solid(Vector3(.28*cos(a),.72,.24*sin(a)-.01),Vector3(.21,.24,.09),"57573f",.9,Vector3(.24*sin(a),PI*.5-a,-.24*cos(a)))
		g.solid(Vector3(0,.12,0),Vector3(.66,.08,.56),"2c2c26"))
	add(z,z.torso,"breed89/rack",STEEL,func(g):
		for s in [-1,1]:
			g.rod(Vector3(.21*s,.0,-.3),Vector3(.21*s,.86,-.36),.027,IRON,1.,6)
			g.rod(Vector3(.21*s,.86,-.36),Vector3(.21*s,.95,-.2),.027,IRON,1.,6)
		for j in 3:
			mine(g,Vector3(0,.13+j*.27,-.44),Vector3(PI*.5,.2*(j%2*2-1),0))
			g.box(Vector3(0,.02+j*.27,-.36),Vector3(.46,.03,.17),"6e7473")
		for j in 4:g.solid(Vector3(-.25+.1*j,.56-.1*j,.25),Vector3(.1,.13,.08),"8f8a4e",.86,Vector3(0,0,.7))
		g.box(Vector3(-.02,.42,.235),Vector3(.05,.62,.02),"2c2c26",Vector3(0,0,.75)))
	put(z,z.head,"breed89/helm",STEEL,func(g):
		g.loft([[-.18,.4,.4,.01],[-.06,.5,.5,.01],[.12,.51,.52,0],[.25,.4,.42,-.02],[.32,.2,.22,-.03]],"5f6149",11)
		g.solid(Vector3(0,.05,.2),Vector3(.4,.24,.11),"24272a",.94)
		g.solid(Vector3(0,.055,.25),Vector3(.33,.16,.03),"6d5a2c",.95)
		for s in [-1,1]:g.box(Vector3(.075*s,.06,.268),Vector3(.075,.03,.008),"ff7a3c")
		g.rod(Vector3(.2,.24,.06),Vector3(.2,.24,.19),.055,"3a3f41",1.1,9)
		g.rod(Vector3(.2,.24,.19),Vector3(.2,.24,.196),.05,"fff0bf",1.,9)
		bolts(g,[Vector3(-.2,.05,.18),Vector3(.2,-.04,.18),Vector3(-.2,-.05,.17)],.024))
	put(z,z.arms[0],"breed89/arm0",CLOTH,func(g):arm(g,-1,suit,"4b4938",1.22))
	put(z,z.arms[1],"breed89/drill",STEEL,func(g):
		g.loft([[-.3,.2,.21,0],[-.12,.27,.29,0],[.08,.25,.26,-.015]],suit,8)
		g.solid(Vector3(-.02,-.42,.07),Vector3(.23,.3,.25),"8a5a2c",.9,Vector3(.3,0,0))
		g.rod(Vector3(-.03,-.55,.11),Vector3(-.04,-.64,.15),.13,IRON,.9,10)
		var last=Vector3(-.04,-.64,.15)
		var way=Vector3(-.01,-.9,.42).normalized()
		for j in 7:
			var r=.115-.014*j
			g.rod(last,last+way*.062,r,"9aa09c" if j%2 else "6e7473",.82,7)
			g.solid(last+way*.03+Vector3(r*cos(j*1.6),0,r*sin(j*1.6)),Vector3(.05,.03,.05),"c9c6b4",.5,Vector3(0,j,.4),5)
			last+=way*.058)
	for i in 2:leg(z,i,"breed89/",suit,"2b2b26",1.24)

static func dress(z,id):
	z.breed=id-80
	z.torso.scale=Vector3.ONE
	z.head.scale=Vector3.ONE
	z.scale=Vector3.ONE*SIZE[z.breed]
	z.pivot.scale=FRAME[z.breed]
	[diver,undertow,bloat,stalker,lantern,plated,trooper,coil,sprayer,sapper][z.breed].call(z)
	pose(z,0.,0.)

# --- movement -------------------------------------------------------------
# Runs after the common walk. t goes from 0 to 1 through a windup.
static func pose(z,dt,speed):
	var s=z.get_meta("breed") if z.has_meta("breed") else {}
	z.run_cycle+=dt*(3.2+speed*2.3)
	var a=z.run_cycle
	z.follow(s,dt)
	var cast=z.move
	var t=z.move_t
	var draw=z.move_draw
	var go=z.move_go
	z.pivot.position.y=0.
	match z.breed:
		0:
			z.torso.rotation.x=.2+.05*sin(a)-.3*draw+.35*go
			z.torso.rotation.y+=-.7*draw+.6*go
			z.arms[0].rotation.x=-.35-2.1*draw-1.3*go
			z.arms[1].rotation.x=-.55+.12*sin(a)
			if s.get("reel",0.)>0.:
				for i in 2:z.arms[i].rotation.x=-1.25+.5*sin(a*3.+i*PI)
		1:
			# Flat on the ground, sculling with the tail.
			var grip=s.get("hold",0.)>0.
			z.pivot.position.y=-.62+.4*sin(PI*clampf((t-.62)/.38,0.,1.))
			z.torso.rotation=Vector3(1.42-.35*draw-(.75 if grip else 0.),.14*sin(a),.1*sin(a*.5))
			z.head.rotation=Vector3(-1.05-.3*draw+(.6 if grip else 0.),-.1*sin(a),0)
			for j in 3:z.limbs[j].rotation=Vector3(-.07,0,(.2+.13*j)*sin(a*1.4-j*.9))
			for i in 2:
				var side=i*2-1
				z.arms[i].rotation=Vector3(-2.2+.7*sin(a+i*PI)-.7*go,.2*side,(.5-.3*go)*side)
				if grip:z.arms[i].rotation=Vector3(-1.5,-.5*side,.1*side)
		2:
			var full=1.-clampf(s.get("dry",0.)/2.,0.,1.)
			z.torso.rotation=Vector3(-.1+.05*sin(a)-.16*draw,z.torso.rotation.y,.1*sin(a*.5))
			var swell=lerpf(.62,1.,full)+.34*draw+.018*sin(a*2.)-.3*go
			z.limbs[0].scale=Vector3(swell,lerpf(.8,1.,full)+.18*draw,swell)
			z.limbs[0].rotation.x=.05*sin(a*2.)
			z.head.rotation.x=-.1-.5*draw+.6*go
			for i in 2:z.arms[i].rotation=Vector3(-.3+.15*sin(a+i*PI),0,(i*2-1)*(.42+.5*draw))
		3:
			var sunk=s.get("sunk",0.)
			z.pivot.position.y=-1.19*sunk
			z.torso.rotation.x=.42-.2*sunk-.45*draw+.6*go
			z.head.rotation.x=-.3-.15*sunk
			for i in 2:
				var side=i*2-1
				z.arms[i].rotation=Vector3(-.7-1.5*draw-.9*go+.12*sin(a+i*2.),0,side*(.35+.8*draw-.6*go))
		4:
			z.torso.rotation.x=.28+.05*sin(a)-.24*draw
			z.head.rotation.x=-.22-.2*draw+.03*sin(a*.7)
			z.limbs[0].rotation.x=.16+.62*maxf(draw,go)+.05*sin(a)
			z.limbs[1].position=Vector3(.06*sin(a*.8),.48+.05*sin(a*1.3),.46)
			z.limbs[1].scale=Vector3.ONE*(1.+.75*maxf(draw,go))
			z.limbs[1].visible=s.get("lamp",1.)>0.
			for i in 2:z.arms[i].rotation=Vector3(-.75+.15*sin(a+i*PI),0,(i*2-1)*.25)
		5:
			z.torso.rotation.x=.3+.05*sin(a)-.22*draw+.5*go
			z.torso.rotation.z=.05*sin(a)
			z.arms[1].rotation.x=-.4+.8*draw-1.5*go+.2*sin(a)
			z.arms[0].rotation.x=-.45-.2*sin(a)
			z.pivot.position.y=-.05*draw
			var left=s.get("plates",4)
			for j in 4:z.limbs[j].visible=j<left
		6:
			var up=sin(PI*clampf((t-.4)/.6,0.,1.)) if cast=="jet" else 0.
			z.pivot.position.y=2.7*up-.16*draw
			z.torso.rotation.x=.24-.2*draw+.35*up
			var stalled=s.get("stall",0.)>0.
			if stalled:z.torso.rotation.x=.75+.08*sin(a*4.)
			for i in 2:
				z.arms[i].rotation=Vector3(-.5-.6*up+(.3 if stalled else 0.)+.2*sin(a+i*PI),0,(i*2-1)*(.2+.9*up))
				z.thighs[i].rotation.x-=.7*up+.5*draw
				z.calves[i].rotation.x+=1.*up+.7*draw
		7:
			z.torso.rotation.x=.2+.04*sin(a)-.2*draw
			z.torso.rotation.z=.03*sin(a*7.)*maxf(draw,go)
			for i in 2:z.arms[i].rotation=Vector3(-.45-1.3*maxf(draw,go)+.12*sin(a+i*PI),0,(i*2-1)*(.3+.5*draw))
		8:
			z.torso.rotation.x=.18+.05*sin(a)-.1*draw
			z.arms[1].rotation=Vector3(-.85-.25*maxf(draw,go),-.15+(.55*sin(t*17.) if go>0. and t<1. else 0.),.1)
			z.arms[0].rotation=Vector3(-.95,.5,.1)
		9:
			z.torso.rotation.x=.24+.05*sin(a)+.45*clampf(s.get("lay",0.)*2.,0.,1.)
			z.arms[1].rotation.x=-.45+.1*sin(a*5.)
			z.arms[0].rotation.x=-.4-.15*sin(a)+.5*clampf(s.get("lay",0.)*2.,0.,1.)
