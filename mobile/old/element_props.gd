extends RefCounted
# Street fittings that take part in reactions. Each has a whole and a broken
# mesh, shared by every copy in the region.
const Geo=preload("res://old/geometry.gd")
const IRON="3c3b3a"
const CAST="6f6c65"
const RUST="7d4b30"
const BONE="d8cba4"
const WARN="d9a13f"
static var cache={}

static func mesh(kind,broken=false):
	var key=kind*2+int(broken)
	if not cache.has(key):
		var g=Geo.new()
		[gas,board,boiler,hydrant,coolant,tower,coil][kind].call(g,broken)
		cache[key]=g.mesh(Geo.Paint.MACHINE)
	return cache[key]

static func node(parent,kind,broken=false):
	var n=MeshInstance3D.new()
	n.mesh=mesh(kind,broken)
	parent.add_child(n)
	return n

static func valve(g,p,r,tint):
	for i in 3:
		var d=Vector3(cos(i*PI/3.),sin(i*PI/3.),0)*r
		g.rod(p-d,p+d,.022,tint)
	for i in 8:
		var a=Vector3(cos(i*PI/4.),sin(i*PI/4.),0)*r
		var b=Vector3(cos((i+1)*PI/4.),sin((i+1)*PI/4.),0)*r
		g.rod(p+a,p+b,.031,tint)
	g.solid(p,Vector3(.09,.09,.09),IRON)

static func flash_sign(g,p,s):
	g.box(p,Vector3(.36,.36,.03)*s,"e3b23c",Vector3(0,0,.785))
	g.box(p+Vector3(.03,.06,.025)*s,Vector3(.07,.17,.02)*s,"2a2723",Vector3(0,0,-.45))
	g.box(p+Vector3(-.03,-.06,.025)*s,Vector3(.07,.17,.02)*s,"2a2723",Vector3(0,0,-.45))

static func gas(g,broken):
	g.box(Vector3(0,.06,0),Vector3(1.7,.12,.9),"8f887c")
	for x in [-.62,.62]:
		g.rod(Vector3(x,.1,0),Vector3(x,.98 if not broken or x<0 else .46,0),.075,WARN)
		g.solid(Vector3(x,.2,0),Vector3(.25,.08,.25),IRON)
	if broken:
		g.rod(Vector3(.62,.46,0),Vector3(.8,.66,.14),.066,WARN,.5)
		g.solid(Vector3(.05,.27,.24),Vector3(.72,.4,.44),"a38a4c",.8,Vector3(.5,.4,.24))
		g.box(Vector3(-.2,.15,.52),Vector3(.5,.03,.36),"c9b98c",Vector3(.06,.5,.1))
		g.rod(Vector3(-.62,.98,0),Vector3(-.3,1.05,.05),.07,WARN,.6)
		g.solid(Vector3(.62,.13,0),Vector3(.8,.04,.7),"3a332c",.7,Vector3.ZERO,7)
		return
	g.rod(Vector3(-.62,.98,0),Vector3(.62,.98,0),.075,WARN)
	for x in [-.3,.3]:g.solid(Vector3(x,.98,0),Vector3(.13,.24,.24),IRON)
	g.solid(Vector3(0,.76,.03),Vector3(.74,.52,.42),"b9a468",.92)
	g.box(Vector3(0,.8,.25),Vector3(.44,.26,.03),"efe6c8")
	for i in 4:g.box(Vector3(-.13+i*.085,.82,.27),Vector3(.05,.1,.02),"2f2d2a")
	g.solid(Vector3(0,1.12,0),Vector3(.44,.2,.44),"c4b078",.7,Vector3.ZERO,10)
	valve(g,Vector3(-.62,.62,.12),.17,"b23a26")
	g.box(Vector3(.62,.62,.1),Vector3(.3,.3,.03),"c23a27",Vector3(0,0,.785))
	g.solid(Vector3(.62,.62,.13),Vector3(.12,.2,.03),"f6e3b0",.2,Vector3.ZERO,5)
	for x in [-.78,.78]:
		for z in [-.38,.38]:
			g.rod(Vector3(x,.1,z),Vector3(x,.66,z),.045,"b9422c")
			g.box(Vector3(x,.5,z),Vector3(.11,.09,.11),BONE)

