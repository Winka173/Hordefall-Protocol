extends RefCounted
# Street furniture for the central sectors. Natural things join the outdoor
# ground mesh, built things one shared machine mesh, so a whole sector costs
# one extra draw call. Each prop returns its collision strips [x, z, w, d].
const Geo=preload("res://old/geometry.gd")
const P=preload("res://old/landmark_parts.gd")
const RIGID=["crosswalk","bays","tram","buffer","court","helipad","berm","silohatch","mast","cooler","lamp","truck","pumps"]
const NATURAL=["hedge","sandpit","trench","graves","picket","oak","planter","papers","logs","stump","pine","crops","bales","reeds","snag","boards","heap","boulder","drift","crosswalk","bays","court","helipad","embers","berm","ties","ruin","tent","hesco","bodies"]
const Far=preload("res://old/far_props.gd")
const FLESH=["roots","pods","ribs","cocoon"]

static func wall(arena,p,yaw,v):arena.walls.append([p+Vector2(v[0],v[1]).rotated(-yaw),yaw,Vector2(v[2],v[3])*.5])

static func place(arena,hard,kind,p,yaw,args=[]):
	var opt=args[0] if args else null
	arena.fixtures.append([kind,p,yaw,opt])
	if Far.has(kind):return Far.place(arena,hard,kind,p,yaw,args)
	match kind:
		"car":return arena.car(p,yaw+PI*.5,opt,args.size()>1)
		"fleet":return preload("res://old/fleet.gd").park(arena,p,yaw+PI*.5,opt)
		"truck":return arena.truck(p,yaw+PI*.5)
		"bags":return arena.bags(p,yaw)
		"fence":return arena.fence(p,yaw)
		"lamp":return arena.lamp(p)
		"pumps":return arena.pumps(p)
		"tyres":return arena.tires(p)
		"sign","billboard":return board(arena,hard,kind=="sign",p,yaw,opt)
		"helipad":return helipad(arena,arena.stock,p,yaw)
	var g=arena.stock if kind in NATURAL else hard
	g.at(Vector3(p.x,0,p.y),yaw)
	for v in draw(g,kind,args,p.x*1.7+p.y):wall(arena,p,yaw,v)
	g.at()

static func helipad(_arena,g,p,yaw):
	for i in 32:
		g.at(Vector3(p.x,0,p.y),i*TAU/32)
		if (i*7)%11>1:g.box(Vector3(0,.032,3.4),Vector3(.62,.025,.2),"dad5cb")
	g.at(Vector3(p.x,0,p.y),yaw)
	for x in [-1,1]:g.box(Vector3(x*.85,.04,0),Vector3(.4,.03,3.5),"dad5cb")
	g.box(Vector3(0,.04,0),Vector3(1.7,.03,.4),"dad5cb")

static func board(arena,g,small,p,yaw,text):
	g.at(Vector3(p.x,0,p.y),yaw)
	var w=2.9 if small else 5.6
	var h=2.3 if small else 4.
	for s in [-1,1]:
		g.rod(Vector3(s*w*.36,0,-.1),Vector3(s*w*.36,h+.5,-.1),.1,P.CAST)
		if not small:g.rod(Vector3(s*w*.36,2.5,-.1),Vector3(s*w*.3,0,-1.2),.07,P.IRON)
	g.box(Vector3(0,h,0),Vector3(w,1.35 if small else 2.3,.14),"8f3d2c" if small else "4d6a55")
	g.box(Vector3(0,h,.03),Vector3(w-.2,(1.35 if small else 2.3)-.2,.12),"5a3a30" if small else "3b5545")
	for i in 5:g.solid(Vector3((i-2)*w*.19,h-.4+.5*sin(i*2.6),.1),Vector3(.3+.1*sin(i*4.),.02,.2),P.RUST,.6,Vector3(PI*.5,0,i),6)
	if not small:
		for i in 3:g.box(Vector3((i-1)*1.6,h+1.35,.5),Vector3(.3,.16,.3),P.IRON,Vector3(.5,0,0))
		g.box(Vector3(0,h-1.35,.3),Vector3(w,.07,.6),P.CAST)
	var label=Label3D.new()
	arena.add_child(label)
	label.font=preload("res://old/BarlowCondensed-ExtraBold.ttf")
	label.font_size=78
	label.pixel_size=.009 if small else .0135
	label.modulate=Color("e6d3a0")
	label.text=text
	label.rotation.y=yaw
	label.position=g.frame*Vector3(0,h,.12)
	for s in [-1,1]:wall(arena,p,yaw,[s*w*.36,-.1,.26,.26])
	g.at()

static func rails(arena,yaw):
	var g=arena.stock
	g.at(Vector3.ZERO,yaw)
	for i in 43:g.box(Vector3(i-21,.023,3.6),Vector3(.21,.075,3.2),"594639")
	for off in [-1,1]:g.box(Vector3(0,.099,3.6+off),Vector3(45,.119,.14),"898587")
	for i in 90:g.solid(Vector3(sin(i*5.1)*21.,.05,3.6+1.7*sin(i*3.3)),Vector3(.2,.12,.18),"6d655d",.6,Vector3(0,i,0),5)
	g.at()

