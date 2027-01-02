extends RefCounted
# Support vehicles for auxiliary.gd. Front is local +Z, metres, feet at Y=0.
const Geo=preload("res://old/geometry.gd")
const Marks=preload("res://old/ground_marks.gd")
const OLIVE="62633f"
const DARK="302e2c"
const IRON="4a4743"
const WORN="b98435"
const GLASS="22313a"
const LIGHT="ffe2a0"
const BONE="d8cba4"
static var cache={}

static func part(parent,key,fn,at=Vector3.ZERO,family=Geo.Paint.VEHICLE):
	if not cache.has(key):
		var g=Geo.new()
		fn.call(g)
		cache[key]=g.mesh(family)
	var n=MeshInstance3D.new()
	n.mesh=cache[key]
	n.position=at
	parent.add_child(n)
	return n

static func dozer(parent):
	var root=Node3D.new()
	parent.add_child(root)
	part(root,"dozer",func(g):
		g.solid(Vector3(0,1.02,-.25),Vector3(1.6,.72,3.3),WORN,.96)
		g.solid(Vector3(0,1.52,.72),Vector3(1.28,.62,1.55),WORN,.86)
		for i in 7:
			for s in [-1,1]:g.box(Vector3(.6*s,1.52,.2+i*.17),Vector3(.07,.36,.09),DARK,Vector3(.35,0,0))
		for i in 5:g.box(Vector3(-.4+.2*i,1.5,1.5),Vector3(.1,.44,.07),DARK)
		# Slatted cab: glass sits behind the armour, lamps above it.
		g.solid(Vector3(0,2.12,-.72),Vector3(1.5,1.5,1.4),OLIVE,.9)
		g.box(Vector3(0,2.36,.01),Vector3(1.12,.56,.06),GLASS,Vector3(-.09,0,0))
		for s in [-1,1]:g.box(Vector3(.72*s,2.36,-.72),Vector3(.06,.56,.95),GLASS)
		for i in 4:
			g.box(Vector3(0,2.14+i*.155,.12),Vector3(1.42,.055,.09),IRON,Vector3(-.09,0,0))
			for s in [-1,1]:g.box(Vector3(.83*s,2.14+i*.155,-.72),Vector3(.09,.055,1.32),IRON)
		g.box(Vector3(0,2.94,-.72),Vector3(1.66,.12,1.62),"52543a")
		for i in 4:
			g.solid(Vector3(-.6+.4*i,3.08,.02),Vector3(.26,.2,.18),DARK)
			g.box(Vector3(-.6+.4*i,3.08,.12),Vector3(.2,.14,.03),LIGHT)
		g.solid(Vector3(.52,3.12,-1.2),Vector3(.2,.24,.2),"f09a2c")
		g.rod(Vector3(-.42,1.8,.5),Vector3(-.42,2.72,.5),.09,DARK)
		g.rod(Vector3(-.42,2.72,.5),Vector3(-.42,2.84,.36),.1,"6a5a4a")
		# Ripper and spare plate at the back.
		for s in [-1,0,1]:
			g.rod(Vector3(.5*s,1.05,-1.9),Vector3(.5*s,.5,-2.45),.09,IRON)
			g.solid(Vector3(.5*s,.36,-2.5),Vector3(.12,.42,.2),IRON,.3,Vector3(.4,0,0))
		g.box(Vector3(0,1.08,-1.95),Vector3(1.5,.24,.22),IRON)
		g.box(Vector3(0,1.62,-1.62),Vector3(1.2,.62,.3),"52543a")
		for i in 3:g.box(Vector3(-.36+.36*i,1.62,-1.8),Vector3(.26,.42,.06),BONE)
		for s in [-1,1]:
			var x=1.12*s
			for z in [-1.45,1.35]:
				g.rod(Vector3(x-.2,.55,z),Vector3(x+.2,.55,z),.46,DARK,1.,12)
				g.rod(Vector3(x+.21*s,.55,z),Vector3(x+.25*s,.55,z),.26,WORN,1.,10)
			for i in 5:g.rod(Vector3(x-.18,.27,-1.+i*.48),Vector3(x+.22,.27,-1.+i*.48),.17,IRON,1.,8)
			g.box(Vector3(x,.62,-.05),Vector3(.3,.34,2.6),"52543a")
			for i in 13:
				var z=-1.62+i*.28
				g.box(Vector3(x,1.03,z),Vector3(.5,.09,.2),DARK if i%2 else "3b3833")
				g.box(Vector3(x,.06,z),Vector3(.5,.1,.2),DARK if i%2 else "3b3833")
			for z in [-1.9,1.8]:
				for k in 3:g.box(Vector3(x,.3+.26*k,z+(.05 if k==1 else -.06)*signf(z)),Vector3(.5,.18,.1),DARK if k%2 else "3b3833"))
	var blade=part(root,"blade",func(g):
		for i in 5:
			g.box(Vector3(0,.16+i*.27,.2-.13*sin(i*.78)),Vector3(3.7,.3,.12),"9a8a68" if i<2 else WORN,Vector3(-.36+.2*i,0,0))
		g.box(Vector3(0,.05,.27),Vector3(3.76,.14,.1),"a9a59a")
		g.box(Vector3(0,1.36,.12),Vector3(3.7,.12,.2),IRON)
		for i in 9:g.box(Vector3(-1.6+.4*i,1.18,.26),Vector3(.2,.24,.03),DARK if i%2 else "e3b23c",Vector3(-.1,0,.5))
		for s in [-1,1]:
			g.solid(Vector3(1.86*s,.72,.22),Vector3(.12,1.36,.5),IRON)
			g.rod(Vector3(1.2*s,.5,.05),Vector3(1.2*s,.5,-2.1),.12,IRON)
			g.rod(Vector3(.55*s,1.,.05),Vector3(.5*s,1.4,-.9),.07,"a9a59a")
			g.rod(Vector3(.5*s,1.4,-.9),Vector3(.48*s,1.55,-1.3),.12,DARK)
		for i in 6:g.solid(Vector3(-1.5+i*.6,.32+.1*(i%3),.36),Vector3(.5,.28,.22),"6b4f38",.4,Vector3(.3,i,.2),5),Vector3(0,0,2.15))
	return {"root":root,"blade":blade,"wheels":[]}