static func board(g,broken):
	var skin="6c7a6d"
	g.box(Vector3(0,.09,0),Vector3(1.42,.18,.78),"8d867b")
	g.box(Vector3(0,.96,-.05),Vector3(1.24,1.56,.5),skin if not broken else "4e5650")
	g.solid(Vector3(0,1.8,-.03),Vector3(1.38,.12,.66),"4c5650",.94,Vector3.ZERO,4)
	for x in [-.6,.6]:g.box(Vector3(x,.96,.2),Vector3(.07,1.56,.06),"49514b")
	if broken:
		g.box(Vector3(0,.96,.2),Vector3(1.08,1.42,.04),"201f20")
		for i in 6:g.box(Vector3(-.36+.36*(i%3),1.32-.5*(i/3),.24),Vector3(.24,.32,.07),["7c7a70","3a3736","8a5238"][i%3])
		for i in 5:
			var x=-.4+i*.2
			g.rod(Vector3(x,1.05,.26),Vector3(x+.1*sin(i*3.),.48,.42+.05*i),.022,["c84a2c","3d6f9a","d8b33e"][i%3])
		g.box(Vector3(.93,.72,.42),Vector3(.55,1.36,.05),skin,Vector3(.1,-1.05,.14))
		g.box(Vector3(-.5,.21,.72),Vector3(.55,.04,1.2),skin,Vector3(0,.34,.03))
		g.solid(Vector3(0,.2,.3),Vector3(1.1,.03,.6),"2c2724",.8,Vector3.ZERO,7)
		return
	for s in [-1,1]:
		g.box(Vector3(.28*s,.95,.21),Vector3(.52,1.42,.05),"7e8d7e")
		for i in 5:g.box(Vector3(.28*s,.45+i*.07,.245),Vector3(.36,.026,.02),"3d443f")
		g.box(Vector3(.07*s,1.,.25),Vector3(.05,.2,.05),BONE)
	flash_sign(g,Vector3(-.28,1.32,.25),.95)
	flash_sign(g,Vector3(.28,1.32,.25),.95)
	g.rod(Vector3(-.47,1.8,-.1),Vector3(-.47,2.5,-.1),.05,IRON)
	g.solid(Vector3(-.47,2.56,-.1),Vector3(.2,.16,.2),"f0a63a")
	g.rod(Vector3(.66,.2,-.12),Vector3(.66,1.5,-.12),.055,IRON)

static func boiler(g,broken):
	var shell="a86f43"
	for x in [-.62,.62]:
		g.box(Vector3(x,.3,0),Vector3(.18,.6,.86),IRON)
	g.rod(Vector3(-1.05,.98,0),Vector3(1.05,.98,0),.56,shell,1.,14)
	for x in [-1.05,-.38,.38,1.05]:g.rod(Vector3(x-.035,.98,0),Vector3(x+.035,.98,0),.6,"5d4a3a",1.,14)
	for s in [-1,1]:g.rod(Vector3(1.05*s,.98,0),Vector3(1.24*s,.98,0),.52,"8b5a37",.7,14)
	g.rod(Vector3(-.7,1.5,0),Vector3(-.7,2.35,0),.12,CAST)
	g.solid(Vector3(-.7,2.42,0),Vector3(.42,.13,.42),IRON,.6,Vector3.ZERO,10)
	if broken:
		g.solid(Vector3(.14,1.03,.52),Vector3(.7,.62,.12),"1d1a1b",.75,Vector3(.1,0,.2),6)
		for i in 7:
			var a=i*TAU/7.
			g.solid(Vector3(.14+cos(a)*.4,1.03+sin(a)*.34,.62),Vector3(.2,.24,.05),shell,.2,Vector3(sin(a)*.8,cos(a)*.8,a),4)
		g.rod(Vector3(.75,1.5,0),Vector3(.98,1.86,.2),.08,CAST)
		return
	g.rod(Vector3(.55,1.5,0),Vector3(.55,1.86,0),.075,CAST)
	g.rod(Vector3(.55,1.86,0),Vector3(1.12,1.86,0),.075,CAST)
	g.rod(Vector3(1.12,1.86,0),Vector3(1.12,.1,0),.075,CAST)
	valve(g,Vector3(1.12,1.2,.13),.2,"b23a26")
	g.rod(Vector3(.12,1.06,.5),Vector3(.12,1.06,.66),.17,BONE,1.,12)
	g.box(Vector3(.16,1.1,.68),Vector3(.13,.025,.02),"b23a26",Vector3(0,0,.7))
	g.box(Vector3(-.62,1.02,.57),Vector3(.34,.3,.03),"d8a33c",Vector3(-.1,0,0))
	for i in 3:g.rod(Vector3(-.72+.1*i,.93,.6),Vector3(-.7+.1*i,1.1,.6),.018,"2b2724")