static func draw(g,kind,args,n):
	var opt=args[0] if args else null
	match kind:
		"laundry":
			for s in [-1,1]:
				g.rod(Vector3(s*1.6,0,0),Vector3(s*1.63,1.75,0),.05,P.WOOD)
				g.box(Vector3(s*1.63,1.7,0),Vector3(.07,.07,.8),P.WOOD)
			for z in [-.32,.32]:g.rod(Vector3(-1.6,1.72,z),Vector3(1.6,1.68,z),.014,"3a3836",1.,3)
			for i in 6:
				if (i+int(absf(n)))%5==0:continue
				var z=.32 if i%2 else -.32
				var tint=["b7b2a4","7d8f98","9a4a3a","c2a35a","6f7f62","a89a88"][i]
				g.box(Vector3(i*.5-1.25,1.36,z+.05),Vector3(.42,.62,.03),tint,Vector3(.12,0,.05*sin(i*3.)))
				g.box(Vector3(i*.5-1.25,1.05,z+.1),Vector3(.38,.14,.025),Color(tint).darkened(.2),Vector3(.24,0,.07*sin(i*3.)))
			g.solid(Vector3(.5,.16,.5),Vector3(.6,.3,.42),"4f6f82",1.1)
			g.solid(Vector3(.5,.32,.5),Vector3(.5,.14,.34),"c8c2b2",.7)
			return [[-1.6,0,.2,.6],[1.6,0,.2,.6]]
		"shed":
			g.box(Vector3(0,.06,0),Vector3(2.3,.12,1.9),"77706a")
			g.box(Vector3(0,1.02,0),Vector3(2.,1.9,1.6),"7a5f45")
			for i in 8:
				g.box(Vector3(i*.27-.95,1.02,.81),Vector3(.24,1.86,.04),"8a6b4c" if i%2 else "7d6146")
				for s in [-1,1]:g.box(Vector3(s*1.02,1.02,i*.2-.7),Vector3(.04,1.86,.18),"80644a" if i%2 else "745a42")
			g.box(Vector3(0,2.1,0),Vector3(2.4,.09,2.),"5b6a6a",Vector3(.13,0,0))
			for i in 9:g.box(Vector3(i*.28-1.12,2.17,0),Vector3(.05,.06,1.98),"6f7f7e",Vector3(.13,0,0))
			g.box(Vector3(-.25,.94,.85),Vector3(.86,1.6,.05),"5b4635")
			g.box(Vector3(-.25,.98,.89),Vector3(.94,.1,.04),"6d5540",Vector3(0,0,.7))
			g.box(Vector3(.08,.95,.9),Vector3(.09,.13,.06),P.CHROME)
			g.box(Vector3(.62,1.3,.85),Vector3(.42,.4,.04),"34474b")
			for i in 3:g.rod(Vector3(1.16,.02,-.3+i*.24),Vector3(1.08,1.5,-.24+i*.2),.025,P.WOOD)
			g.box(Vector3(1.17,.16,-.3),Vector3(.05,.34,.24),P.CAST)
			return [[0,0,2.2,1.8]]
		"dumpster":
			var tint=["4d6a55","4f6272","7a4a36"][int(absf(n))%3]
			g.solid(Vector3(0,.72,0),Vector3(2.3,1.15,1.3),tint,1.06,Vector3.ZERO,4)
			for i in 5:g.box(Vector3(i*.5-1.,.72,.68),Vector3(.09,1.08,.07),Color(tint).darkened(.2))
			g.box(Vector3(0,1.3,0),Vector3(2.5,.1,1.46),Color(tint).darkened(.3))
			g.box(Vector3(-.62,1.4,-.06),Vector3(1.16,.06,1.36),"35383a",Vector3(.05,0,0))
			g.box(Vector3(.62,1.62,-.52),Vector3(1.16,.06,1.2),"35383a",Vector3(-1.05,0,0))
			for i in 5:g.solid(Vector3(.62+.36*sin(i*2.4),1.4,.2+.3*cos(i*2.4)),Vector3(.5,.36,.44),["2c2c30","3a3a3e","a7814f","2c2c30","c2bba6"][i],.62,Vector3(0,i,.1))
			for s in [-1,1]:
				g.box(Vector3(s*1.28,.95,0),Vector3(.12,.16,1.),P.CAST)
				for z in [-.45,.45]:g.rod(Vector3(s*.9-.05,.1,z),Vector3(s*.9+.05,.1,z),.1,P.RUBBER)
			P.grime(g,Vector3(-1.1,1.2,.72),Vector3(1.1,1.2,.72),.5,7,P.RUST)
			g.solid(Vector3(1.05,.16,.98),Vector3(.5,.32,.4),"2c2c30",.6)
			g.solid(Vector3(-.8,.12,1.),Vector3(.44,.24,.34),"a7814f",.9,Vector3(0,.5,0),4)
			return [[0,0,2.5,1.5]]
		"hulk":
			# A car burnt down to its shell, sitting on the rims.
			var ash="3b3230"
			g.solid(Vector3(0,.5,0),Vector3(4.8,.5,2.05),ash,1.02,Vector3(0,0,.015))
			g.solid(Vector3(1.75,.8,0),Vector3(1.3,.16,1.8),"5a3a2c",.9,Vector3(0,0,-.05))
			g.solid(Vector3(-1.95,.82,0),Vector3(.9,.18,1.8),"4d3329",.9)
			g.box(Vector3(-.25,.76,0),Vector3(2.6,.06,1.7),"1d1a1b")
			for z in [-.85,.85]:
				for v in [[1.1,.45],[-.2,-.2],[-1.45,-1.]]:g.rod(Vector3(v[0],.78,z),Vector3(v[1],1.42,z*.86),.05,"4a3029")
				g.rod(Vector3(.45,1.42,z*.86),Vector3(-1.,1.42,z*.86),.05,"4a3029")
				g.box(Vector3(-.15,.72,z*1.17),Vector3(1.9,.4,.06),"54382d",Vector3(.05*signf(z),0,0))
			g.box(Vector3(-.3,1.45,0),Vector3(1.4,.05,1.35),"47312a",Vector3(.03,0,.06))
			for i in 7:g.solid(Vector3(sin(i*2.4)*1.7,1.05+.02*i,cos(i*3.1)*.7),Vector3(.5,.015,.3),"8a4d2f",.6,Vector3(0,i,0),6)
			for x in [-.95,.1]:
				for z in [-.4,.4]:P.tube(g,[Vector3(x,.76,z),Vector3(x-.18,1.3,z)],.03,P.CAST,4)
			for x in [-1.55,1.55]:
				for z in [-1.02,1.02]:g.rod(Vector3(x,.27,z),Vector3(x,.27,z+.13*signf(z)),.27,"5c5a57",1.,10)
			g.solid(Vector3(0,.012,0),Vector3(5.6,.014,3.),"231f1f",.8,Vector3(0,n,0),11)
			return [[0,0,4.8,2.1]]
		"trough":
			g.solid(Vector3(0,.4,0),Vector3(2.7,.66,.86),"6f7c7c",1.1)
			g.solid(Vector3(0,.7,0),Vector3(2.62,.03,.76),"3f5a58",1.)
			for x in [-1.,1.]:g.box(Vector3(x,.16,0),Vector3(.14,.32,.94),P.WOOD)
			P.tube(g,[Vector3(1.55,0,-.2),Vector3(1.55,1.05,-.2),Vector3(1.2,1.05,-.1),Vector3(1.2,.92,-.1)],.045,P.CAST,5)
			g.solid(Vector3(.3,.01,.7),Vector3(3.2,.014,1.5),"5d4c36",.8,Vector3(0,n,0),9)
			for i in 5:P.grass(g,Vector3(i*.6-1.3,0,-.55),1.2,i%2==0)
			return [[0,0,2.9,1.]]
		"boat":
			var tint=Color(opt if opt is String else "8a8578")
			var hull=[[.0,.7,.3],[.22,1.25,.62],[.5,1.5,.82],[.72,1.56,.9]]
			for s in [-1,1]:
				for i in 5:
					var a=[-1.9,-1.1,0.,1.1,1.75,2.25][i]
					var b=[-1.9,-1.1,0.,1.1,1.75,2.25][i+1]
					var wa=[.6,.8,.86,.76,.46,.06][i]
					var wb=[.6,.8,.86,.76,.46,.06][i+1]
					for k in 3:
						var y=.12+.2*k
						var t=.62+.19*k
						var q=Vector3((a+b)*.5,y+.1,s*(wa+wb)*.5*t)
						g.box(q,Vector3(Vector2(b-a,(wb-wa)*t).length()+.05,.215,.055),tint.darkened(.05+.07*((k+i)%3)),Vector3(-.3*s,s*atan2(wa-wb,b-a),0))
			g.box(Vector3(0,.16,0),Vector3(3.4,.05,.9),"6a5239")
			g.box(Vector3(-1.92,.42,0),Vector3(.07,.62,1.16),tint.darkened(.25))
			for x in [-1.1,0.,1.]:g.box(Vector3(x,.52,0),Vector3(.3,.05,1.36 if x<1. else 1.14),P.PLANK)
			g.rod(Vector3(-1.3,.62,.5),Vector3(1.7,.7,-.3),.03,P.PLANK)
			g.box(Vector3(1.8,.71,-.33),Vector3(.5,.03,.16),P.PLANK,Vector3(0,.26,0))
			P.ring(g,Vector3(-.55,.44,.2),.24,.05,"a08a5a",10)
			for x in [-1.3,1.2]:g.box(Vector3(x,.06,0),Vector3(.2,.12,1.3),P.WOOD)
			return [[.1,0,4.2,1.7]]
		"wire":
			# Chain link on steel posts, sagging and cut open in places.
			var count=int(opt)
			for i in count+1:
				var x=(i-count*.5)*1.7
				g.rod(Vector3(x,0,0),Vector3(x+.04*sin(i*3.+n),1.75,.05*cos(i*2.+n)),.045,P.CAST,1.,5)
				if i==count:continue
				var torn=(i*3+int(absf(n)))%4==1
				g.rod(Vector3(x,1.7,0),Vector3(x+1.7,1.7 if not torn else 1.35,0),.026,P.CAST,1.,4)
				for k in 8:
					if torn and k in [3,4,5]:continue
					for s in [-1,1]:g.rod(Vector3(x+.05+k*.2+(.1 if s<0 else 0.),.08,0),Vector3(clampf(x+.05+k*.2+s*.75,x,x+1.7),1.62 if not torn else 1.25,.02*s),.011,"8b8d88",1.,3)
				if torn:
					for k in 3:g.rod(Vector3(x+.6+k*.2,.9-.2*k,0),Vector3(x+.7+k*.24,.4,.3+.1*k),.012,"8b8d88",1.,3)
			for i in count*2:P.grass(g,Vector3(sin(i*2.4)*count*.8,0,.1*cos(i*3.)),1.3,i%3>0)
			return [[0,0,1.7*count,.14]]
		"hedge":
			g.leaf(true)
			for i in int(opt*2.2):
				var x=(i+.5)/int(opt*2.2)*opt-opt*.5
				var h=.85+.3*absf(sin(i*2.3+n))
				if not g.exact:
					g.Soft.leaves(g,Vector3(x,h*.45,.08*sin(i*3.)),Vector3(.86,h*1.05,.96),["47552c","56652f","3f4c2a"][i%3],i*1.1,30)
					continue
				g.solid(Vector3(x,h*.45,.08*sin(i*3.)),Vector3(.72,h*.9,.8),["47552c","56652f","3f4c2a"][i%3],.72,Vector3(.05*sin(i*1.7),i*1.1,0),7)
				if i%2:g.solid(Vector3(x+.1,h*.95,.05),Vector3(.5,.34,.52),"6b7a38",.4,Vector3(0,i,0),6)
			g.leaf(false)
			return [[0,0,opt,.8]]
		"sandpit":
			g.solid(Vector3(0,.012,0),Vector3(2.6,.014,2.1),"8a734f",.85,Vector3(0,n,0),9)
			for s in [-1,1]:
				g.box(Vector3(0,.12,s*.72),Vector3(1.9,.22,.12),"8d6a48")
				g.box(Vector3(s*.95,.12,0),Vector3(.12,.22,1.56),"7d5d3f")
			g.solid(Vector3(.1,.17,0),Vector3(1.6,.12,1.2),"c2a468",.7)
			g.solid(Vector3(-.45,.32,.1),Vector3(.26,.26,.26),"b0402c",1.2)
			g.rod(Vector3(.4,.22,.3),Vector3(.7,.3,.1),.03,"4f7a92")
			P.wheel(g,Vector3(1.3,.2,.6),.2,.1)
			P.tube(g,[Vector3(1.3,.2,.6),Vector3(1.35,.45,.9),Vector3(1.32,.42,1.4),Vector3(1.3,.2,1.5)],.03,"b0402c",5)
			P.wheel(g,Vector3(1.3,.2,1.5),.2,.1)
		"trench":
			g.solid(Vector3(0,.013,0),Vector3(5.8,.016,1.5),"3c3026",.92,Vector3.ZERO,10)
			for s in [-1,1]:
				for i in 9:g.solid(Vector3(i*.66-2.65,.16,s*(.78+.07*sin(i*3.+n))),Vector3(.95,.4+.14*sin(i*2.),.72),"6e573c" if i%2 else "7d6547",.55,Vector3(0,i,0),7)
			for i in 7:g.box(Vector3(i*.75-2.3,.04,0),Vector3(.6,.04,.72),"7a5c40",Vector3(0,.06*sin(i*4.),0))
			P.sandbags(g,Vector3(-2.2,.3,-.9),Vector3(.4,.3,-.95),1,"8f8059")
			P.crate(g,Vector3(1.9,.03,.05),Vector3(.7,.4,.5),"626246",.3)
			return [[0,-.85,5.2,.5]]
		"graves":
			for i in 3:
				var x=i*1.35-1.35
				g.solid(Vector3(x,.12,.15),Vector3(.86,.28,1.85),"6b563f" if i%2 else "745f45",.6,Vector3(0,.05*sin(i*3.+n),0),8)
				g.box(Vector3(x,.5,-.86),Vector3(.09,1.,.07),"8b6d4b",Vector3(0,0,.07*sin(i*2.+n)))
				g.box(Vector3(x,.72,-.86),Vector3(.52,.09,.07),"8b6d4b",Vector3(0,0,.07*sin(i*2.+n)))
			g.solid(Vector3(-1.35,.92,-.86),Vector3(.34,.2,.36),"56603f",.5)
			g.rod(Vector3(.75,0,.9),Vector3(.62,1.25,.7),.03,P.WOOD)
			g.box(Vector3(.75,.1,.9),Vector3(.24,.32,.04),P.CAST,Vector3(.1,.2,0))
			return [[0,-.1,3.7,2.]]
		"picket":
			for x in 7:
				if x==int(absf(n))%7:continue
				g.box(Vector3(x*.42-1.26,.46,0),Vector3(.2,.92,.05),"c9c0a5" if x%3 else "aea588",Vector3(.05*sin(n+x),0,.07*sin(n*2.+x)))
				g.solid(Vector3(x*.42-1.26,.97,0),Vector3(.2,.14,.05),"c9c0a5",.1,Vector3.ZERO,4)
			for y in [.28,.7]:g.box(Vector3(0,y,-.05),Vector3(2.8,.09,.05),"a79c80")
			return [[0,0,2.8,.2]]
		"mailbox":
			g.box(Vector3(0,.5,0),Vector3(.09,1.,.09),P.WOOD)
			g.solid(Vector3(0,1.1,0),Vector3(.28,.3,.5),"7f8f98",.8)
			g.box(Vector3(.17,1.2,.05),Vector3(.03,.22,.06),"b0402c")
		"hydrant":
			g.solid(Vector3(0,.32,0),Vector3(.3,.64,.3),"b0402c",.86)
			g.solid(Vector3(0,.7,0),Vector3(.34,.16,.34),"b0402c",.3)
			g.rod(Vector3(-.24,.42,0),Vector3(.24,.42,0),.08,"c9b27a")
		"oak":return tree(g,"oak",4.2,n)
		"pine":return tree(g,"pine",opt if opt else 4.2,n)
		"snag":return tree(g,"burnt" if opt else "snag",4.,n)
		"stump":
			g.solid(Vector3(0,.25,0),Vector3(.7,.5,.66),"6b4f37",.8)
			g.solid(Vector3(0,.51,0),Vector3(.52,.03,.5),"b08d5f")
		"bench":
			for z in 3:g.box(Vector3(0,.46,z*.17-.17),Vector3(1.8,.05,.13),"8d5f3d")
			for y in 2:g.box(Vector3(0,.68+y*.19,-.31),Vector3(1.8,.13,.05),"8d5f3d",Vector3(-.12,0,0))
			for s in [-1,1]:
				g.box(Vector3(s*.72,.24,0),Vector3(.09,.48,.5),P.IRON)
				g.box(Vector3(s*.72,.72,-.33),Vector3(.09,.6,.06),P.IRON)
			return [[0,-.05,1.8,.6]]
		"bin":
			g.solid(Vector3(0,.45,0),Vector3(.62,.9,.62),"4b5a50",1.08,Vector3(.04,0,.06))
			for y in [.2,.8]:g.solid(Vector3(0,y,0),Vector3(.67,.05,.67),P.IRON)
			for i in 3:g.solid(Vector3(sin(i*2.+n)*.7,.12,cos(i*2.+n)*.6),Vector3(.44,.26,.38),"2b2b2f",.6)
			return [[0,0,.6,.6]]
		"cart":
			for y in [.42,.62,.86]:
				P.tube(g,[Vector3(-.3,y,-.42),Vector3(.3,y,-.42),Vector3(.26,y,.46),Vector3(-.26,y,.46),Vector3(-.3,y,-.42)],.02,P.CHROME,4)
			for i in 6:
				for s in [-1,1]:g.rod(Vector3(s*.29,.86,i*.17-.4),Vector3(s*.27,.42,i*.17-.4),.013,P.CHROME,1.,4)
			g.rod(Vector3(-.3,.98,-.5),Vector3(.3,.98,-.5),.035,"b0402c")
			for x in [-.24,.24]:
				for z in [-.34,.34]:g.rod(Vector3(x-.03,.08,z),Vector3(x+.03,.08,z),.08,P.RUBBER)
			g.solid(Vector3(0,.55,.05),Vector3(.36,.22,.4),"a7814f",.8)
			return [[0,0,.6,.95]]
		"crosswalk":
			for i in 8:
				if (i*5+int(absf(n)))%9==0:continue
				g.box(Vector3(0,.017,i*1.12-3.92),Vector3(2.3,.014,.52),"cbc7bd" if i%3 else "a9a59d")
		"bays":
			for i in 3:g.box(Vector3(i*2.9-2.9,.017,0),Vector3(.11,.014,4.4),"cbc7bd")
		"court":
			for s in [-1,1]:
				g.box(Vector3(s*3.1,.016,0),Vector3(.09,.014,5.6),"c9c5bb")
				g.box(Vector3(0,.016,s*2.8),Vector3(6.2,.014,.09),"c9c5bb")
			for i in 16:
				var a=i*PI/16.
				g.box(Vector3(-3.1+2.*sin(a),.016,2.*cos(a)),Vector3(.09,.014,.4),"c9c5bb",Vector3(0,a-PI*.5,0))
			g.rod(Vector3(-3.7,0,0),Vector3(-3.7,2.9,0),.1,P.CAST)
			g.rod(Vector3(-3.7,2.8,0),Vector3(-3.05,3.05,0),.06,P.CAST)
			g.box(Vector3(-3.02,3.1,0),Vector3(.08,1.1,1.7),"c8c1ab")
			g.box(Vector3(-2.96,2.95,0),Vector3(.03,.5,.7),"a4452f")
			P.ring(g,Vector3(-2.6,2.7,0),.34,.035,"b8552d",10)
			return [[-3.7,0,.3,.3]]
		"bikes":
			for x in 4:P.tube(g,[Vector3(x*.7-1.05,0,-.35),Vector3(x*.7-1.05,.8,-.35),Vector3(x*.7-1.05,.8,.35),Vector3(x*.7-1.05,0,.35)],.035,P.CAST,5)
			for z in [-.5,.5]:P.ring(g,Vector3(-.7,.34,z),.32,.03,P.RUBBER,12,Vector3.RIGHT)
			P.tube(g,[Vector3(-.7,.34,-.5),Vector3(-.7,.72,-.2),Vector3(-.7,.74,.32),Vector3(-.7,.34,.5),Vector3(-.7,.36,0),Vector3(-.7,.72,-.2)],.03,"a4452f",5)
			g.box(Vector3(-.7,.84,-.24),Vector3(.12,.05,.24),P.RUBBER)
			return [[0,0,2.5,1.]]
		"booth":
			g.box(Vector3(0,.05,0),Vector3(1.9,.1,1.5),"77716a")
			g.box(Vector3(0,1.1,-.6),Vector3(1.8,2.1,.1),"46606a")
			for s in [-1,1]:
				g.box(Vector3(s*.86,1.1,-.1),Vector3(.09,2.1,1.),"46606a")
				g.box(Vector3(s*.62,.7,.42),Vector3(.5,1.3,.08),"5a6b6e")
			g.box(Vector3(0,.95,.35),Vector3(1.7,.09,.5),P.PLANK)
			g.box(Vector3(0,2.24,.1),Vector3(2.1,.16,1.8),"39505a",Vector3(.06,0,0))
			for i in 6:g.box(Vector3(i*.35-.87,2.04,1.),Vector3(.33,.3,.05),"b3473a" if i%2 else "d0c39d",Vector3(.2,0,0))
			for i in 4:g.box(Vector3(i*.4-.6,1.55,-.52),Vector3(.3,.4,.04),["c9b27a","8a4a3a","6d8a86","d6cda9"][i])
			return [[0,-.05,1.9,1.3]]
		"planter":
			g.solid(Vector3(0,.26,0),Vector3(1.3,.52,1.3),"8c867a",1.1)
			g.solid(Vector3(0,.53,0),Vector3(1.16,.06,1.16),"4e4032")
			for i in 5:P.grass(g,Vector3(sin(i*2.4)*.34,.52,cos(i*2.4)*.34),1.7,i%2==0)
			g.rod(Vector3(0,.5,0),Vector3(.12,1.5,.05),.04,"6b4f37",.5)
			return [[0,0,1.2,1.2]]
		"papers":
			for i in 11:g.box(Vector3(sin(i*2.4+n)*1.5,.022,cos(i*3.1+n)*1.1),Vector3(.2,.01,.27),"cfc6ab" if i%3 else "a9a08a",Vector3(0,i*1.3,0))
		"bed":
			g.box(Vector3(0,.7,0),Vector3(1.8,.14,.72),"c9c7b4")
			g.box(Vector3(-.62,.8,0),Vector3(.4,.12,.56),"dcd7c2")
			g.solid(Vector3(.35,.78,.05),Vector3(.9,.07,.66),"7f9a98",.92)
			g.solid(Vector3(.1,.8,.1),Vector3(.4,.03,.3),"7a2c24",.7)
			for s in [-1,1]:
				g.rod(Vector3(-.8,.62,s*.34),Vector3(.75,.12,s*.34),.028,P.CHROME)
				g.rod(Vector3(.8,.62,s*.34),Vector3(-.75,.12,s*.34),.028,P.CHROME)
				for x in [-.76,.76]:g.rod(Vector3(x,.07,s*.34-.02),Vector3(x,.07,s*.34+.02),.075,P.RUBBER)
			return [[0,0,1.8,.75]]
		"wheelchair":
			for s in [-1,1]:P.ring(g,Vector3(s*.32,.32,0),.3,.028,P.RUBBER,12,Vector3.RIGHT)
			g.box(Vector3(0,.5,.05),Vector3(.52,.06,.5),"3f5a78")
			g.box(Vector3(0,.82,-.22),Vector3(.52,.6,.05),"3f5a78",Vector3(-.12,0,0))
			for s in [-1,1]:g.rod(Vector3(s*.26,.45,.25),Vector3(s*.22,.12,.62),.025,P.CHROME)
		"bag":P.bag(g,Vector3.ZERO,"8a5236")
		"barrier":
			g.solid(Vector3(0,.16,0),Vector3(2.5,.32,.66),"8f8a7e",.94)
			g.solid(Vector3(0,.59,0),Vector3(2.42,.56,.38),"99937f",.94,Vector3(.02,0,0),4)
			for x in [-.8,.8]:g.box(Vector3(x,.04,0),Vector3(.34,.09,.69),P.SOOT)
			for i in 4:g.box(Vector3(i*.6-.9,.62,.2),Vector3(.26,.17,.03),"b08a3a" if i%2 else "5a5550",Vector3(-.14,0,.3))
			g.solid(Vector3(1.1,.85,.05),Vector3(.3,.12,.3),"6d665b",.4)
			return [[0,0,2.5,.6]]
		"kennel":
			g.box(Vector3(0,.55,0),Vector3(1.3,1.1,1.2),"7a5a42")
			for s in [-1,1]:g.box(Vector3(s*.36,1.28,0),Vector3(.9,.08,1.4),"4d4a48",Vector3(0,0,-s*.62))
			g.box(Vector3(0,.42,.61),Vector3(.56,.74,.03),P.SOOT)
			return [[0,0,1.3,1.2]]
		"scrap":
			for i in 13:
				var q=Vector3(sin(i*2.4)*1.15,.25+.11*(i%6),cos(i*2.4)*.85)
				g.solid(q,Vector3(1.1-.05*i,.2+.12*absf(sin(i*3.)),.8),["7c4a34","56605c","9a6a3a","5b4f49","7d7a70"][i%5],.75,Vector3(.4*sin(i*1.7),i*1.1,.4*cos(i*2.1)),6)
			for i in 6:g.rod(Vector3(sin(i*3.)*1.2,.3,cos(i*3.)*.8),Vector3(sin(i*3.+.7)*1.5,1.2+.1*i,cos(i*3.+.5)),.05,P.RUST)
			P.wheel(g,Vector3(.9,.5,.9),.42,.26,P.CAST)
			return [[0,0,2.9,2.1]]
		"container":
			container(g,opt,Vector3.ZERO,0.)
			if args.size()>1:container(g,"4c6d70",Vector3(.25,2.6,.05),.05)
			return [[0,0,6.05,2.45]]
		"spool":
			for s in [-1,1]:
				g.rod(Vector3(s*.5,.72,0),Vector3(s*.58,.72,0),.72,"98714a",1.,14)
				g.rod(Vector3(s*.585,.72,0),Vector3(s*.6,.72,0),.18,P.IRON,1.,8)
			g.rod(Vector3(-.5,.72,0),Vector3(.5,.72,0),.5,"33302f",1.,12)
			for i in 6:P.ring(g,Vector3(i*.16-.4,.72,0),.51,.035,"464140",12,Vector3.RIGHT,0.,TAU,4)
			return [[0,0,1.2,1.4]]
		"chimney":
			g.solid(Vector3(0,.4,0),Vector3(2.1,.8,2.1),"7a6a5c",.92)
			for i in 6:g.solid(Vector3(0,1.4+i*1.1,0),Vector3(1.5-.09*i,1.12,1.5-.09*i),"87513c" if i%2 else "7a4836",.95,Vector3.ZERO,10)
			g.solid(Vector3(0,7.5,0),Vector3(1.16,.25,1.16),P.SOOT,1.,Vector3.ZERO,10)
			P.ladder(g,Vector3(0,.4,.85),Vector3(0,7.2,.52),.36,16)
			return [[0,0,2.,2.]]
		"pallets":
			for i in 5:pallet(g,Vector3(.03*sin(i*2.),i*.19,0),.07*sin(i*3.+n))
			P.crate(g,Vector3(-.1,.95,0),Vector3(.9,.6,.8),"8d6a46",.1)
			pallet(g,Vector3(1.25,.02,.3),.4)
			return [[0,0,1.4,1.2]]
		"tank":
			g.rod(Vector3(-1.9,1.25,0),Vector3(1.9,1.25,0),.86,"a3a08e",1.,14)
			for s in [-1,1]:
				g.rod(Vector3(s*1.9,1.25,0),Vector3(s*2.2,1.25,0),.86,"a3a08e",.55,14)
				g.box(Vector3(s*1.2,.3,0),Vector3(.3,.6,1.5),P.CAST)
				g.rod(Vector3(s*1.2-.05,1.25,0),Vector3(s*1.2+.05,1.25,0),.89,P.IRON,1.,14)
			g.box(Vector3(0,1.3,.86),Vector3(1.3,.4,.03),"b0402c")
			g.solid(Vector3(0,2.2,0),Vector3(.6,.18,.6),P.IRON)
			P.tube(g,[Vector3(1.6,.6,.7),Vector3(1.9,.15,1.1),Vector3(2.4,.15,1.1)],.07,P.CAST)
			P.ladder(g,Vector3(-.7,0,1.05),Vector3(-.7,2.15,.5),.4,7)
			return [[0,0,4.4,1.8]]
		"puddle":
			var r=args[1] if args.size()>1 else 1.3
			for i in 4:g.solid(Vector3(sin(i*2.4+n)*r*.38,.011+.002*i,cos(i*2.4+n)*r*.3),Vector3(r*1.35,.012,r*(.8+.25*sin(i*3.))),Color(opt).lightened(.03*i),.9,Vector3(0,i*1.1+n,0),9)
		"bollard":
			g.solid(Vector3(0,.4,0),Vector3(.32,.8,.32),P.WARN,.94)
			g.solid(Vector3(0,.5,0),Vector3(.335,.16,.335),P.IRON)
			g.solid(Vector3(0,.82,0),Vector3(.36,.1,.36),P.IRON,.6)
			return [[0,0,.34,.34]]
		"ties":
			for i in 9:g.box(Vector3(0,.13+.22*(i/3),(i%3-1)*.36),Vector3(2.5,.2,.28),"5f4a39" if i%2 else "6d5642",Vector3(0,.05*sin(i*3.+n),0))
			return [[0,0,2.5,1.05]]
		"trolley":
			g.box(Vector3(0,.42,0),Vector3(1.7,.1,1.),P.PLANK)
			for x in [-.6,.6]:
				for z in [-.36,.36]:P.wheel(g,Vector3(x,.2,z),.2,.1)
			P.tube(g,[Vector3(-.85,.4,-.4),Vector3(-1.05,1.1,-.4),Vector3(-1.05,1.1,.4),Vector3(-.85,.4,.4)],.035,P.CAST)
			P.suitcase(g,Vector3(-.3,.48,-.1),"7a3f30")
			P.suitcase(g,Vector3(.4,.48,.1),"4d6470",Vector3(0,.6,0))
			P.suitcase(g,Vector3(-.2,.73,0),"9a7a45",Vector3(0,.3,.06))
			return [[0,0,1.9,1.]]
		"tram":
			g.box(Vector3(0,.62,0),Vector3(6.4,.5,1.9),P.IRON)
			g.solid(Vector3(0,1.72,0),Vector3(6.8,1.9,2.36),"b9a678",.985,Vector3.ZERO,8)
			g.box(Vector3(0,1.12,0),Vector3(6.7,.4,2.42),"8f3f2c")
			g.solid(Vector3(0,2.78,0),Vector3(6.6,.32,2.1),"7f8578",.86)
			for s in [-1,1]:
				for i in 7:
					if i in [1,5]:g.box(Vector3(i*.9-2.7,1.62,s*1.2),Vector3(.72,1.5,.05),"6b655a")
					else:g.box(Vector3(i*.9-2.7,1.95,s*1.2),Vector3(.7,.7,.05),"2f444b" if (i+s)%3 else "1f2629")
				for x in [-2.,2.]:
					for dx in [-.5,.5]:g.rod(Vector3(x+dx,.42,s*.95),Vector3(x+dx,.42,s*1.06),.36,P.CAST,1.,12)
				g.box(Vector3(s*3.38,1.95,0),Vector3(.08,.72,1.7),"2f444b")
				g.box(Vector3(s*3.4,1.05,0),Vector3(.1,.2,1.2),P.WARN)
			g.box(Vector3(.6,3.05,0),Vector3(1.6,.3,1.1),"6b655a")
			P.tube(g,[Vector3(-1.6,2.95,0),Vector3(-2.3,3.5,0),Vector3(-1.4,3.95,0)],.045,P.IRON)
			g.rod(Vector3(-1.4,3.95,-.6),Vector3(-1.4,3.95,.6),.05,P.IRON)
			for i in 9:P.scab(g,Vector3(sin(i*2.7)*3.,2.945,cos(i*3.9)*.8),.6,.18,P.RUST,i,PI*.5+.2*sin(i*2.))
			return [[0,0,6.8,2.4]]
		"buffer":
			for s in [-1,1]:
				g.box(Vector3(0,.6,s),Vector3(.3,1.2,.24),P.CAST)
				g.rod(Vector3(0,1.,s),Vector3(-1.1,.1,s),.08,P.CAST)
				g.rod(Vector3(.1,.95,s*.62),Vector3(.42,.95,s*.62),.2,P.IRON)
			g.box(Vector3(.05,.95,0),Vector3(.26,.42,2.5),"a8402c")
			for i in 3:g.box(Vector3(.19,.95,i*.8-.8),Vector3(.02,.4,.36),"d0c39d")
			return [[0,0,.9,2.5]]
		"cone":
			g.box(Vector3(0,.03,0),Vector3(.42,.06,.42),P.SOOT)
			g.solid(Vector3(0,.36,0),Vector3(.32,.64,.32),"c4552a",.16)
			g.solid(Vector3(0,.38,0),Vector3(.25,.14,.25),"d8cfb4",.8)
		"pipes":
			for z in [-.55,.55]:
				g.rod(Vector3(-4.2,.75,z),Vector3(4.2,.75,z),.42,"58757a",1.,12)
				for x in 4:g.rod(Vector3(x*2.6-3.95,.75,z),Vector3(x*2.6-3.85,.75,z),.5,P.CAST,1.,12)
				g.solid(Vector3(-1.2+z,.76,z),Vector3(.7,.9,.9),"76503a",.95)
			for x in [-2.6,0.,2.6]:g.box(Vector3(x,.28,0),Vector3(.34,.56,2.2),"85806f")
			return [[0,0,8.4,2.]]
		"valve":
			g.solid(Vector3(0,.55,0),Vector3(.9,1.1,.9),"58757a",.8)
			g.rod(Vector3(0,1.,0),Vector3(0,1.5,0),.08,P.CAST)
			P.ring(g,Vector3(0,1.5,0),.46,.05,"b0402c",12)
			for i in 3:g.rod(Vector3(0,1.5,0),Vector3(cos(i*2.1)*.46,1.5,sin(i*2.1)*.46),.03,"b0402c")
			return [[0,0,.9,.9]]
		"logs":
			for i in 6:
				var q=Vector3(0,.2+.33*(i/3),(i%3-1)*.42+.2*(i/3))
				g.rod(q-Vector3(1.4,0,0),q+Vector3(1.3+.1*sin(i*3.),0,0),.2,"6a4c34",.94,8)
				for s in [-1,1]:g.rod(q+Vector3(s*1.38,0,0),q+Vector3(s*1.42,0,0),.15,"b89062",1.,8)
			return [[0,.1,2.8,1.3]]
		"silo":
			g.solid(Vector3(0,2.4,0),Vector3(3.2,4.8,3.2),"a9a697",1.,Vector3.ZERO,16)
			g.solid(Vector3(0,5.35,0),Vector3(3.4,1.15,3.4),"8f8f86",.16,Vector3.ZERO,16)
			g.solid(Vector3(0,6.,0),Vector3(.7,.2,.7),P.IRON)
			for i in 7:g.solid(Vector3(0,.35+i*.7,0),Vector3(3.27,.07,3.27),"6f6c64",1.,Vector3.ZERO,16)
			P.ladder(g,Vector3(.9,0,1.4),Vector3(.9,4.8,1.4),.42,14)
			g.box(Vector3(-.4,.8,1.6),Vector3(.8,1.4,.1),"6f3b2c")
			for i in 6:g.solid(Vector3(sin(i*1.9)*1.6,1.3+i*.6,cos(i*1.9)*1.6),Vector3(.2,.9,.2),P.RUST,.4,Vector3(0,i*1.9,0),4)
			return [[0,0,2.9,2.9]]
		"crops":
			g.leaf(true)
			for i in int(opt[0]*opt[1]*7.):
				var x=(fmod(i*.618034,1.)-.5)*2.*opt[0]
				var z=(roundf(fmod(i*.7549,1.)*opt[1]*2.4)/2.4-opt[1]*.5)*2.
				var q=Vector3(x+.08*sin(i*5.),0,z+.06*sin(i*3.))
				var h=.85+.35*absf(sin(i*1.7))
				g.rod(q,q+Vector3(.1*sin(i*2.),h,.05),.035,"9a8240",.6,4)
				g.solid(q+Vector3(.1*sin(i*2.),h,.05),Vector3(.15,.42,.13),"d3b25a" if i%4 else "b4913f",.3,Vector3(.12*sin(i*3.),0,.1),5)
			g.leaf(false)
		"bales":
			for v in [[-.75,.62,0,0.],[.78,.62,.05,.12],[0,1.72,.02,.05]]:
				var old=P.turn(g,Vector3(v[0],v[1],v[2]),Vector3(0,v[3],0))
				g.rod(Vector3(0,0,-.65),Vector3(0,0,.65),.64,"c6a350",1.,12)
				for z in [-.4,0,.4]:P.ring(g,Vector3(0,0,z),.645,.018,"8a7038",12,Vector3.BACK,0.,TAU,4)
				for r in [.18,.38]:P.ring(g,Vector3(0,0,.66),r,.02,"8f7434",10,Vector3.BACK,0.,TAU,4)
				g.frame=old
			return [[0,0,2.7,1.3]]
		"tractor":
			g.solid(Vector3(.8,1.,0),Vector3(1.9,.7,.8),"96432f",.92)
			g.solid(Vector3(-.5,.9,0),Vector3(1.2,.6,1.),"7f3a2b",.9)
			g.box(Vector3(1.78,1.,0),Vector3(.06,.56,.6),P.IRON)
			for s in [-1,1]:
				for v in [[-.75,.78,.78,.4],[1.4,.46,.46,.26]]:
					g.rod(Vector3(v[0],v[1],s*.6),Vector3(v[0],v[1],s*(.6+v[3])),v[2],P.RUBBER,1.,14)
					g.rod(Vector3(v[0],v[1],s*(.61+v[3])),Vector3(v[0],v[1],s*(.63+v[3])),v[2]*.55,"c0a04a",1.,10)
				g.solid(Vector3(-.75,1.6,s*.78),Vector3(1.3,.1,.5),"96432f",.8)
				for x in [-1.1,.1]:g.rod(Vector3(x,1.3,s*.5),Vector3(x*.9,2.5,s*.46),.045,P.IRON)
			g.box(Vector3(-.5,2.55,0),Vector3(1.6,.08,1.3),"8f8a78",Vector3(0,0,.05))
			g.box(Vector3(-.8,1.35,0),Vector3(.5,.12,.5),P.RUBBER)
			g.box(Vector3(-1.05,1.6,0),Vector3(.1,.5,.5),P.RUBBER)
			g.rod(Vector3(.6,1.3,.25),Vector3(.6,2.1,.25),.06,P.IRON)
			P.ring(g,Vector3(-.15,1.62,0),.2,.025,P.RUBBER,10,Vector3(.7,1,0).normalized())
			return [[.3,0,3.4,2.]]
		"windpump":
			P.truss(g,Vector3.ZERO,Vector3(0,5.6,0),1.9,5,"8a7c66",.05,.16)
			for i in 12:
				var a=i*TAU/12.
				g.box(Vector3(cos(a)*.75,5.9+sin(a)*.75,.35),Vector3(.95,.26,.03),"a9a697" if i!=4 else P.RUST,Vector3(.3,0,a))
			g.rod(Vector3(0,5.9,-.4),Vector3(0,5.9,.45),.09,P.IRON)
			g.box(Vector3(0,5.95,-1.2),Vector3(.04,.8,1.),"96432f")
			return [[0,0,1.7,1.7]]
		"reeds":
			g.leaf(true)
			if not opt is Array:opt=[1.6,1.] if opt=="low" else [1.2,1.2]
			for i in int(opt[0]*opt[1]*7.):
				var a=i*2.4
				var r=sqrt(float(i)/(opt[0]*opt[1]*7.))
				var q=Vector3(cos(a)*r*opt[0],0,sin(a)*r*opt[1])
				var h=.7+.7*absf(sin(i*1.7))
				g.rod(q,q+Vector3(.12*sin(i*3.),h,.1*cos(i*2.)),.026,["6f7b3a","8c8a45","57652f"][i%3],.4,4)
				if i%4==0:g.solid(q+Vector3(.11*sin(i*3.),h,.09*cos(i*2.)),Vector3(.1,.3,.1),"5b3d2a",.8,Vector3.ZERO,6)
			g.leaf(false)
		"boards":
			for i in 7:g.box(Vector3(i*.42-1.26,.1,.05*sin(i*3.)),Vector3(.34,.07,1.5),"7d6a4b" if i%2 else "8f7a57",Vector3(0,.07*sin(i*4.),.03*sin(i*5.)))
			for z in [-.5,.5]:g.box(Vector3(0,.04,z),Vector3(3.,.08,.12),"564632")
		"heap":
			var r=args[1]
			g.solid(Vector3(0,r*.3,0),Vector3(r*2.4,r*.6,r*2.1),opt,.55,Vector3(0,n,0),10)
			g.solid(Vector3(.12*r,r*.68,-.05*r),Vector3(r*1.35,r*.5,r*1.2),Color(opt).lightened(.05),.2,Vector3(0,n*2.,0),9)
			for i in 16:P.rock(g,Vector3(cos(i*2.4)*r*(1.+.25*sin(i)),0,sin(i*2.4)*r*(.95+.2*cos(i*2.))),Vector3.ONE*(.16+.1*absf(sin(i*3.))),opt,i)
			return [[0,0,r*2.,r*1.7]]
		"boulder":
			var k=opt
			P.rock(g,Vector3.ZERO,Vector3(1.9,1.35,1.6)*k,"8b847b",n)
			P.rock(g,Vector3(.95*k,0,.6*k),Vector3(.9,.7,.8)*k,"7e7870",n+2.)
			for i in 5:P.rock(g,Vector3(cos(i*1.6)*1.2*k,0,sin(i*1.6)*k),Vector3.ONE*.24*k,"948d84",i)
			return [[.1*k,.1*k,2.*k,1.7*k]]
		"belt":
			P.truss(g,Vector3(-3.6,.5,0),Vector3(3.6,2.6,0),.7,8,"8a6a3a",.045)
			g.box(Vector3(0,1.95,0),Vector3(7.6,.07,.7),P.RUBBER,Vector3(0,0,.284))
			for i in 7:g.solid(Vector3(i*1.05-3.2,1.08+i*.306,0),Vector3(.5,.3,.42),"8f8064",.5,Vector3(0,i,0),6)
			for x in [-2.6,2.2]:
				for s in [-1,1]:g.rod(Vector3(x,1.55+x*.29,s*.35),Vector3(x+.1,0,s*.85),.06,P.IRON)
			g.rod(Vector3(3.6,2.62,-.45),Vector3(3.6,2.62,.45),.22,P.CAST,1.,10)
			return [[0,0,7.,1.4]]
		"drift":
			var r=opt
			g.solid(Vector3(0,r*.09,0),Vector3(r*2.5,r*.18,r*1.7),"c6d0d6",.7,Vector3(0,n,0),11)
			g.solid(Vector3(.2*r,r*.2,-.1*r),Vector3(r*1.5,r*.2,r),"d9e1e4",.45,Vector3(0,n,0),9,Vector3(.2*r,0,-.1*r))
		"flag":
			g.rod(Vector3.ZERO,Vector3(.04,1.7,0),.028,"b0402c",1.,5)
			g.box(Vector3(.23,1.52,0),Vector3(.4,.27,.02),"cf5a2c",Vector3(0,.3,.1))
		"snowmobile":
			g.solid(Vector3(.35,.62,0),Vector3(1.3,.5,.72),"a8402c",.7,Vector3.ZERO,8,Vector3(.1,0,0))
			g.box(Vector3(-.6,.66,0),Vector3(1.2,.24,.46),P.RUBBER)
			g.box(Vector3(-.55,.28,0),Vector3(1.7,.34,.42),P.IRON)
			g.box(Vector3(.75,.98,0),Vector3(.05,.4,.56),"52686d",Vector3(0,0,.4))
			g.rod(Vector3(.25,1.05,-.36),Vector3(.25,1.05,.36),.03,P.IRON)
			for s in [-1,1]:
				g.box(Vector3(.9,.08,s*.44),Vector3(1.3,.06,.16),P.CAST)
				g.rod(Vector3(.8,.1,s*.44),Vector3(.6,.5,s*.28),.03,P.IRON)
			g.solid(Vector3(-.5,.86,0),Vector3(1.1,.12,.5),"dfe6e8",.6)
			return [[.1,0,2.4,1.]]
		"crates":
			P.crate(g,Vector3(-.6,0,0),Vector3(1.1,.62,.8),"626246",.05)
			P.crate(g,Vector3(.6,0,.05),Vector3(1.1,.62,.8),"6d6a4a",-.06)
			P.crate(g,Vector3(-.1,.63,0),Vector3(1.1,.6,.78),"58603f",.12)
			P.crate(g,Vector3(1.4,0,.5),Vector3(.7,.42,.6),"7a5b3e",.5)
			return [[.1,0,2.5,1.]]
		"ruin":
			for i in 9:
				var h=.5+1.5*absf(sin(i*1.3+n))
				g.box(Vector3(i*.55-2.2,h*.5,-1.6),Vector3(.52,h,.24),"6b5950" if i%2 else "5d4d46")
				if i<6:
					h=.4+1.2*absf(sin(i*2.1+n))
					g.box(Vector3(-2.45,h*.5,i*.55-1.4),Vector3(.24,h,.52),"64534b")
			for i in 6:g.box(Vector3(sin(i*2.4)*1.6,.14,cos(i*2.4)*1.2),Vector3(2.,.12,.16),"2b2523",Vector3(.05,i*.9,.09*sin(i*2.)))
			g.solid(Vector3(1.4,1.,-1.2),Vector3(.9,2.,.8),"6d4236",.9)
			return [[0,-1.6,5.,.4],[-2.45,0,.4,3.2]]
		"embers":
			g.solid(Vector3(0,.012,0),Vector3(1.8,.014,1.3),"211c1b",.8,Vector3(0,n,0),9)
			for i in 7:g.solid(Vector3(sin(i*2.4)*.5,.04,cos(i*2.4)*.36),Vector3(.13,.05,.1),"ff7a2c" if i%2 else "5d2a1c",.6,Vector3(0,i,0),5)
			for i in 3:g.rod(Vector3(sin(i*2.)*.6,.06,cos(i*2.)*.4),Vector3(-sin(i*2.)*.5,.16,-cos(i*2.+.6)*.5),.06,"2b2523",.7,6)
		"mast":
			var h=opt if opt else 9.4
			P.truss(g,Vector3.ZERO,Vector3(0,h,0),1.7,int(h/1.2),"a8472f",.06,.3)
			for i in 3:g.box(Vector3(0,h*(.55+.17*i),.45),Vector3(.8,.4,.1),"c8c1ab",Vector3(-.2,.4*i-.4,0))
			g.rod(Vector3(0,h,0),Vector3(0,h+1.7,0),.05,P.CHROME)
			g.solid(Vector3(0,h+1.75,0),Vector3(.26,.28,.26),"ff4a2a")
			g.box(Vector3(0,.12,0),Vector3(2.1,.24,2.1),"85806f")
			return [[0,0,2.,2.]]
		"dish":
			g.box(Vector3(0,.3,0),Vector3(1.5,.6,1.3),"5d6248")
			g.rod(Vector3(0,.6,0),Vector3(0,1.6,0),.14,P.CAST)
			var old=P.turn(g,Vector3(0,1.9,.1),Vector3(.85,0,0))
			g.loft([[0,.3,.3,0],[.12,1.2,1.2,0],[.34,2.1,2.1,0],[.4,2.16,2.16,0]],"b4ae98",14)
			g.rod(Vector3(0,.1,0),Vector3(0,1.,0),.035,P.IRON)
			g.solid(Vector3(0,1.,0),Vector3(.2,.16,.2),"b0402c")
			g.frame=old
			return [[0,0,1.6,1.4]]
		"cable":
			for j in 2:
				var pts=[]
				for i in 9:pts.append(Vector3(i*.42-1.7,.05,j*.22+.45*sin(i*.9+n+j)))
				P.tube(g,pts,.05,P.RUBBER,5)
		"genset":
			g.box(Vector3(0,.18,0),Vector3(2.4,.2,1.3),P.IRON)
			g.solid(Vector3(0,.86,0),Vector3(2.2,1.2,1.1),"a97b32",.96)
			for i in 6:g.box(Vector3(-.7+i*.13,.9,.56),Vector3(.06,.7,.03),P.SOOT)
			g.box(Vector3(.6,.95,.56),Vector3(.6,.5,.04),"4c5450")
			for i in 3:g.solid(Vector3(.45+i*.15,1.02,.6),Vector3(.07,.07,.04),["b0402c","6fa05a","d6cda9"][i])
			P.tube(g,[Vector3(-.7,1.4,0),Vector3(-.7,2.,0),Vector3(-.95,2.1,0)],.08,P.SOOT)
			return [[0,0,2.4,1.3]]
		"hesco":
			for i in opt:
				var x=(i-(opt-1)*.5)*1.08
				g.box(Vector3(x,.62,0),Vector3(1.02,1.24,1.04),"8b7a57" if i%2 else "81714f")
				g.solid(Vector3(x,1.3,0),Vector3(.98,.2,1.),"9a865d",.6,Vector3(0,i,0),7)
				for s in [-1,1]:
					for k in 4:g.box(Vector3(x,.16+k*.32,s*.53),Vector3(1.05,.025,.02),"5b5a52")
					for k in 4:g.box(Vector3(x-.42+k*.28,.62,s*.53),Vector3(.022,1.24,.02),"5b5a52")
			return [[0,0,1.08*opt,1.06]]
		"tent":
			var tint=opt if opt else "927c54"
			for s in [-1,1]:
				g.box(Vector3(0,1.32,s*.82),Vector3(4.,.07,1.9),tint,Vector3(s*.72,0,0))
				g.box(Vector3(0,.38,s*1.52),Vector3(3.96,.76,.05),Color(tint).darkened(.12))
				for x in [-1.9,-.6,.7,1.9]:g.rod(Vector3(x,.7,s*1.55),Vector3(x*1.05,.02,s*2.2),.016,"c3b78f",1.,4)
			g.rod(Vector3(-2.05,1.96,0),Vector3(2.05,1.96,0),.05,P.WOOD)
			g.box(Vector3(1.98,.75,.75),Vector3(.04,1.5,.8),Color(tint).darkened(.2),Vector3(0,.3,0))
			g.box(Vector3(-1.98,.8,0),Vector3(.04,1.6,1.8),Color(tint).darkened(.3))
			for x in [-1.,1.]:
				g.box(Vector3(x,.32,-.6),Vector3(1.7,.1,.7),"6d7a70")
			return [[0,0,4.1,3.1]]
		"flagpole":
			g.solid(Vector3(0,.2,0),Vector3(1.5,.4,1.5),"8c867a",.9)
			g.rod(Vector3(0,.3,0),Vector3(0,7.2,0),.07,P.CHROME,.6)
			for i in 6:g.box(Vector3(.22+i*.36,6.4+.07*sin(i*1.6),.12*sin(i*1.3)),Vector3(.38,1.15,.03),["8f3d2c","8f3d2c","c9bd98","c9bd98","4b5f55","4b5f55"][i],Vector3(0,.4*cos(i*1.3),0))
			return [[0,0,1.3,1.3]]
		"trap":
			for v in [Vector3(1,.9,.2),Vector3(-.75,.9,.7),Vector3(-.1,.9,-1)]:
				var d=v*.72
				g.rod(Vector3(0,.62,0)-d,Vector3(0,.62,0)+d,.1,"6b4a38",1.,4)
			g.box(Vector3(0,.62,0),Vector3(.3,.3,.3),P.IRON,Vector3(.4,.4,.2))
			return [[0,0,1.2,1.2]]
		"flood":
			g.solid(Vector3(0,.14,0),Vector3(.9,.28,.9),"85806f")
			g.rod(Vector3(0,.2,0),Vector3(0,4.2,0),.09,P.IRON)
			g.box(Vector3(0,4.25,0),Vector3(1.4,.12,.2),P.IRON)
			for x in [-.45,.45]:
				g.box(Vector3(x,4.45,.12),Vector3(.6,.44,.24),P.IRON,Vector3(.5,0,0))
				g.box(Vector3(x,4.38,.25),Vector3(.5,.34,.03),"e9dba4",Vector3(.5,0,0))
			return [[0,0,.5,.5]]
		"hazmat":
			for i in 4:
				var q=Vector3([-.45,.45,0,.9][i],[0,0,1.02,0][i],[0,.05,.02,.7][i])
				g.solid(q+Vector3(0,.5,0),Vector3(.78,1.,.78),"b98f2e" if i!=2 else "a57f2a",1.,Vector3.ZERO if i!=3 else Vector3(0,0,.05),12)
				for y in [.05,.35,.68,.98]:g.solid(q+Vector3(0,y,0),Vector3(.83,.05,.83),"6b5628",1.,Vector3.ZERO,12)
				P.hazard(g,q+Vector3(0,.52,.41),.34,.26,3)
			g.solid(Vector3(.4,.014,.9),Vector3(1.8,.014,1.1),"7f8f3a",.8,Vector3(0,.4,0),9)
			return [[0,.05,1.7,.9]]
		"cryo":
			for x in [-.6,.6]:
				g.solid(Vector3(x,1.35,0),Vector3(1.05,2.3,1.05),"b9bdb4",1.,Vector3.ZERO,12)
				g.solid(Vector3(x,2.62,0),Vector3(1.05,.32,1.05),"a4aaa4",.4,Vector3.ZERO,12)
				for y in [.5,1.4,2.3]:g.solid(Vector3(x,y,0),Vector3(1.1,.07,1.1),"5b6b70",1.,Vector3.ZERO,12)
				g.box(Vector3(x,1.5,.53),Vector3(.4,.6,.03),"4f8a92")
				for a in 3:g.rod(Vector3(x+cos(a*2.1)*.42,0,sin(a*2.1)*.42),Vector3(x+cos(a*2.1)*.42,.3,sin(a*2.1)*.42),.05,P.IRON)
			P.tube(g,[Vector3(-.6,2.75,0),Vector3(-.6,3.,0),Vector3(.6,3.,0),Vector3(.6,2.75,0)],.05,"8fb4b8")
			return [[0,0,2.3,1.1]]
		"cooler":
			g.loft([[0,5.,5.,0],[1.2,4.5,4.5,0],[2.8,3.8,3.8,0],[4.1,3.7,3.7,0],[5.,4.,4.,0]],"a39f92",16)
			# A stopped fan sits inside the lip, so the tower reads as hollow.
			g.solid(Vector3(0,4.72,0),Vector3(3.7,.06,3.7),"2f3233",1.,Vector3.ZERO,16)
			for i in 7:g.box(Vector3(cos(i*TAU/7.)*.95,4.82+.03*(i%2),-sin(i*TAU/7.)*.95),Vector3(1.6,.05,.44),"8a8f88",Vector3(.2,i*TAU/7.,0))
			g.solid(Vector3(0,4.88,0),Vector3(.6,.2,.6),"b0402c",.8,Vector3.ZERO,10)
			P.ring(g,Vector3(0,5.02,0),1.9,.13,"b3aea0",18)
			for i in 3:P.ring(g,Vector3(0,[.1,2.8,4.95][i],0),[2.5,1.92,2.04][i],.08,"77736a",16)
			for i in 12:g.rod(Vector3(cos(i*TAU/12.)*2.5,0,sin(i*TAU/12.)*2.5),Vector3(cos(i*TAU/12.+.2)*2.3,.9,sin(i*TAU/12.+.2)*2.3),.09,"77736a",1.,4)
			P.ladder(g,Vector3(0,0,2.55),Vector3(0,4.9,2.),.4,14,P.RUST)
			return [[0,0,4.3,4.3]]
		"coils":
			g.box(Vector3(0,.15,0),Vector3(2.2,.3,1.5),"85806f")
			g.solid(Vector3(0,.95,0),Vector3(1.7,1.3,1.1),"5f6d6a",.95)
			for i in 6:g.box(Vector3(i*.26-.65,.95,.58),Vector3(.1,1.,.14),"4d5956")
			for x in [-.5,0,.5]:
				g.rod(Vector3(x,1.6,0),Vector3(x,2.4,0),.07,"7a4632")
				for k in 4:g.solid(Vector3(x,1.7+k*.17,0),Vector3(.28,.07,.28),"9a5a3c",.7)
			P.tube(g,[Vector3(-.5,2.42,0),Vector3(0,2.5,0),Vector3(.5,2.42,0),Vector3(1.2,2.2,.1)],.025,P.CHROME,4)
			return [[0,0,2.2,1.5]]
		"pads":
			g.box(Vector3(0,.09,0),Vector3(3.1,.18,2.9),"5a605f")
			for i in 4:P.hazard(g,Vector3([0,0,-1.4,1.4][i],.19,[1.32,-1.32,0,0][i]),2.9 if i<2 else 2.5,.2,9,P.WARN,P.IRON,Vector3(-PI*.5,0,0 if i<2 else PI*.5))
			P.ring(g,Vector3(0,.2,0),.85,.05,"d0c6a4",16)
			g.solid(Vector3(0,.42,0),Vector3(.8,.24,.5),"8a9088",.8)
			for sx in [-1,1]:
				for sz in [-1,1]:
					g.rod(Vector3(0,.45,0),Vector3(sx*.62,.5,sz*.55),.04,P.IRON)
					P.ring(g,Vector3(sx*.62,.52,sz*.55),.26,.025,"b8762e",10,Vector3.UP,0.,TAU,4)
			return [[0,0,1.7,1.5]]
		"vents":
			for v in [[-1.,0,1.6],[.2,.4,1.25],[1.2,-.3,1.8]]:
				g.solid(Vector3(v[0],.1,v[1]),Vector3(1.05,.2,1.05),"85806f")
				g.rod(Vector3(v[0],.1,v[1]),Vector3(v[0],v[2],v[1]),.26,"6d7668",1.,10)
				g.solid(Vector3(v[0],v[2]+.12,v[1]),Vector3(.95,.3,.95),"5b6457",.45,Vector3.ZERO,12)
				for k in 3:g.solid(Vector3(v[0],v[2]-.12-k*.12,v[1]),Vector3(.6,.04,.6),P.IRON,1.,Vector3.ZERO,10)
			return [[-1.,0,.9,.9],[.2,.4,.9,.9],[1.2,-.3,.9,.9]]
		"hatch":
			g.box(Vector3(0,.2,0),Vector3(1.9,.4,1.9),"85806f")
			g.solid(Vector3(0,.46,0),Vector3(1.4,.14,1.4),"5d6a5e",.94,Vector3.ZERO,12)
			P.ring(g,Vector3(0,.62,0),.34,.04,P.WARN,12)
			for i in 4:g.rod(Vector3(0,.6,0),Vector3(cos(i*PI*.5)*.34,.62,sin(i*PI*.5)*.34),.025,P.WARN)
			P.hazard(g,Vector3(0,.2,.96),1.8,.26,7)
			return [[0,0,1.9,1.9]]
		"berm":
			g.solid(Vector3(0,.55,0),Vector3(9.4,1.1,3.),"77693f",.72,Vector3.ZERO,10)
			g.solid(Vector3(.4,1.15,-.1),Vector3(6.8,.5,1.7),"84764a",.5,Vector3.ZERO,9)
			for i in 26:P.grass(g,Vector3(sin(i*2.4)*3.8,.95+.3*absf(cos(i)),cos(i*1.7)*.9),1.5,i%3>0)
			return [[0,0,8.4,2.3]]
		"shells":
			for i in 14:
				var q=Vector3(i%7*.42-1.26,0,(i/7)*.46-.23)
				g.solid(q+Vector3(0,.42,0),Vector3(.32,.84,.32),"626246",.98)
				g.solid(q+Vector3(0,1.04,0),Vector3(.31,.42,.31),"6d6a4a",.16)
				g.solid(q+Vector3(0,.8,0),Vector3(.335,.07,.335),"c0a04a")
			g.box(Vector3(0,.05,0),Vector3(3.1,.1,1.1),"7a5b3e")
			for z in [-.5,.5]:g.rod(Vector3(-1.5,.55,z),Vector3(1.5,.55,z),.025,P.CHROME,1.,4)
			return [[0,0,3.,1.]]
		"bodies":
			for i in 3:
				var z=i*.72-.72
				g.solid(Vector3(0,.17,z),Vector3(1.9,.32,.54),["a59d86","2f3032","a59d86"][i],.72,Vector3(0,.05*sin(i*3.),0),8)
				for x in [-.45,.4]:g.box(Vector3(x,.21,z),Vector3(.05,.28,.5),"5b5148")
				g.box(Vector3(.86,.28,z),Vector3(.12,.02,.1),"d0a03a")
		"silohatch":
			g.box(Vector3(0,.12,0),Vector3(4.6,.24,4.2),"85806f")
			for s in [-1,1]:
				var old=P.turn(g,Vector3(s*1.75,.3,0),Vector3(0,0,-s*.95 if s>0 else 0.))
				g.box(Vector3(-s*.85,.12,0),Vector3(1.7,.24,3.2),"5d6350")
				for i in 5:g.box(Vector3(-s*.85,.26,i*.7-1.4),Vector3(1.6,.05,.08),"4a4f42")
				g.frame=old
			g.box(Vector3(.8,.25,0),Vector3(1.7,.03,3.),"17181a")
			for i in 4:P.hazard(g,Vector3([0,0,-2.15,2.15][i],.245,[1.9,-1.9,0,0][i]),4.2 if i<2 else 3.6,.24,11,P.WARN,P.IRON,Vector3(-PI*.5,0,0 if i<2 else PI*.5))
			return [[0,0,4.4,4.]]
		"pods":
			g.solid(Vector3(0,.03,0),Vector3(2.8,.08,2.2),"4e2328",.7,Vector3(0,n,0),9)
			for i in 5:
				var q=Vector3(sin(i*2.4)*.8,0,cos(i*2.4)*.6)
				var h=.7+.5*absf(sin(i*2.+n))
				g.loft([[0,.5,.5,0],[h*.35,.8,.78,0],[h*.8,.56,.54,.04],[h,.16,.16,.08]].map(func(v):return [v[0],v[1],v[2],v[3]+q.z,q.x]),"7c343c" if i%2 else "8f4a44",8)
				g.solid(q+Vector3(.1,h*.9,.12),Vector3(.24,.2,.24),"b7bd4a",.5)
			for i in 5:g.rod(Vector3(cos(i*1.3)*.8,.12,sin(i*1.3)*.7),Vector3(cos(i*1.3)*1.7,.02,sin(i*1.3)*1.4),.13,"6a2c34",.25,6)
			return [[0,0,2.,1.6]]
		"roots":
			for j in 3:
				var pts=[]
				for i in 8:pts.append(Vector3(i*.5-1.5,.05+.09*absf(sin(i*1.1+j)),j*.5-.5+.4*sin(i*.8+j*2.+n)))
				for i in 7:g.rod(pts[i],pts[i+1],.14-.014*i,"6a2c34" if j%2 else "7f3b3d",.9,6)
		"ribs":
			for i in 4:
				for s in [-1,1]:
					var last=Vector3(i*.62-.9,0,s*.9)
					for k in 5:
						var a=(k+1)*.34
						var next=Vector3(i*.62-.9+.05*k,sin(a)*1.7,s*cos(a)*.95)
						g.rod(last,next,.09-.012*k,"c8b88f",.88,6)
						last=next
			return [[0,.86,2.2,.3],[0,-.86,2.2,.3]]
		"cocoon":
			g.loft([[0,.7,.66,0],[.5,.86,.8,0],[1.2,.8,.72,.05],[1.75,.46,.44,.08],[2.,.1,.1,.1]],"bfae88",9)
			for i in 6:P.ring(g,Vector3(0,.25+i*.27,.03),.43-.03*absf(i-1.5),.03,"d8cba6",9,Vector3(.2*sin(i*2.),1,.15).normalized(),0.,TAU,4)
			for i in 4:g.rod(Vector3(0,.15,0),Vector3(cos(i*1.6+n)*.95,.02,sin(i*1.6+n)*.9),.08,"6a2c34",.3,5)
			return [[0,0,.8,.8]]
	return []