static func wheel(root,p,r=.5):
	var n=part(root,"wheel",func(g):
		g.rod(Vector3(-.17,0,0),Vector3(.17,0,0),.5,"28262a",1.,14)
		for i in 10:g.box(Vector3(0,sin(i*TAU/10.)*.49,cos(i*TAU/10.)*.49),Vector3(.36,.07,.1),"1f1d20",Vector3(-i*TAU/10.,0,0))
		for s in [-1,1]:
			g.rod(Vector3(.17*s,0,0),Vector3(.2*s,0,0),.31,"7a7460",1.,10)
			for i in 5:g.solid(Vector3(.22*s,.19*sin(i*TAU/5.),.19*cos(i*TAU/5.)),Vector3(.05,.06,.06),IRON),p)
	n.scale=Vector3(1,r/.5,r/.5)
	return n

# Six-wheel army chassis with a blunt cab, shared by both trucks.
static func chassis(g,paint):
	g.box(Vector3(0,.78,-.3),Vector3(1.1,.3,5.6),DARK)
	g.solid(Vector3(0,1.34,2.05),Vector3(2.2,.96,1.5),paint,.97)
	g.solid(Vector3(0,2.18,1.72),Vector3(2.1,.9,1.5),paint,.86)
	g.box(Vector3(0,2.2,2.45),Vector3(1.72,.56,.08),GLASS,Vector3(-.17,0,0))
	g.box(Vector3(0,2.2,2.49),Vector3(.08,.6,.08),paint,Vector3(-.17,0,0))
	g.box(Vector3(0,2.67,1.7),Vector3(1.9,.1,1.4),Color(paint).darkened(.16))
	for s in [-1,1]:
		g.box(Vector3(1.03*s,2.2,1.72),Vector3(.06,.5,.86),GLASS)
		g.rod(Vector3(1.05*s,2.1,2.4),Vector3(1.4*s,2.3,2.42),.03,IRON)
		g.box(Vector3(1.42*s,2.32,2.42),Vector3(.09,.36,.18),IRON)
		g.solid(Vector3(.78*s,1.3,2.82),Vector3(.34,.3,.14),LIGHT)
		g.box(Vector3(.78*s,1.3,2.88),Vector3(.42,.05,.08),IRON)
		g.solid(Vector3(1.16*s,1.12,2.0),Vector3(.3,.2,1.3),Color(paint).darkened(.12))
		g.box(Vector3(1.16*s,1.12,-1.5),Vector3(.3,.1,2.3),Color(paint).darkened(.12))
		g.box(Vector3(.95*s,.72,.35),Vector3(.5,.42,.8),"57583f")
	for i in 6:g.box(Vector3(-.4+.16*i,1.36,2.82),Vector3(.07,.48,.06),DARK)
	g.box(Vector3(0,.86,2.96),Vector3(2.3,.3,.18),IRON)
	g.rod(Vector3(-.5,.86,3.02),Vector3(-.5,.86,3.2),.06,"a9a59a")
	g.rod(Vector3(-1.02,1.3,.86),Vector3(-1.02,2.95,.86),.075,DARK)