static func hydrant(g,broken):
	var red="b13a28"
	g.solid(Vector3(0,.07,0),Vector3(.62,.14,.62),CAST,.9,Vector3.ZERO,10)
	if broken:
		g.solid(Vector3(0,.23,0),Vector3(.38,.2,.38),red,.9,Vector3(.05,0,.06),10)
		g.solid(Vector3(0,.33,0),Vector3(.22,.04,.22),"1f2326",1.,Vector3.ZERO,8)
		g.solid(Vector3(.8,.19,.42),Vector3(.4,.62,.4),red,.8,Vector3(1.4,.6,0),10)
		g.rod(Vector3(.6,.17,.3),Vector3(.82,.25,.1),.1,"c9b27a")
		return
	g.solid(Vector3(0,.48,0),Vector3(.4,.72,.4),red,.9,Vector3.ZERO,12)
	g.solid(Vector3(0,.86,0),Vector3(.5,.08,.5),"8c2b1e",1.,Vector3.ZERO,12)
	g.solid(Vector3(0,.98,0),Vector3(.4,.2,.4),red,.4,Vector3.ZERO,12)
	g.solid(Vector3(0,1.12,0),Vector3(.12,.1,.12),"c9b27a",1.,Vector3.ZERO,5)
	for s in [-1,1]:
		g.rod(Vector3(.16*s,.62,0),Vector3(.33*s,.62,0),.11,"c9b27a",1.,8)
		g.rod(Vector3(.33*s,.62,0),Vector3(.37*s,.62,0),.06,IRON,1.,5)
	g.rod(Vector3(0,.58,.14),Vector3(0,.58,.32),.15,"c9b27a",1.,8)
	for i in 4:g.solid(Vector3(.1+.05*i,.42-.03*absf(i-1.5),.25),Vector3(.05,.05,.05),CAST)

static func coolant(g,broken):
	var skin="c9d6d4"
	g.box(Vector3(0,.09,0),Vector3(1.3,.18,1.05),"58616a")
	for x in [-.46,.46]:
		for z in [-.34,.34]:g.rod(Vector3(x,.12,z),Vector3(x*.9,.58,z*.9),.055,IRON)
	g.solid(Vector3(0,1.17,0),Vector3(1.,1.16,1.),skin,1.,Vector3.ZERO,14)
	g.solid(Vector3(0,1.84,0),Vector3(1.,.24,1.),"aebfc0",.5,Vector3.ZERO,14)
	g.solid(Vector3(0,.52,0),Vector3(.6,.2,.6),"aebfc0",1.6,Vector3.ZERO,14)
	for y in [.78,1.5]:g.solid(Vector3(0,y,0),Vector3(1.05,.07,1.05),"5b83a0",1.,Vector3.ZERO,14)
	if broken:
		g.solid(Vector3(.05,1.12,.48),Vector3(.52,.6,.1),"1f2d38",.7,Vector3(0,0,.2),6)
		for i in 9:
			var a=i*2.4
			g.solid(Vector3(cos(a)*.4,1.1+sin(a)*.4,.56),Vector3(.12,.34,.12),"e4f4f6",.1,Vector3(sin(a),0,-cos(a)),5)
		for i in 6:g.solid(Vector3(cos(i)*.75,.14,.35+sin(i*2.)*.5),Vector3(.28,.24,.24),"d7edf2",.2,Vector3(0,i,.2),5)
		return
	g.box(Vector3(0,1.16,.5),Vector3(.5,.46,.05),"3f7ca6")
	for i in 3:g.box(Vector3(0,1.16,.54),Vector3(.38,.05,.02),"f2fbff",Vector3(0,0,i*PI/3.))
	g.rod(Vector3(-.3,1.86,0),Vector3(-.3,2.16,0),.055,CAST)
	g.rod(Vector3(-.3,2.16,0),Vector3(.3,2.16,0),.055,CAST)
	g.rod(Vector3(.3,2.16,0),Vector3(.3,1.86,0),.055,CAST)
	valve(g,Vector3(0,2.2,.1),.14,"3f7ca6")
	g.rod(Vector3(.58,.3,.2),Vector3(.58,1.5,.2),.04,"8fb1bd")

const TANK=4.55
static func tower(g,broken):
	var leg="62605a"
	for s in [-1,1]:
		for t in [-1,1]:
			var foot=Vector3(.95*s,0,.95*t)
			g.solid(foot+Vector3.UP*.08,Vector3(.42,.16,.42),"8d867b")
			if broken:
				var h=.9+.5*absf(sin(s*2.+t))
				g.rod(foot,foot+Vector3(-.1*s,h,-.1*t),.085,leg)
				g.rod(foot+Vector3(-.1*s,h,-.1*t),foot+Vector3(.3,h+.24,.2*t),.07,RUST,.4)
			else:g.rod(foot,Vector3(.7*s,3.55,.7*t),.09,leg)
	if broken:return
	for k in 2:
		var y=1.+1.35*k
		var w=.9-.09*k
		for i in 4:
			var a=Vector3([-w,w,w,-w][i],y,[-w,-w,w,w][i])
			var b=Vector3([w,w,-w,-w][i],y,[-w,w,w,-w][i])
			g.rod(a,b,.05,leg)
			g.rod(Vector3(a.x,y-1.,a.z),Vector3(b.x,y,b.z),.03,RUST)
	drum(g)
	for x in [-.18,.18]:g.rod(Vector3(x,0,1.12),Vector3(x,5.4,1.2),.03,CAST)
	for i in 13:g.rod(Vector3(-.18,.4+i*.4,1.13),Vector3(.18,.4+i*.4,1.13),.024,CAST)