static func container(g,tint,p,yaw,far=false):
	var old=P.turn(g,p,Vector3(0,yaw,0))
	var c=Color(tint)
	g.box(Vector3(0,1.28,0),Vector3(5.92,2.4,2.32),c)
	for s in [-1,1]:
		for y in [.1,2.5]:g.box(Vector3(0,y,s*1.17),Vector3(6.05,.17,.13),c.darkened(.22))
		for j in (0 if far else 15):g.box(Vector3(-2.75+j*.393,1.3,s*1.17),Vector3(.17,2.2,.07),c.darkened(.1+.05*(j%3)))
		for z in [-1,1]:
			g.box(Vector3(s*2.96,1.3,z*1.17),Vector3(.15,2.6,.15),c.darkened(.25))
			g.rod(Vector3(-3.02,.3,z*(.35+.2*s)),Vector3(-3.02,2.3,z*(.35+.2*s)),.03,P.CHROME,1.,5)
		g.box(Vector3(s*2.98,1.3,0),Vector3(.07,2.2,2.1),c.darkened(.16))
	for j in 12:g.box(Vector3(-2.7+j*.49,2.53,0),Vector3(.2,.05,2.15),c.lightened(.05 if j%2 else 0.))
	if far:
		for j in 5:g.box(Vector3(-2.4+j*1.2,1.32,0),Vector3(.3,2.46,2.42),c.darkened(.13))
		g.frame=old
		return
	for j in 10:P.scab(g,Vector3(sin(j*2.4)*2.7,2.565,cos(j*1.9)*.9),.75,.2,P.RUST,j,PI*.5+.3*sin(j*3.))
	P.grime(g,Vector3(-2.8,2.35,1.215),Vector3(2.8,2.35,1.215),.7,12,P.RUST)
	P.grime(g,Vector3(-2.8,.7,1.215),Vector3(2.8,.7,1.215),.5,8,P.RUST)
	g.box(Vector3(1.1,1.65,1.22),Vector3(1.5,.42,.02),"cfc7ad")
	g.frame=old