static func axles(root):
	var all=[]
	for z in [2.05,-1.05,-2.1]:
		for s in [-1,1]:all.append(wheel(root,Vector3(1.08*s,.5,z)))
	return all

static func engineer(parent):
	var root=Node3D.new()
	parent.add_child(root)
	part(root,"engineer",func(g):
		chassis(g,OLIVE)
		g.box(Vector3(0,1.16,-1.15),Vector3(2.3,.14,3.5),"8a6a45")
		for s in [-1,1]:
			for i in 4:g.rod(Vector3(1.12*s,1.2,.4-i*.95),Vector3(1.12*s,1.86,.4-i*.95),.045,IRON)
			g.box(Vector3(1.13*s,1.52,-1.05),Vector3(.05,.13,3.),"8a6a45")
		# Load: sandbags, planks and a crate of stakes.
		for i in 9:g.solid(Vector3(-.62+.62*(i%3),1.36+.24*(i/3),-.3-.12*(i/3)),Vector3(.64,.27,.46),["a08d62","8f7d56","b09a6c"][(i*2)%3],.76,Vector3(0,.1*sin(i*3.),0),8)
		for i in 6:g.box(Vector3(-.75+.13*i,1.32+.09*(i%2),-1.85),Vector3(.12,.08,1.9),["b98b58","a27645"][i%2],Vector3(0,.02*i,0))
		g.box(Vector3(.62,1.5,-1.75),Vector3(.8,.56,.9),"57603f")
		for i in 5:g.rod(Vector3(.36+.12*i,1.7,-1.75),Vector3(.34+.13*i,2.2,-1.7),.03,"b98b58")
		# Folding crane behind the cab.
		g.solid(Vector3(0,1.7,.72),Vector3(.5,1.,.42),WORN)
		g.rod(Vector3(0,2.2,.72),Vector3(.2,3.25,.5),.12,WORN)
		g.rod(Vector3(.2,3.25,.5),Vector3(.3,2.86,-1.7),.09,WORN,.8)
		g.rod(Vector3(.3,2.86,-1.7),Vector3(.3,2.4,-1.72),.025,DARK)
		g.solid(Vector3(.3,2.34,-1.72),Vector3(.16,.2,.1),IRON)
		for s in [-1,1]:g.box(Vector3(1.12*s,1.35,1.72),Vector3(.03,.34,.34),"e3b23c",Vector3(0,0,0))
		g.solid(Vector3(0,2.84,1.7),Vector3(.5,.18,.24),"f09a2c"))
	return {"root":root,"wheels":axles(root)}