static func drum(g,c=TANK):
	g.solid(Vector3(0,c-.94,0),Vector3(2.5,.12,2.5),IRON,1.,Vector3.ZERO,14)
	g.solid(Vector3(0,c,0),Vector3(2.3,1.8,2.3),"a5603c",1.,Vector3.ZERO,14)
	for y in [-.62,0.,.62]:g.solid(Vector3(0,c+y,0),Vector3(2.37,.07,2.37),"5a4639",1.,Vector3.ZERO,14)
	g.solid(Vector3(0,c+1.18,0),Vector3(2.55,.6,2.55),"6f7a78",.12,Vector3.ZERO,14)
	g.solid(Vector3(0,c+1.54,0),Vector3(.24,.2,.24),IRON)
	for i in 10:
		var a=i*TAU/10.+.2
		g.box(Vector3(cos(a)*1.17,c+.1+.3*sin(i*4.),sin(a)*1.17),Vector3(.1,.5,.1),"7b4027")
	for s in [-1,1]:
		g.box(Vector3(.2*s,c+.1,1.13),Vector3(.1,.7,.06),BONE,Vector3(0,0,.3*s))

# The tank lying in the road, along local +Z.
static func fallen(parent):
	if not cache.has("fallen"):
		var g=Geo.new()
		for s in [-1,1]:
			g.rod(Vector3(.75*s,.2,.6),Vector3(.8*s,.42,4.),.085,"62605a")
			g.rod(Vector3(.7*s,1.1,1.6),Vector3(.75*s,.9,4.),.075,"62605a")
			g.rod(Vector3(.75*s,.2,1.4),Vector3(-.75*s,.6,3.3),.035,RUST)
		var old=g.frame
		g.frame=Transform3D(Basis(Vector3.RIGHT,PI*.5-.06),Vector3(0,1.02,0))
		drum(g,5.)
		g.frame=old
		g.solid(Vector3(.3,.9,6.25),Vector3(1.2,1.2,.3),"241f1f",.6,Vector3(.2,.3,0),7)
		cache["fallen"]=g.mesh(Geo.Paint.MACHINE)
	var n=MeshInstance3D.new()
	n.mesh=cache["fallen"]
	parent.add_child(n)
	return n

static func coil(g,broken):
	g.rod(Vector3.ZERO,Vector3(0,4.9 if not broken else 3.1,0),.13,"6b5039",.8)
	g.solid(Vector3(0,.12,0),Vector3(.5,.24,.5),"8d867b",.8)
	if broken:
		g.solid(Vector3(0,3.2,0),Vector3(.2,.5,.2),"2c2422",.2,Vector3(.2,0,.14),5)
		g.solid(Vector3(.72,.34,.42),Vector3(.62,.86,.62),"37393a",.8,Vector3(1.3,.5,.2),12)
		g.rod(Vector3(-.9,.12,.3),Vector3(.5,.2,.9),.07,"6b5039")
		g.rod(Vector3(0,2.7,0),Vector3(.5,1.5,.2),.03,IRON)
		g.rod(Vector3(.5,1.5,.2),Vector3(.62,.4,.45),.03,IRON)
		return
	g.rod(Vector3(-.95,4.5,0),Vector3(.95,4.5,0),.075,"6b5039")
	for x in [-.82,-.3,.3,.82]:
		g.solid(Vector3(x,4.68,0),Vector3(.14,.24,.14),"5f7f79",.6)
	for s in [-1,1]:
		var c=Vector3(.42*s,3.62,.1)
		g.solid(c,Vector3(.66,.98,.66),"7d8886",1.,Vector3.ZERO,12)
		for y in [-.4,0.,.4]:g.solid(c+Vector3.UP*y,Vector3(.72,.06,.72),"4b5250",1.,Vector3.ZERO,12)
		g.solid(c+Vector3.UP*.56,Vector3(.5,.16,.5),"5c6462",.5,Vector3.ZERO,12)
		for k in [-1,1]:
			g.solid(c+Vector3(.16*k,.76,0),Vector3(.12,.3,.12),"d0d5c6",.5)
			g.rod(c+Vector3(.16*k,.9,0),Vector3(.42*s+.4*k,4.62,0),.018,"242325")
		flash_sign(g,c+Vector3(0,0,.35),.72)
	g.rod(Vector3(.12,3.1,.1),Vector3(.12,1.3,.1),.04,IRON)
	g.box(Vector3(.1,1.2,.16),Vector3(.3,.42,.2),"6c7a6d")