static func pallet(g,p,yaw):
	var old=P.turn(g,p,Vector3(0,yaw,0))
	for i in 5:g.box(Vector3(0,.15,i*.25-.5),Vector3(1.25,.035,.17),"a17c50" if i%2 else "8f6c45")
	for x in [-.52,0,.52]:g.box(Vector3(x,.07,0),Vector3(.12,.13,1.1),"7d5d3b")
	g.frame=old

const LEAF={"pine":["36462d","566337","737c40"],"oak":["4d5a2e","6b7236","8a8444"],"snow":["47553f","aeb9b6","d4dcdd"]}
static func tree(g,kind,h,n,fine=true):
	g.leaf(true,g.tone(h,n))
	match kind:
		"pine","snow":
			g.rod(Vector3.ZERO,Vector3(0,h*.61,0),.17,"58402d")
			for j in 3:
				var r=(.6-.115*j)*h
				var leaves=Color(LEAF[kind][j]).lerp(Color("836d32"),0. if kind=="snow" else .37*(.5+.5*cos(n*2.3)))
				g.solid(Vector3(0,h*(.43+.21*j),0),Vector3(r,.6*h,r),leaves,.031,Vector3.ZERO,7)
				for k in (6 if fine else 0):
					var b=Vector2.from_angle(k*TAU/6+j+n)*r*.31
					g.solid(Vector3(b.x,h*(.31+.217*j),b.y),Vector3(r*.48,.32*h,r*.48),leaves,.041,Vector3.ZERO,5,Vector3(-b.x*.58,.076,-b.y*.58))
		"oak":
			g.rod(Vector3.ZERO,Vector3(.1,h*.45,0),.24,"5f4733",.7)
			for k in 5:
				var a=k*TAU/5+n
				var tip=Vector3(cos(a)*h*.24,h*(.58+.05*sin(k*3.)),sin(a)*h*.24)
				g.rod(Vector3(.1,h*.4,0),tip,.1,"5f4733",.5,5)
				if g.exact:g.solid(tip+Vector3(0,h*.07,0),Vector3(h*.42,h*.3,h*.4),LEAF.oak[k%3],.5,Vector3(.2,k,.1),7)
				else:g.Soft.leaves(g,tip+Vector3(0,h*.06,0),Vector3(h*.43,h*.34,h*.41),LEAF.oak[k%3],k+n,40 if fine else 22)
			if g.exact:g.solid(Vector3(0,h*.8,0),Vector3(h*.46,h*.3,h*.44),LEAF.oak[1],.4,Vector3(.1,n,0),7)
			else:g.Soft.leaves(g,Vector3(0,h*.79,0),Vector3(h*.5,h*.36,h*.48),LEAF.oak[1],n,52 if fine else 30)
		"burnt","snag":
			var bark="2c2625" if kind=="burnt" else "6d5f4a"
			var last=Vector3.ZERO
			for k in 4:
				var next=Vector3(.16*sin(n+k*2.),h*(k+1)*.24,.14*cos(n*2.+k*2.))
				g.rod(last,next,.24-.05*k,bark,.8,7)
				if k:
					for s in 2:
						var a=n+k*2.1+s*PI*.9
						var mid=next+Vector3(cos(a)*.6,.3,sin(a)*.6)
						g.rod(next,mid,.09,bark,.6,5)
						g.rod(mid,mid+Vector3(cos(a+.6)*.5,.45,sin(a+.6)*.5),.05,bark,.3,4)
				last=next
			for k in 4:g.rod(Vector3(0,.2,0),Vector3(cos(k*1.6+n)*.7,-.05,sin(k*1.6+n)*.7),.13,bark,.3,5)
	g.leaf(false)
	return [[0,0,.5,.5]]