static func siren(parent):
	var root=Node3D.new()
	parent.add_child(root)
	part(root,"siren",func(g):
		var paint="8d8a74"
		chassis(g,paint)
		g.solid(Vector3(0,1.72,-1.2),Vector3(2.2,1.2,3.3),paint,.97)
		for s in [-1,1]:
			g.box(Vector3(1.11*s,1.78,-1.2),Vector3(.04,.34,3.1),"a33c28")
			for i in 5:g.box(Vector3(1.12*s,1.36,-.2-i*.16),Vector3(.04,.24,.08),DARK)
			for i in 3:g.solid(Vector3(1.14*s,2.12,-.2-i*1.),Vector3(.06,.22,.36),"e8e0c6")
		g.box(Vector3(0,2.36,-1.2),Vector3(2.,.08,3.1),"6a6856")
		g.solid(Vector3(-.5,2.58,-2.3),Vector3(.8,.42,.7),"57603f")
		for i in 4:g.box(Vector3(-.5,2.58+.09*(i-1.5),-2.67),Vector3(.6,.04,.04),DARK)
		g.rod(Vector3(-.2,2.4,-2.1),Vector3(0,2.9,-1.),.04,"b8482c")
		for s in [-1,1]:
			g.solid(Vector3(.6*s,2.82,1.7),Vector3(.3,.2,.24),"d8452e")
			g.solid(Vector3(.8*s,2.5,-2.6),Vector3(.18,.2,.18),"f09a2c"))
	# Horns turn on a mast that rises once the truck has stopped.
	var mast=part(root,"horns",func(g):
		g.rod(Vector3(0,-.6,0),Vector3(0,1.62,0),.1,IRON)
		g.box(Vector3(0,1.22,0),Vector3(1.5,.1,.12),IRON)
		g.box(Vector3(0,1.22,0),Vector3(.12,.1,1.5),IRON)
		for i in 4:
			var d=Vector3(sin(i*PI*.5),0,cos(i*PI*.5))
			for k in 2:
				var c=Vector3(0,1.02+.62*k,0)+d*.32
				g.rod(c,c+d*.3,.11,DARK,1.,8)
				g.rod(c+d*.26,c+d*.82,.13,"c9bf9e" if k else "a9a184",2.6,12)
				g.rod(c+d*.825,c+d*.84,.31,"2b2624",1.,12)
				g.rod(c+d*.8,c+d*.9,.05,"b8482c",1.,6)
		g.solid(Vector3(0,1.76,0),Vector3(.3,.22,.3),"d8452e"),Vector3(0,2.45,-1.1))
	return {"root":root,"mast":mast,"wheels":axles(root)}

# High-wing drop plane with a canister rack under each wing.
static func plane(parent):
	var root=Node3D.new()
	parent.add_child(root)
	part(root,"dropper",func(g):
		var paint="6f7354"
		g.rod(Vector3(0,1.4,-.6),Vector3(0,1.42,1.5),.62,paint,.92,10)
		g.rod(Vector3(0,1.42,1.5),Vector3(0,1.36,2.5),.57,"5a5d45",.72,10)
		g.rod(Vector3(0,1.4,-.6),Vector3(0,1.75,-3.9),.62,paint,.26,10)
		g.solid(Vector3(0,2.,.95),Vector3(1.02,.62,1.5),GLASS,.74)
		g.box(Vector3(0,2.36,.62),Vector3(9.4,.17,1.36),paint)
		g.box(Vector3(0,2.45,.72),Vector3(9.4,.05,.6),"82865f")
		for s in [-1,1]:
			g.box(Vector3(4.3*s,2.46,.62),Vector3(.7,.06,1.38),"c9652f")
			g.box(Vector3(3.1*s,2.38,-.14),Vector3(2.7,.07,.3),"5a5d45")
			g.rod(Vector3(.5*s,1.2,.7),Vector3(2.5*s,2.3,.7),.055,IRON)
			g.rod(Vector3(.4*s,1.,.9),Vector3(1.1*s,.42,.9),.07,IRON)
			g.rod(Vector3(1.*s,.38,.9),Vector3(1.2*s,.38,.9),.32,"28262a",1.,12)
			g.box(Vector3(.95*s,1.86,-3.6),Vector3(1.7,.08,.72),paint)
			g.box(Vector3(2.1*s,2.12,.55),Vector3(1.15,.1,.3),IRON)
			for i in 3:
				g.rod(Vector3((1.72+.4*i)*s,1.94,.1),Vector3((1.72+.4*i)*s,1.94,1.),.15,["d8d2bd","c9652f","d8d2bd"][i],1.,8)
		g.solid(Vector3(0,2.4,-3.7),Vector3(.12,1.3,.86),paint,.6,Vector3.ZERO,4,Vector3(0,0,-.2))
		g.box(Vector3(0,2.86,-3.86),Vector3(.13,.3,.6),"c9652f")
		g.rod(Vector3(0,1.36,2.5),Vector3(0,1.36,2.82),.18,"c9652f",.3,8)
		for i in 5:g.box(Vector3(0,1.36,2.2+.05*i),Vector3(1.02-.04*i,.03,.03),DARK),Vector3.ZERO,Geo.Paint.AIRCRAFT)
	var prop=part(root,"airscrew",func(g):
		for i in 3:
			var d=Vector3(cos(i*TAU/3.),sin(i*TAU/3.),0)
			g.rod(d*.1,d*1.05,.085,"2f2d2b",.55)
			g.rod(d*1.05,d*1.16,.05,"e3b23c"),Vector3(0,1.36,2.66))
	return {"root":root,"prop":prop,"wheels":[]}