# Everything past the lots. The middle strip opposite the detour is reachable,
# so its objects have collision; the far belt lies outside the map limits.
static func horizon(arena,kind,rng):
	var built=kind in ["homes","town","works","stacks"]
	var g=Geo.new() if built else arena.stock
	var road=preload("res://old/district.gd")
	var yaw=-road.FORWARD.angle()
	var back=-arena.detour.side
	for i in 15:
		var x=i*5.2-36.4+rng.randf_range(-1.6,1.6)
		var z=back*rng.randf_range(19.4,26.)
		var p=road.street(x,z)
		g.at(Vector3(p.x,0,p.y),yaw+rng.randf_range(-.4,.4))
		for v in scenery(g,kind,i,rng,true):wall(arena,p,yaw,v)
	for i in 190:
		var p=Vector2.from_angle(i*2.4)*rng.randf_range(29.,70.)
		var x=absf(p.dot(road.FORWARD.normalized()))
		var z=p.dot(road.FORWARD.orthogonal().normalized())
		if absf(z)<8.5 or absf(z)<29.5 and x<arena.half_length+9. or absf(z)>50. or z>0. and z<(36.5 if built or kind=="cooling" else 31.) and x<arena.half_length+9. or x>arena.half_length+22.:continue
		g.at(Vector3(p.x,0,p.y),yaw+(PI if z<0 else 0.)+rng.randf_range(-.05,.05))
		scenery(g,kind,i,rng,false)
	g.at()
	if built:g.build(arena,Geo.Paint.STRUCTURE)

static func scenery(g,kind,i,rng,near):
	var n=i*1.37
	if kind in Far.VISTA:return Far.vista(g,kind,i,rng,near)
	var h=rng.randf_range(2.8,5.8)
	match kind:
		"pines","cooling":
			if kind=="cooling" and not near and i%24==3:
				g.loft([[0,11.,11.,0],[3.,9.4,9.4,0],[7.,7.6,7.6,0],[10.,7.4,7.4,0],[12.,8.2,8.2,0]],"98948a",14)
				return []
			return tree(g,"pine",h,n,near or i%2==0)
		"snow":
			if i%4==0:return draw(g,"drift",[h*.5],n)
			return tree(g,"snow",h,n,near or i%2==0)
		"dead":return tree(g,"burnt",h,n)
		"snags":
			if i%3==0:return draw(g,"reeds",[[1.5,1.2]],n)
			return tree(g,"snag" if i%3==1 else "oak",h,n)
		"rocks":
			var k=h*(.28 if near else .5)
			return draw(g,"boulder",[k],n) if i%4 else draw(g,"heap",["8f8064",k*1.5],n)
		"hive":
			if i%2:return tree(g,"burnt",h,n)
			for j in 4:g.rod(Vector3(cos(j*1.6+n)*.6,0,sin(j*1.6+n)*.6),Vector3(cos(j*1.6+n+.6)*.4,h*(.4+.12*j),sin(j*1.6+n)*.3),.3,"6a2c34" if j%2 else "c0ae86",.2,6)
			return [[0,0,1.2,1.2]]
		"silos":
			if i%7==0 and not near:return draw(g,"silo",[],n)
			if i%5==2:return draw(g,"bales",[],n)
			return draw(g,"crops",[[2.6,1.8] if near else [2.4,1.1]],n) if i%2 else tree(g,"oak",h*.8,n)
		"homes":
			if near and i%3 or i%5==0:return tree(g,"oak",h*.8,n)
			return home(g,i,near)
		"stacks":
			container(g,["8c4a33","3f6a78","b1833c","4f6a50","6a5a45"][i%5],Vector3.ZERO,0.,not near)
			if i%3 and not near:container(g,["6a5a45","8c4a33","3f6a78"][i%3],Vector3(.2,2.6,0),.03,true)
			return [[0,0,6.1,2.5]]
		"works":
			if near and i%2:return draw(g,"spool",[],n)
			g.box(Vector3(0,1.7,0),Vector3(6.,3.4,4.4),["6e5a4c","5b6562","7a5a42"][i%3])
			for j in 3:
				g.box(Vector3(j*2.-2.,3.7,0),Vector3(2.1,.14,4.6),"4d4b49",Vector3(0,0,.33))
				g.box(Vector3(j*2.-1.05,3.75,0),Vector3(.1,.66,4.4),"3f5658")
				g.box(Vector3(j*1.9-1.9,1.9,2.22),Vector3(1.2,1.1,.06),"2e3d40")
			if i%2==0:
				g.solid(Vector3(2.4,3.8,-2.9),Vector3(1.1,7.6,1.1),"7a4836",.7,Vector3.ZERO,10)
			return [[0,0,6.,4.4]]
		_:
			if near:return draw(g,["planter","bin","oak"][i%3],[],n)
			var w=rng.randf_range(4.,6.4)
			h=rng.randf_range(3.2,8.6)
			var tint=Color(["8a5a45","6f7a78","8c7a5c","66605c","7c4a3c","5f6d5f"][i%6])
			g.box(Vector3(0,h*.5,0),Vector3(w,h,4.4),tint)
			for s in [-1,1]:
				g.box(Vector3(0,h+.2,s*2.15),Vector3(w+.2,.5,.2),tint.darkened(.25))
				g.box(Vector3(s*w*.49,h+.2,0),Vector3(.2,.5,4.4),tint.darkened(.25))
			g.box(Vector3(0,h+.02,0),Vector3(w-.2,.06,4.2),"4a4642")
			g.box(Vector3(w*.2,h+.5,-.8),Vector3(1.3,.8,1.),"77726a")
			if i%4==1:
				g.solid(Vector3(-w*.22,h+1.4,-.6),Vector3(1.6,1.5,1.6),"6f4d38",1.,Vector3.ZERO,10)
				g.solid(Vector3(-w*.22,h+2.4,-.6),Vector3(1.8,.5,1.8),"4d4540",.1,Vector3.ZERO,10)
			for y in int((h-1.4)/1.7):
				for x in 3:g.box(Vector3((x-1)*w*.3,2.5+y*1.7,2.22),Vector3(.8,.95,.06),"2b383c" if (x+y+i)%4 else "8b8468")
			g.box(Vector3(0,.95,2.22),Vector3(w*.8,1.2,.06),"37393a")
			g.box(Vector3(0,1.8,2.5),Vector3(w*.86,.12,.8),["8f3d2c","4f6a5a","9a7a3a"][i%3],Vector3(.2,0,0))
	return []

static func home(g,i,_near):
	var tint=Color(["a08d6b","7d8a86","8f6a50","9a9a86"][i%4])
	g.box(Vector3(0,1.3,0),Vector3(5.6,2.6,4.2),tint)
	for s in [-1,1]:
		g.box(Vector3(0,3.15,s*1.18),Vector3(6.1,.14,2.8),["6b4a3c","55585a","7a4030"][i%3],Vector3(s*.5,0,0))
		g.box(Vector3(s*1.8,1.5,2.12),Vector3(1.,1.,.06),"2e3d40")
		g.solid(Vector3(s*2.75,3.05,0),Vector3(.1,1.2,3.4),tint,.03,Vector3.ZERO,4)
	g.box(Vector3(1.6,3.9,-.7),Vector3(.7,1.5,.6),"7a4836")
	g.box(Vector3(0,1.,2.13),Vector3(.95,2.,.07),"5d3d2c")
	g.box(Vector3(0,.12,2.7),Vector3(2.,.24,1.1),"8c867a")
	return [[0,0,5.7,4.3]]

static func leafy(kind,i,near):
	if not kind in ["homes","town","works","stacks"]:return true
	return near and i%3>0 or i%5==0 if kind=="homes" else (near and i%3!=1 if kind=="town" else false)