static func canister(parent):
	return part(parent,"canister",func(g):
		g.rod(Vector3(0,-.36,0),Vector3(0,.36,0),.17,"d8d2bd",1.,10)
		for y in [-.3,0.,.3]:g.rod(Vector3(0,y-.03,0),Vector3(0,y+.03,0),.19,"5a5d45",1.,10)
		g.rod(Vector3(0,.36,0),Vector3(0,.48,0),.09,"c9652f"))

static func flare(parent):
	return part(parent,"flare",func(g):
		g.rod(Vector3(0,-.2,0),Vector3(0,.24,0),.1,"b8482c",1.,8)
		g.solid(Vector3(0,-.28,0),Vector3(.3,.24,.3),"fff3c8",.4)
		for i in 6:
			var d=Vector3(cos(i*TAU/6.),0,sin(i*TAU/6.))
			g.rod(Vector3(0,.24,0),d*.86+Vector3(0,1.32,0),.014,BONE)
			var e=Vector3(cos((i+1)*TAU/6.),0,sin((i+1)*TAU/6.))
			g.tri(d*.9+Vector3(0,1.3,0),Vector3(0,1.78,0),e*.9+Vector3(0,1.3,0),Color("d9cba0" if i%2 else "b9603a"))
			g.tri(d*.9+Vector3(0,1.3,0),e*.9+Vector3(0,1.3,0),Vector3(0,1.78,0),Color("d9cba0" if i%2 else "b9603a")))

# Low works stop bodies, not bullets: the crew shoots over them.
static func berm(parent):
	return part(parent,"berm",func(g):
		for i in 11:
			var x=-1.6+i*.32
			g.solid(Vector3(x,.3+.07*sin(i*2.3),.05*cos(i*3.)),Vector3(.72,.72+.16*sin(i*1.7),1.1),["6b4f38","7d6143","5b4532"][i%3],.42,Vector3(.06*sin(i),i*.8,.05*cos(i*2.)),6)
		for i in 3:
			g.solid(Vector3(-1.15+i*1.15,.62,.05),Vector3(.98,.62,.42),["a39c8c","8f887c","aaa394"][i],.55,Vector3(.14*(i-1),.14*(i-1),.1-.12*i),4)
			g.rod(Vector3(-1.4+i*1.15,.8,.05),Vector3(-1.62+i*1.2,1.32,-.1),.028,"7d4b30")
		g.box(Vector3(.1,.82,.42),Vector3(3.1,.24,.06),"a9a59a",Vector3(.2,.03,.07))
		g.box(Vector3(-.75,.42,.62),Vector3(1.4,.13,.34),"8a5238",Vector3(.4,.3,.1)),Vector3.ZERO,Geo.Paint.STRUCTURE)

static func sandbags(parent):
	return part(parent,"sandbags",func(g):
		for row in 4:
			for i in 5-row%2:
				var x=-.94+i*.47+.235*(row%2)
				g.solid(Vector3(x,.15+row*.25,.03*sin(i*2.+row)),Vector3(.52,.28,.5-.04*row),["a08d62","8f7d56","b09a6c"][(i+row*2)%3],.78,Vector3(0,.09*sin(i*5.+row),0),8)
		for s in [-1,1]:
			g.rod(Vector3(1.02*s,0,-.3),Vector3(1.02*s,1.24,-.26),.055,"8a6a45")
			g.rod(Vector3(1.02*s,.9,-.27),Vector3(1.02*s,.05,-.85),.045,"8a6a45")
		g.box(Vector3(0,1.06,-.24),Vector3(2.2,.16,.07),"a27645")
		for i in 12:
			var x=-.98+i*.178
			g.rod(Vector3(x,1.2+.07*(i%2),.02),Vector3(x+.18,1.27-.07*(i%2),.1*(i%2*2-1)),.014,"8d8a84"),Vector3.ZERO,Geo.Paint.BURLAP)
