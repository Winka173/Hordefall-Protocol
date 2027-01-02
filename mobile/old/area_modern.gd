extends RefCounted
# Modern kit for planned maps: buildings of concrete, panels and glass, poured
# grounds with their paint, and the fences and gates around a plot.
# docs/study/modern-kit.md lists what a plan may call. `b` is the builder in
# area_build.gd, p a point in world metres, yaw 0 faces the camera (+y).
const Geo=preload("res://old/geometry.gd")
const P=preload("res://old/landmark_parts.gd")
const FONT=preload("res://old/BarlowCondensed-ExtraBold.ttf")
const STEEL="8b9092"
const DARK="34393b"
const PAINT="d3cfc1"
const YELLOW="c39a37"
const GLASS=["31464d","3b535a","2a3b42"]
const CONCRETE=["8f8e89","989791","86857f"]

# ---- buildings -------------------------------------------------------------
# wall, second panel, trim, accent, sign box, sign text, front, side, back.
# Letters are bays: # panel, g glass front, w window, s slit, l louvre, r roller
# door, d steel door, c air unit, b boarded window.
const LOOKS={
	"hospital":["b9b8b0","a9aaa4","d2d0c6","a33a2d","dcd9cc","a22a20","gg","#wwb","dlwwc#",1],
	"pharmacy":["b4b1a5","a3a298","cbc9bd","3e8460","dfe4d6","2c7a50","gg","#ww#","d#cl",0],
	"police":["8e969b","7d868c","b4b8b9","2f4d80","32507f","e8ecef","#s","sws#","d#slc#",1],
	"school":["96604a","c2b697","cfc6ac","bf8a35","46626b","ece3c8","ww","wwww","dwwwc#",0],
	"office":["7f8a8f","6f7a80","a9b0b1","4b7284","2f4048","e6ebea","gg","wwww","dwwwwl",1],
	"shop":["a69a84","968b78","c6bca4","9c5a34","4a3f36","f0dba4","gg","#w##","dl#c#",0],
	"depot":["78868a","6c797d","9aa2a2","c08a2e","2f3436","e9c25a","r#","##l#","dr#lc#",0],
	"flats":["aaa290","9b8f7c","c4bda9","6f7f73","51584f","e6dfc6","bw","w#ww","dwwbw#",1],
	"lab":["bcc2bf","adb4b2","d6dad6","3c8783","dfe8e4","2f7672","gs","#s#l","dllcs#",0],
	"plant":["8b8d86","7d8079","a9aaa1","b9822f","3a3d3b","ecd08a","#l","#l#l","dll#c#",0]}
const ROOMS={0:"flats",1:"flats",8:"flats",2:"depot",15:"depot",16:"depot",17:"depot",21:"depot",31:"depot",33:"depot",3:"shop",4:"shop",5:"shop",6:"office",7:"school",9:"police",28:"police",10:"pharmacy",11:"hospital",12:"hospital",13:"hospital",14:"hospital",30:"hospital",26:"office",27:"office",32:"office",35:"office",39:"office",34:"lab",36:"lab",37:"lab",38:"lab"}
const SIGNS={0:"RESIDENCES",1:"APARTMENTS",10:"PHARMACY",11:"OUTPATIENTS",12:"SURGERY",13:"ISOLATION",14:"MORGUE",7:"SCHOOL",6:"OFFICES",3:"MINIMART",4:"MARKET"}

# The style of a house, or "" where the plan keeps the old timber ones. A plan
# asks for it with MODERN: true, a list of district names, or {name: style}.
static func style(arena,p,room):
	var m=arena.area.plan.get("MODERN")
	if not m:return ""
	var name=arena.area.district(p).name
	if m is Array and not name in m or m is Dictionary and not m.has(name):return ""
	if m is Dictionary and m[name]:return m[name]
	return ROOMS.get(room,"plant" if room in [18,19,20,22,23] else "office")

static var bulb
static func lit():
	if not bulb:
		bulb=StandardMaterial3D.new()
		bulb.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
		bulb.vertex_color_use_as_albedo=true
		bulb.vertex_color_is_srgb=true
	return bulb

static func turned(g,p,yaw):
	var old=g.frame
	g.frame=old*Transform3D(Basis(Vector3.UP,yaw),p)
	return old

# One wall seen from outside: +Z leaves it, the middle at x 0. low and high are
# the panel's foot and head.
static func bays(g,p,yaw,width,word,look,n,low=.5,high=3.):
	var old=turned(g,p,yaw)
	var w=width/word.length()
	var tall=high-low
	var mid=(low+high)*.5
	for i in word.length():
		var x=(i+.5)*w-width*.5
		var kind=word[i]
		var tint=Color(look[0] if (i*7+n)%5<3 else look[1]).darkened(.05*float((i*3+n)%3))
		if kind=="r":
			g.box(Vector3(x,mid,0),Vector3(w,tall,.1),look[1])
			for k in 7:g.box(Vector3(x,low+tall*(k+.5)/7.,.07),Vector3(w*.84,tall/7.-.03,.05),Color(STEEL).darkened(.1+.08*(k%2)))
			g.box(Vector3(x,high-.12,.13),Vector3(w*.9,.22,.2),look[3])
			for s in [-1,1]:g.box(Vector3(x+s*w*.45,mid,.1),Vector3(.12,tall,.14),YELLOW if s<0 else DARK)
			continue
		if kind=="g":
			g.box(Vector3(x,mid,0),Vector3(w,tall,.05),DARK)
			for j in 2:
				for k in 2:
					var c=Color(GLASS[(i+j*2+k+n)%3])
					var at=Vector3(x+(j-.5)*w*.48,low+tall*(.33 if k==0 else .84),.05)
					var size=Vector3(w*.44,tall*(.58 if k==0 else .26),.03)
					if (i*5+j*3+k*7+n)%9==0:
						# Knocked in: a jagged rest in the frame.
						g.solid(at-Vector3(0,size.y*.32,0),Vector3(size.x,size.y*.36,.03),c,.3,Vector3.ZERO,4)
						continue
					g.box(at,size,c)
					g.box(at+Vector3(size.x*.12,0,.02),Vector3(size.x*.12,size.y*.9,.01),c.lightened(.16),Vector3(0,0,-.3 if k==0 else 0.))
			g.box(Vector3(x,mid,.07),Vector3(.07,tall,.08),STEEL)
			g.box(Vector3(x,low+tall*.67,.07),Vector3(w,.08,.08),STEEL)
			g.box(Vector3(x-w*.5,mid,.08),Vector3(.1,tall,.12),look[2])
			continue
		g.box(Vector3(x,mid,0),Vector3(w-.035,tall,.1),tint)
		g.box(Vector3(x-w*.5,mid,-.01),Vector3(.05,tall,.1),DARK)
		g.box(Vector3(x,low+.03,.04),Vector3(w,.05,.06),Color(look[1]).darkened(.25))
		if (i+n)%3==0:P.grime(g,Vector3(x-w*.3,high-.05,.06),Vector3(x+w*.3,high-.05,.06),tall*.5,3,"5f5f58")
		match kind:
			"w","b":
				var y=low+tall*.56
				g.box(Vector3(x,y,.05),Vector3(w*.86,tall*.5,.06),look[2])
				for j in 2:
					var c=Color(GLASS[(i+j+n)%3])
					if kind=="b":c=Color(["a78a5d","97794f"][j])
					elif (i*3+j+n)%7==0:c=Color("171c1e")
					g.box(Vector3(x+(j-.5)*w*.4,y,.09),Vector3(w*.37,tall*.42,.03),c)
				g.box(Vector3(x,y-tall*.28,.12),Vector3(w*.92,.07,.16),look[2])
				g.box(Vector3(x,y+tall*.28,.16),Vector3(w*.92,.06,.28),Color(look[3]).darkened(.1))
			"s":
				for j in 3:g.box(Vector3(x+(j-1)*w*.27,low+tall*.62,.05),Vector3(w*.13,tall*.52,.04),GLASS[(j+n)%3])
				g.box(Vector3(x,low+tall*.3,.06),Vector3(w,.2,.04),look[3])
			"l":
				g.box(Vector3(x,low+tall*.6,.05),Vector3(w*.78,tall*.5,.06),DARK)
				for k in 5:g.box(Vector3(x,low+tall*(.4+.1*k),.1),Vector3(w*.74,.06,.1),STEEL,Vector3(.6,0,0))
			"d":
				g.box(Vector3(x,1.15,.06),Vector3(1.16,2.2,.07),look[2])
				g.box(Vector3(x,1.12,.1),Vector3(.98,2.06,.05),"5d6a6c")
				g.box(Vector3(x,1.7,.13),Vector3(.3,.42,.02),GLASS[2])
				g.box(Vector3(x,2.42,.36),Vector3(1.4,.07,.7),look[1])
				g.box(Vector3(x,1.05,.15),Vector3(.9,.06,.06),YELLOW)
			"c":
				g.box(Vector3(x,1.9,.24),Vector3(.96,.7,.42),"a7aaa5")
				g.rod(Vector3(x-.14,1.9,.46),Vector3(x-.14,1.9,.48),.26,DARK,1.,10)
				for k in 2:g.box(Vector3(x-.14,1.9,.49),Vector3(.5,.05,.02),STEEL,Vector3(0,0,k*PI*.5))
				g.box(Vector3(x,1.5,.2),Vector3(1.,.06,.44),DARK)
				g.rod(Vector3(x+.4,1.55,.12),Vector3(x+.4,low,.12),.03,DARK,1.,5)
	g.frame=old

static func unit(g,p,k=1.,yaw=0.):
	var old=turned(g,p,yaw)
	g.box(Vector3(0,.08,0),Vector3(1.7,.14,1.3)*k,DARK)
	g.box(Vector3(0,.5*k,0),Vector3(1.6,.75,1.2)*k,"a4a8a4")
	for j in 5:g.box(Vector3(0,(.25+j*.13)*k,.61*k),Vector3(1.3*k,.05,.04),"555b5b")
	for s in [-1,1]:
		var q=Vector3(s*.4*k,.9*k,0)
		g.solid(q,Vector3(.68,.07,.68)*k,DARK,1.,Vector3.ZERO,12)
		for j in 3:g.box(q+Vector3.UP*.05,Vector3(.58*k,.03,.05),STEEL,Vector3(0,j*PI/3.+s,0))
	g.frame=old

static func cross(g,p,k,tint,thick=.16):
	g.box(p,Vector3(k,k*.32,thick),tint)
	g.box(p,Vector3(k*.32,k,thick),tint)

# Replaces everything the eye sees of a house: floor, plinth, walls and roof.
# The walls that stop bodies and shots, the sections, the rear door and the
# fittings inside stay those of district.gd. Local door at +Z.
static func house(d,arena,p,yaw,kind,room,index,shell,size,extra):
	var look=LOOKS[kind]
	var n=absi(int(p.x*3.7+p.y*5.3))
	var g=Geo.new()
	var base=Geo.new()
	var wall=Geo.new()
	var roof=Geo.new()
	var glow=Geo.new()
	g.at(Vector3(p.x,0,p.y),yaw)
	g.box(Vector3(0,.004,0),Vector3(7.7,.09,5.96),"6f706c")
	for i in 6:
		for j in 4:g.box(Vector3((i-2.5)*1.22,.052,(j-1.5)*1.38),Vector3(1.19,.03,1.35),["9a9b94","8d8f8a","a3a39b"][(i*3+j*5+n)%3])
	if room>=0:preload("res://old/rooms.gd").dress(g,room)
	if index==3:preload("res://old/outposts.gd").dress(g,Geo.new(),Geo.new(),d.lot)
	# Doorstep: poured apron, ribbed mat, tactile strip and two short kerbs.
	g.box(Vector3(0,.03,3.8),Vector3(3.3,.1,2.1),"8c8b85")
	g.box(Vector3(0,.085,3.15),Vector3(2.1,.03,.7),"3d4141")
	for i in 7:g.box(Vector3(i*.44-1.32,.085,4.6),Vector3(.38,.02,.34),YELLOW)
	for s in [-1,1]:g.box(Vector3(s*1.72,.09,3.8),Vector3(.16,.2,2.1),"a3a29a")
	for i in 5:g.box(Vector3(sin(n+i*4.)*1.3,.09,3.3+.3*i),Vector3(.2,.01,.27),["c9c6b8","b8b4a4"][i%2],Vector3(0,i*1.7,0))
	for w in shell:
		base.box(Vector3(w[0],.25,w[1]),Vector3(w[2]+.06,.5,w[3]+.06),Color(look[1]).darkened(.3))
		wall.box(Vector3(w[0],1.75,w[1]),Vector3(w[2]-.04,2.5,w[3]-.06),Color(look[1]).darkened(.2))
	# Bays keep about their width on small and on large houses.
	var front=look[6]
	for s in [-1,1]:bays(wall,Vector3(s*2.452,0,2.8),0.,2.406,front if s<0 or front!="r#" else "#w",look,n+s+1)
	var flank=look[7]
	for s in [-1,1]:bays(wall,Vector3(s*3.7,0,0),s*PI*.5,5.52,flank,look,n+s*2+3)
	if d.rear_door:
		for s in [-1,1]:bays(wall,Vector3(s*2.452,0,-2.8),PI,2.406,look[8].substr(2 if s<0 else 3,2),look,n+s)
		wall.box(Vector3(0,2.72,-2.74),Vector3(2.6,.56,.22),look[1])
		roof.box(Vector3(0,2.58,-3.3),Vector3(2.9,.1,1.1),look[3])
		wall.box(Vector3(-1.98,1.2,-2.92),Vector3(1.16,2.2,.07),"5d6a6c",Vector3(0,.07,0))
		g.box(Vector3(0,.04,-3.4),Vector3(2.6,.1,1.2),"8c8b85")
	else:bays(wall,Vector3(0,0,-2.8),PI,7.37,look[8],look,n)
	# Door: head, frame, and the leaves pushed aside.
	wall.box(Vector3(0,2.74,2.74),Vector3(2.55,.54,.24),look[1])
	for s in [-1,1]:
		wall.box(Vector3(s*1.22,1.3,2.8),Vector3(.12,2.45,.26),STEEL)
		if front[0]=="g":
			wall.box(Vector3(s*1.75,1.27,2.93),Vector3(1.02,2.3,.04),GLASS[1])
			for x in [-.5,.5]:wall.box(Vector3(s*1.75+x,1.27,2.95),Vector3(.06,2.3,.05),STEEL)
			wall.box(Vector3(s*1.75,1.15,2.97),Vector3(1.,.12,.03),look[3])
	for s in [-1,1]:
		for z in [-1,1]:wall.box(Vector3(s*3.68,1.7,z*2.76),Vector3(.2,2.6,.2),look[2])
	roofs(roof,wall,glow,look,kind,n,size)
	# Canopy on steel posts, deeper where ambulances and buses stop.
	var deep=1.9 if kind=="hospital" else (1.5 if kind in ["office","lab","police"] else 1.15)
	var tint=look[2]
	if kind=="shop":
		for i in 9:roof.box(Vector3((i-4)*.8,2.58,3.45),Vector3(.8,.06,1.3),look[3] if i%2 else "c9c0a8",Vector3(.24,0,0))
	else:
		roof.box(Vector3(0,2.74,2.8+deep*.5),Vector3(4.4,.16,deep),tint)
		roof.box(Vector3(0,2.74,2.82+deep),Vector3(4.44,.3,.08),look[3])
		for s in [-1,1]:
			roof.box(Vector3(s*2.2,2.74,2.8+deep*.5),Vector3(.06,.3,deep),look[3])
			if deep>1.4:wall.box(Vector3(s*2.,1.34,2.7+deep),Vector3(.13,2.7,.13),STEEL)
		for i in 3:roof.box(Vector3((i-1)*1.4,2.84,2.8+deep*.5),Vector3(1.3,.05,deep*.86),Color("77796f").darkened(.06*i))
	extra.label={"p":Vector3(0,3.42,3.08),"tint":look[5],"text":SIGNS.get(room,"")}
	extra.glow=glow
	return [g,base,wall,roof]

static func roofs(r,w,glow,look,kind,n,size):
	r.box(Vector3(0,3.05,0),Vector3(7.6,.16,5.86),look[1])
	for i in 5:
		for j in 3:r.box(Vector3((i-2)*1.48,3.15,(j-1)*1.84),Vector3(1.45,.05,1.81),["7c7e79","84857f","747772"][(i*2+j+n)%3])
	for s in [-1,1]:
		r.box(Vector3(0,3.3,s*2.9),Vector3(7.72,.56,.17),look[0])
		r.box(Vector3(s*3.78,3.3,0),Vector3(.17,.56,5.8),look[1])
		r.box(Vector3(0,3.6,s*2.9),Vector3(7.8,.06,.26),look[2])
		r.box(Vector3(s*3.78,3.6,0),Vector3(.26,.06,5.9),look[2])
	r.box(Vector3(0,3.12,2.99),Vector3(7.74,.12,.06),look[3])
	# Rust runs, a puddle and patches of felt.
	for i in 3:
		var a=n+i*2.3
		r.solid(Vector3(sin(a)*2.6,3.18,cos(a*1.7)*1.7),Vector3(1.1+.5*sin(a),.012,.8),["5f625f","696a62","56514a"][i],.9,Vector3(0,a,0),9)
	# Sign box over the canopy, lit from inside.
	r.box(Vector3(0,3.42,2.97),Vector3(4.5,.86,.1),DARK)
	glow.box(Vector3(0,3.42,3.01),Vector3(4.34,.72,.06),Color(look[4]).darkened(.1))
	var tall=look[9]==1 and size.y>.95
	if tall:
		# A second storey over the back, windows on all sides.
		bays(r,Vector3(0,0,.25),0.,6.9,"wbwww" if n%2 else "wwwbw",look,n+4,3.2,5.5)
		bays(r,Vector3(0,0,-2.72),PI,6.9,"wwwlw",look,n+1,3.2,5.5)
		for s in [-1,1]:bays(r,Vector3(s*3.45,0,-1.23),s*PI*.5,2.95,"w#",look,n+s,3.2,5.5)
		r.box(Vector3(0,5.56,-1.23),Vector3(7.1,.16,3.2),look[1])
		for i in 4:r.box(Vector3((i-1.5)*1.7,5.66,-1.23),Vector3(1.66,.04,2.9),["7c7e79","84857f"][(i+n)%2])
		for s in [-1,1]:
			r.box(Vector3(0,5.74,-1.23+s*1.55),Vector3(7.14,.34,.14),look[0])
			r.box(Vector3(s*3.5,5.74,-1.23),Vector3(.14,.34,3.1),look[2])
	var top=5.68 if tall else 3.17
	match kind:
		"hospital":
			r.box(Vector3(-1.3,top+.02,-1.23 if tall else 0.),Vector3(2.7,.04,2.7),"cfcdc2")
			for v in [Vector3(2.2,.05,.7),Vector3(.7,.05,2.2)]:r.box(Vector3(-1.3,top+.05,-1.23 if tall else 0.),v,"9c3528")
			unit(r,Vector3(2.,top,-1.2),1.05)
			cross(glow,Vector3(3.1,4.25,2.75),1.15,"d8422f")
			w.rod(Vector3(3.1,3.,2.75),Vector3(3.1,3.7,2.75),.06,STEEL)
		"pharmacy":
			unit(r,Vector3(-2.,top,-1.),.95)
			cross(glow,Vector3(3.05,4.3,2.7),1.25,"4fc487",.3)
			r.rod(Vector3(3.05,3.2,2.7),Vector3(3.05,3.75,2.7),.06,STEEL)
			skylight(r,Vector3(1.2,3.17,-.6))
		"police":
			P.tube(r,[Vector3(-2.6,top,-1.4),Vector3(-2.6,top+2.6,-1.4)],.05,STEEL)
			for i in 3:r.rod(Vector3(-3.1+.1*i,top+1.4+.4*i,-1.4),Vector3(-2.1-.1*i,top+1.4+.4*i,-1.4),.03,STEEL)
			unit(r,Vector3(1.6,top,-1.2))
			for s in [-1,1]:glow.box(Vector3(s*1.6,3.98,2.96),Vector3(1.,.2,.2),"4d86e0" if s<0 else "c8d6ea")
		"school":
			for i in 3:skylight(r,Vector3(-2.2+i*2.2,3.17,.9))
			unit(r,Vector3(2.2,top,-1.5),.9)
			glow.solid(Vector3(-2.9,3.95,2.9),Vector3(.9,.12,.9),"e6dfc6",1.,Vector3(PI*.5,0,0),14)
			for v in [[.0,.16,.32],[.14,0.,.26]]:r.box(Vector3(-2.9+v[0],3.95+v[1],2.99),Vector3(.05 if v[0]==0. else v[2],v[2] if v[0]==0. else .05,.03),DARK)
		"office":
			unit(r,Vector3(-1.9,top,-1.2),1.1)
			unit(r,Vector3(.4,top,-1.2),1.1)
			r.box(Vector3(2.4,top+.5,-1.3),Vector3(1.2,1.,1.5),look[1])
		"shop":
			unit(r,Vector3(2.2,top,-1.3))
			skylight(r,Vector3(-1.2,3.17,-.3))
			r.box(Vector3(.6,3.4,-1.8),Vector3(1.6,.4,.7),"8f8f86",Vector3(0,.2,0))
		"depot":
			for i in 3:
				skylight(r,Vector3(-2.3+i*2.3,3.17,.2),1.3)
				r.solid(Vector3(-2.3+i*2.3,3.45,-2.),Vector3(.7,.6,.7),"8d918f",.8,Vector3.ZERO,10)
				r.solid(Vector3(-2.3+i*2.3,3.82,-2.),Vector3(.8,.2,.8),DARK,.4,Vector3.ZERO,10)
		"flats":
			r.box(Vector3(2.4,top+.6,-1.4),Vector3(1.4,1.2,1.4),look[1])
			for x in [-2.8,-1.4,0.]:
				r.rod(Vector3(x,top,-1.9),Vector3(x,top+1.1,-1.9),.04,STEEL)
			r.rod(Vector3(-2.8,top+1.,-1.9),Vector3(0,top+1.,-1.9),.015,DARK)
			for i in 3:r.box(Vector3(-2.3+i*.8,top+.7,-1.9),Vector3(.5,.55,.03),["a9927a","7c8a93","b7ad98"][i],Vector3(.1*i,0,0))
		"lab":
			for i in 3:
				r.rod(Vector3(-2.6+i*.9,top,-1.8),Vector3(-2.6+i*.9,top+1.5+.3*i,-1.8),.2,"b1b6b4",.8,10)
				r.solid(Vector3(-2.6+i*.9,top+1.65+.3*i,-1.8),Vector3(.62,.16,.62),DARK,.4,Vector3.ZERO,10)
			unit(r,Vector3(1.8,top,-1.),1.25)
			P.tube(r,[Vector3(-1.7,3.5,-1.8),Vector3(1.,3.5,-1.8),Vector3(1.,3.5,-1.)],.16,"9aa19f",8)
		"plant":
			for s in [-1,1]:r.solid(Vector3(s*1.7,4.1,-.6),Vector3(1.9,1.8,1.9),["7d8683","8a8374"][int(s>0)],1.,Vector3.ZERO,14)
			P.tube(r,[Vector3(-1.7,5.05,-.6),Vector3(-1.7,5.3,-.6),Vector3(1.7,5.3,-.6),Vector3(1.7,5.05,-.6)],.1,YELLOW,6)

static func skylight(g,p,k=1.5):
	g.box(p+Vector3(0,.12,0),Vector3(k,.24,1.),STEEL)
	g.box(p+Vector3(0,.3,0),Vector3(k*.9,.05,.86),GLASS[1],Vector3(.14,0,0))
	g.box(p+Vector3(0,.33,0),Vector3(.05,.06,.9),STEEL,Vector3(.14,0,0))

# ---- shared helpers --------------------------------------------------------
static func cast(b,p,yaw=0.,y=0.):
	b.own(p)
	b.cast.at(Vector3(p.x,y,p.y),yaw)
	return b.cast
static func hard(b,p,yaw=0.,y=0.):
	b.own(p)
	b.hard.at(Vector3(p.x,y,p.y),yaw)
	return b.hard
static func off(p,yaw,x,z):return p+Vector2(x,z).rotated(-yaw)
static func vec(points):return points.map(func(q):return q if q is Vector2 else Vector2(q[0],q[1]))
static func wear(p,k=17.):return absf(sin(p.x*k*.7+p.y*k))

# Metres along a line of points: [point, yaw, run], every step metres.
static func along(points,step):
	var out=[]
	var run=0.
	var line=vec(points)
	for i in line.size()-1:
		var a=line[i]
		var c=line[i+1]
		var n=maxi(1,roundi(a.distance_to(c)/step))
		for k in n:out.append([a.lerp(c,(k+.5)/n),-(c-a).angle(),run+a.distance_to(c)*(k+.5)/n,a.distance_to(c)/n])
		run+=a.distance_to(c)
	return out
static func gap(run,wide,gaps):return gaps.any(func(v):return absf(run-v[0])<v[1]*.5+wide*.5)
# Whether a piece of fence can stand here: no road, no house, no doorstep.
static func fits(b,p,half,yaw,road=.5):return b.area.road_gap(p)>road and b.open(p,[half,.15],yaw,.05)

# ---- grounds ---------------------------------------------------------------
# Kerb stones along points. They never stop anybody.
static func kerb(b,points,gaps=[],tint="a09f97"):
	for v in along(points,1.5):
		if gap(v[2],v[3],gaps) or b.area.road_gap(v[0])<.2 or wear(v[0])<.05:continue
		var g=cast(b,v[0],v[1])
		g.box(Vector3(0,.07,0),Vector3(v[3]-.04,.18,.24),Color(tint).darkened(.16*wear(v[0],7.)))

# A raised planted bed inside a kerb: trees and shrubs stand in it.
static func island(b,p,yaw,half,trees=1):
	var g=cast(b,p,yaw)
	g.box(Vector3(0,.05,0),Vector3(half.x*2.,.14,half.y*2.),"6b5b45")
	for s in [-1,1]:
		g.box(Vector3(0,.1,s*half.y),Vector3(half.x*2.+.2,.26,.22),"a3a29a")
		g.box(Vector3(s*half.x,.1,0),Vector3(.22,.26,half.y*2.),"97968f")
	b.low(p,yaw,half)
	for i in trees:b.put(["oak"],off(p,yaw,((i+.5)/trees*2.-1.)*half.x,0),wear(p)*6.)
	for i in int(half.x*1.6):b.put(["reeds","bush"],off(p,yaw,(i+.5)/int(half.x*1.6)*half.x*1.8-half.x*.9,half.y*.4*(1 if i%2 else -1)),i*1.3)

# Painted parking bays in a row; `cars` is the share that is taken.
static func parking(b,p,yaw,n,cars=.4,wide=2.8,deep=5.2,kind=""):
	for i in n+1:
		var g=cast(b,off(p,yaw,(i-n*.5)*wide,0),yaw)
		for k in 3:
			if wear(Vector2(p.x+i,k))>.12:g.box(Vector3(0,.02,(k-1)*deep/3.),Vector3(.12,.02,deep/3.-.05),Color(PAINT).darkened(.2*wear(Vector2(i,p.y+k))))
	for i in n:
		var q=off(p,yaw,(i+.5-n*.5)*wide,0)
		var g=cast(b,off(q,yaw,0,-deep*.5+.5),yaw)
		if kind=="care":
			g=cast(b,q,yaw)
			g.box(Vector3(0,.018,0),Vector3(wide*.8,.02,deep*.5),"476a83")
			g.box(Vector3(-.1,.03,.2),Vector3(.12,.02,1.1),PAINT)
			P.ring(g,Vector3(.1,.035,.55),.42,.05,PAINT,10)
		else:g.box(Vector3(0,.1,0),Vector3(1.7,.16,.22),"a3a29a")
		if b.rng.randf()<cars:
			var roll=b.rng.randi_range(0,9)
			if roll==0:continue
			b.add(["car",["6b7a80","8b5344","8d8a7c","5d6b56","a19a88"][roll%5]],off(q,yaw,0,.1),yaw+b.rng.randf_range(-.06,.06)+(PI if roll>6 else 0.),.1)

# Painted arrow lying on the ground, pointing to +y at yaw 0. turn -1, 0 or 1.
static func arrow(b,p,yaw,turn=0):
	var g=cast(b,p,yaw)
	g.box(Vector3(0,.02,-.5),Vector3(.22,.02,1.8),PAINT)
	if turn==0:g.solid(Vector3(0,.02,.8),Vector3(1.,.02,1.),PAINT,1.,Vector3(0,-PI*.5,0),3)
	else:
		g.box(Vector3(turn*.35,.02,.4),Vector3(.9,.02,.22),PAINT)
		g.solid(Vector3(turn*1.,.02,.4),Vector3(.9,.02,.9),PAINT,1.,Vector3(0,0. if turn>0 else PI,0),3)

# A field of diagonal stripes in a frame: keep clear.
static func hatch(b,p,yaw,half,tint=PAINT):
	for s in [-1,1]:
		var g=cast(b,p,yaw)
		g.box(Vector3(0,.02,s*half.y),Vector3(half.x*2.,.02,.14),tint)
		g.box(Vector3(s*half.x,.02,0),Vector3(.14,.02,half.y*2.),tint)
	var n=int((half.x*2.+half.y*2.)/1.3)
	for i in n:
		# Each stripe is cut to the frame.
		var c=-half.x-half.y+(i+.5)*1.3
		var x0=maxf(-half.x,c-half.y)
		var x1=minf(half.x,c+half.y)
		if x1-x0<.3 or wear(Vector2(p.x,i))<.06:continue
		var g=cast(b,off(p,yaw,(x0+x1)*.5,(x0+x1)*.5-c),yaw)
		g.box(Vector3(0,.02,0),Vector3((x1-x0)*1.4142,.02,.24),Color(tint).darkened(.18*wear(Vector2(i,p.y))),Vector3(0,-PI*.25,0))

# Words painted on the ground, read from the +y side at yaw 0.
static func words(b,p,yaw,text,tint=PAINT,high=1.6):
	var label=Label3D.new()
	b.arena.add_child(label)
	label.font=FONT
	label.font_size=96
	label.pixel_size=high/84.
	label.outline_size=0
	label.modulate=Color(tint,.82)
	label.text=text
	label.shaded=true
	label.position=Vector3(p.x,.05,p.y)
	label.rotation=Vector3(-PI*.5,yaw,0)

static func zebra(b,p,yaw,wide,deep=3.):
	var n=int(wide/.95)
	for i in n:
		if wear(Vector2(p.x+i,p.y))<.08:continue
		cast(b,off(p,yaw,(i+.5-n*.5)*.95,0),yaw).box(Vector3(0,.02,0),Vector3(.5,.02,deep),Color(PAINT).darkened(.2*wear(Vector2(i,p.x))))

static func drain(b,a,c):
	for v in along([a,c],1.):
		var g=hard(b,v[0],v[1])
		g.box(Vector3(0,.012,0),Vector3(v[3],.03,.42),"6f706b")
		for k in 4:g.box(Vector3((k-1.5)*v[3]*.24,.03,0),Vector3(v[3]*.13,.02,.28),"26292a")

static func manhole(b,p):
	var g=hard(b,p)
	g.solid(Vector3(0,.02,0),Vector3(1.1,.04,1.1),"5b5d5b",1.,Vector3.ZERO,14)
	for k in 4:g.box(Vector3((k-1.5)*.2,.05,0),Vector3(.09,.02,.7-.1*absf(k-1.5)),"3c3f3f")

static func tactile(b,a,c):
	for v in along([a,c],.6):cast(b,v[0],v[1]).box(Vector3(0,.02,0),Vector3(v[3]-.04,.03,.56),Color(YELLOW).darkened(.2*wear(v[0])))

# Oil and tyre marks where something stood or braked.
static func marks(b,p,yaw,long=5.):
	var g=cast(b,p,yaw)
	for s in [-1,1]:g.box(Vector3(s*.8,.012,0),Vector3(.2,.012,long),"4a4946",Vector3(0,.04*s,0))
	g.solid(Vector3(.3,.014,-long*.4),Vector3(1.3,.012,1.),"3d3b39",.9,Vector3.ZERO,9)

# A low concrete ramp with rails up to a platform of the given height.
static func ramp(b,p,yaw,long=5.,wide=2.4,high=.6):
	var g=cast(b,p,yaw)
	var tilt=atan2(high,long)
	g.box(Vector3(0,high*.5-.1,0),Vector3(wide,.2,long),"8f8e88",Vector3(tilt,0,0))
	for s in [-1,1]:
		g.box(Vector3(s*wide*.5,high*.5+.05,0),Vector3(.18,.4,long),"a3a29a",Vector3(tilt,0,0))
		var h=hard(b,p,yaw)
		for k in 4:h.rod(Vector3(s*wide*.5,high*(1.-(k+.5)/4.),(k-1.5)*long*.25),Vector3(s*wide*.5,high*(1.-(k+.5)/4.)+1.,(k-1.5)*long*.25),.035,STEEL,1.,5)
		h.rod(Vector3(s*wide*.5,high+1.,-long*.5),Vector3(s*wide*.5,1.,long*.5),.04,STEEL,1.,5)
		b.low(off(p,yaw,s*wide*.5,0),yaw,Vector2(.14,long*.5))

# ---- boundaries ------------------------------------------------------------
# All take points and gaps, [[metres along, width]], and leave out what would
# stand on a road or a doorstep. They stop bodies, shots pass.
static func chain(b,points,gaps=[],barbed=true,sheet=0.):
	for v in along(points,3.):
		if gap(v[2],v[3],gaps) or not fits(b,v[0],v[3]*.42,v[1]):continue
		var g=hard(b,v[0],v[1])
		var w=v[3]
		var down=wear(v[0],3.1)<.07
		var tilt=Vector3(.5 if down else .0,0,0)
		for s in [-1,1]:g.rod(Vector3(s*w*.5,0,0),Vector3(s*w*.5,2.3,0),.05,STEEL,1.,6)
		g.rod(Vector3(-w*.5,2.2,0),Vector3(w*.5,2.2,0),.03,STEEL,1.,4)
		g.rod(Vector3(-w*.5,.12,0),Vector3(w*.5,.12,0),.03,STEEL,1.,4)
		for k in 7:
			var x=(k+.5)/7.*w-w*.5
			for s in [-1,1]:g.rod(Vector3(x-s*.3*w/3.,.14,tilt.x*.2),Vector3(x+s*.3*w/3.,2.18,tilt.x),.012,"7d8485",1.,3)
		if barbed:
			for s in [-1,1]:g.rod(Vector3(s*w*.5,2.25,0),Vector3(s*w*.5,2.65,.32),.03,STEEL,1.,4)
			for k in 3:g.rod(Vector3(-w*.5,2.36+.13*k,.1+.1*k),Vector3(w*.5,2.36+.13*k,.1+.1*k),.014,DARK,1.,3)
		if wear(v[0],5.3)<sheet:g.box(Vector3(0,1.2,.05),Vector3(w*.92,1.7,.03),["5d6f6b","7b776a","4f6072"][int(v[2])%3],Vector3(0,0,.03*sin(v[2])))
		b.cast.at(Vector3(v[0].x,0,v[0].y),v[1])
		b.cast.box(Vector3(0,.06,0),Vector3(w,.14,.26),"85847e")
		if not down:b.low(v[0],v[1],Vector2(w*.5,.12))

static func palisade(b,points,gaps=[],tint="5d6b6a"):
	for v in along(points,2.7):
		if gap(v[2],v[3],gaps) or not fits(b,v[0],v[3]*.42,v[1]):continue
		var g=hard(b,v[0],v[1])
		var w=v[3]
		g.box(Vector3(-w*.5,1.1,0),Vector3(.13,2.3,.13),Color(tint).darkened(.2))
		for y in [.45,1.75]:g.box(Vector3(0,y,0),Vector3(w,.09,.07),Color(tint).darkened(.15))
		for k in 9:
			var h=2.1 if wear(Vector2(v[2],k))>.07 else 1.2
			var x=(k+.5)/9.*w-w*.5
			g.box(Vector3(x,h*.5+.1,.05),Vector3(.12,h,.04),tint)
			g.solid(Vector3(x,h+.18,.05),Vector3(.12,.2,.04),Color(tint).lightened(.12),.1,Vector3.ZERO,4)
		b.low(v[0],v[1],Vector2(w*.5,.12))

# Low brick with a cap and steel rails on top.
static func brick(b,points,gaps=[],rails=true,tint="7f5444"):
	for v in along(points,2.4):
		if gap(v[2],v[3],gaps) or not fits(b,v[0],v[3]*.42,v[1]):continue
		var w=v[3]
		b.own(v[0])
		var g=b.shells
		g.at(Vector3(v[0].x,0,v[0].y),v[1])
		var low=.55 if wear(v[0],9.)<.08 else .95
		g.box(Vector3(0,low*.5,0),Vector3(w,low,.32),Color(tint).darkened(.12*wear(v[0])))
		g.box(Vector3(-w*.5,.75,0),Vector3(.5,1.5,.5),Color(tint).darkened(.1))
		g.at()
		g=cast(b,v[0],v[1])
		if low>.9:g.box(Vector3(0,low+.05,0),Vector3(w,.1,.42),"a5a49b")
		g.box(Vector3(-w*.5,1.55,0),Vector3(.6,.12,.6),"a5a49b")
		if rails and low>.9:
			g=hard(b,v[0],v[1])
			for k in 6:g.rod(Vector3((k+.7)/6.4*w-w*.5,1.,0),Vector3((k+.7)/6.4*w-w*.5,1.75,0),.025,DARK,1.,4)
			g.rod(Vector3(-w*.5,1.7,0),Vector3(w*.5,1.7,0),.03,DARK,1.,4)
		b.low(v[0],v[1],Vector2(w*.5,.18))

static func bollards(b,a,c,step=1.7):
	for v in along([a,c],step):
		var g=hard(b,v[0])
		g.rod(Vector3.ZERO,Vector3(0,.95,0),.13,YELLOW,1.,8)
		for y in [.35,.7]:g.rod(Vector3(0,y,0),Vector3(0,y+.12,0),.137,DARK,1.,8)
		b.low(v[0],0.,Vector2(.13,.13))

static func jersey(b,points,gaps=[]):
	for v in along(points,2.3):
		if gap(v[2],v[3],gaps) or not b.open(v[0],[v[3]*.42,.3],v[1],.05):continue
		var yaw=v[1]+.12*sin(v[2]*3.)
		var g=cast(b,v[0],yaw)
		g.solid(Vector3(0,.22,0),Vector3(v[3]*1.3,.44,.8),"96958e",.86,Vector3.ZERO,4)
		g.box(Vector3(0,.2,0),Vector3(v[3]-.12,.4,.62),"96958e")
		g.box(Vector3(0,.65,0),Vector3(v[3]-.14,.6,.28),"a2a199")
		for k in 3:g.box(Vector3((k-1)*.6,.72,.15),Vector3(.3,.22,.02),"b5533a" if k%2 else "c9c4b2",Vector3(0,0,.4))
		b.low(v[0],yaw,Vector2(v[3]*.5-.05,.32))

# Builders' hoarding: painted sheets with notices.
static func hoarding(b,points,gaps=[],tint="4c6a78"):
	for v in along(points,2.4):
		if gap(v[2],v[3],gaps) or not fits(b,v[0],v[3]*.42,v[1]):continue
		var g=cast(b,v[0],v[1])
		var w=v[3]
		g.box(Vector3(0,1.15,0),Vector3(w-.03,2.1,.08),Color(tint).darkened(.18*wear(v[0])))
		g.box(Vector3(0,.3,.05),Vector3(w,.12,.05),"c7c0a8")
		if int(v[2])%3==0:g.box(Vector3(.2,1.4,.06),Vector3(.7,.9,.02),"cfc7ae",Vector3(0,0,.04))
		for s in [-1,1]:g.box(Vector3(s*w*.3,.6,-.4),Vector3(.09,1.4,.09),"7a6144",Vector3(-.5,0,0))
		b.wall(v[0],v[1],Vector2(w*.5,.1))

# Red and white tape between leaning posts. Nobody is stopped by it.
static func tape(b,points):
	var line=vec(points)
	for i in line.size():
		var g=hard(b,line[i])
		g.rod(Vector3.ZERO,Vector3(.1*sin(i*2.),1.1,.08*cos(i*3.)),.035,STEEL,1.,5)
		g.solid(Vector3(0,.05,0),Vector3(.5,.1,.5),DARK,.8,Vector3.ZERO,8)
		if i==line.size()-1:break
		var a=line[i]
		var c=line[i+1]
		var n=int(a.distance_to(c)/.5)
		for k in n:
			var u=(k+.5)/n
			g=hard(b,a.lerp(c,u),-(c-a).angle())
			g.box(Vector3(0,1.-.9*u*(1.-u),0),Vector3(a.distance_to(c)/n,.09,.012),"b23c2c" if k%2 else "d6d1c0",Vector3(.2*sin(k*1.),0,(.5-u)*-.36))

# Sliding gate of a yard, run back beside its opening, with the track across.
static func slide(b,p,yaw,wide=6.,open=.8):
	var g=hard(b,p,yaw)
	g.box(Vector3(0,.02,0),Vector3(wide*2.,.04,.14),DARK)
	for s in [-1,1]:g.box(Vector3(s*wide*.5,1.25,0),Vector3(.24,2.5,.24),YELLOW if s<0 else STEEL)
	var x=wide*open
	for y in [.3,1.2,2.1]:g.box(Vector3(x,y,.16),Vector3(wide,.09,.08),"6c7a7a")
	for k in 15:g.box(Vector3(x+(k-7)*wide/15.,1.2,.16),Vector3(.06,1.9,.06),"6c7a7a")
	hazards(g,Vector3(x,1.2,.22),1.6)
	for s in [-1,1]:b.low(off(p,yaw,s*wide*.5,0),yaw,Vector2(.14,.14))
	b.low(off(p,yaw,x+wide*.1,.16),yaw,Vector2(wide*.4,.1))
static func hazards(g,p,w):
	for k in 4:g.box(p+Vector3((k-1.5)*w*.25,0,0),Vector3(w*.13,.4,.02),YELLOW if k%2 else DARK,Vector3(0,0,.3))

# Guard booth with glass on three sides and a barrier arm across `reach` metres.
static func booth(b,p,yaw,reach=5.,up=.5,text="STOP"):
	var g=cast(b,p,yaw)
	g.box(Vector3(0,.08,0),Vector3(2.5,.18,2.2),"8f8e88")
	g.box(Vector3(0,.62,0),Vector3(2.1,1.,1.8),"7b8688")
	g.box(Vector3(0,2.5,0),Vector3(2.6,.18,2.3),"b6b8b2")
	g.box(Vector3(0,2.64,0),Vector3(2.1,.1,1.8),"6f7a7c")
	g=hard(b,p,yaw)
	for s in [-1,1]:
		for z in [-1,1]:g.box(Vector3(s*.98,1.75,z*.83),Vector3(.12,1.4,.12),STEEL)
		g.box(Vector3(s*1.,1.75,0),Vector3(.04,1.25,1.5),GLASS[1])
	g.box(Vector3(0,1.75,.85),Vector3(1.8,1.25,.04),GLASS[0])
	g.box(Vector3(0,2.5,1.2),Vector3(1.2,.3,.05),"a33a2d")
	g.box(Vector3(1.75,.5,.3),Vector3(.44,1.,.44),YELLOW)
	var old=turned(g,Vector3(1.75,1.,.3),0.)
	for k in 8:g.box(Vector3(cos(up)*(k+.5)*reach/8.,sin(up)*(k+.5)*reach/8.,0),Vector3(reach/8.,.13,.09),"b23c2c" if k%2 else "d6d1c0",Vector3(0,0,up))
	g.frame=old
	b.wall(p,yaw,Vector2(1.1,.95))
	b.low(off(p,yaw,1.75,.3),yaw,Vector2(.22,.22))
	var label=Label3D.new()
	b.arena.add_child(label)
	label.font=FONT
	label.font_size=48
	label.pixel_size=.006
	label.text=text
	label.position=Vector3(p.x,2.5,p.y)+Basis(Vector3.UP,yaw)*Vector3(0,0,1.24)
	label.rotation.y=yaw

# White tunnel tent on hoops, open at both ends, walked through along +y.
static func tunnel(b,p,yaw,long=8.,wide=4.,tint="c3c6bd"):
	var n=int(long/2.)
	for k in n:
		var q=off(p,yaw,0,(k+.5-n*.5)*long/n)
		var g=cast(b,q,yaw)
		var torn=wear(q,3.)<.22
		g.box(Vector3(0,.012,0),Vector3(wide-.3,.03,long/n),"9aa19c")
		for s in [-1,1]:
			g.box(Vector3(s*wide*.5,.75,0),Vector3(.06,1.5,long/n-.03),Color(tint).darkened(.06*(k%2)))
			if not torn or s<0:g.box(Vector3(s*wide*.38,1.86,0),Vector3(wide*.36,.06,long/n-.03),tint,Vector3(0,0,-s*.95))
			b.wall(off(q,yaw,s*wide*.5,0),yaw,Vector2(.1,long/n*.5))
			g.box(Vector3(s*(wide*.5+.04),1.,0),Vector3(.04,.3,long/n),"b4632f")
		if not torn and k%2==0:g.box(Vector3(0,2.32,0),Vector3(wide*.42,.06,long/n-.03),tint)
		var h=hard(b,off(p,yaw,0,(k-n*.5)*long/n),yaw)
		P.tube(h,[Vector3(-wide*.5,0,0),Vector3(-wide*.5,1.5,0),Vector3(-wide*.2,2.3,0),Vector3(wide*.2,2.3,0),Vector3(wide*.5,1.5,0),Vector3(wide*.5,0,0)],.05,STEEL,5)
	b.keep(p,Vector2(wide*.5,long*.5+1.5),yaw)

# ---- large buildings, cut open ---------------------------------------------
# A wall from a to c in the frame of p, with doors at shares of its length. Tall
# at the back, knee high towards the camera, so nobody is hidden behind it.
static func partition(b,p,yaw,a,c,doors,look,high=3.,wide=1.1,word="#w"):
	var span=a.distance_to(c)
	var way=(c-a)/span
	var mid=((a+c)*.5).rotated(-yaw)
	var tall=1.05 if mid.y>1. else (high if mid.y<-1. else high*.62)
	var spin=yaw-way.angle()
	var from=0.
	for v in doors+[2.]:
		var to=minf(span,v*span-wide)
		if to-from>.4:
			b.wall(p+(a+way*(from+to)*.5).rotated(-yaw),spin,Vector2((to-from)*.5,.17))
			var n=maxi(1,roundi((to-from)/2.1))
			for k in n:
				var w=(to-from)/n
				var q=p+(a+way*(from+w*(k+.5))).rotated(-yaw)
				var broken=wear(q,2.3)<.13
				var h=tall*(.55 if broken else 1.)
				var g=cast(b,q,spin)
				g.box(Vector3(0,.25,0),Vector3(w,.5,.4),Color(look[1]).darkened(.3))
				g.box(Vector3(0,h*.5+.2,0),Vector3(w-.03,h-.4,.3),Color(look[0]).darkened(.12*wear(q)))
				if h>1.5 and word[k%word.length()]=="w":
					for s in [-1,1]:
						g.box(Vector3(0,h*.62,s*.16),Vector3(w*.76,h*.42,.04),look[2])
						g.box(Vector3(0,h*.62,s*.19),Vector3(w*.68,h*.36,.03),GLASS[(k+int(q.x))%3] if wear(q,4.)>.2 else "1b2022")
				if broken:
					for i in 3:g.rod(Vector3((i-1)*w*.3,h-.3,0),Vector3((i-1)*w*.3+.1,h+.25+.2*(i%2),.1),.02,"6b4636",1.,4)
				else:g.box(Vector3(0,h+.03,0),Vector3(w,.09,.4),look[2])
		from=v*span+wide

# A hospital wing, school or office floor one runs through: tiled, roof gone but
# for a strip at the back, `rooms` bays along it with a corridor in front.
# fit(b, room, centre, yaw, half) furnishes each room.
static func block(b,p,yaw,half,rooms,kind,fit=null,tiles=["a3a79f","8f9a94"],high=3.2):
	var look=LOOKS[kind]
	var nx=int(half.x)
	var ny=int(half.y)
	for i in nx:
		for j in ny:
			var q=off(p,yaw,((i+.5)/nx*2.-1.)*half.x,((j+.5)/ny*2.-1.)*half.y)
			if wear(q,6.)<.04:continue
			cast(b,q,yaw).box(Vector3(0,.015,0),Vector3(half.x*2./nx-.03,.05,half.y*2./ny-.03),Color(tiles[(i+j)%2]).darkened(.15*wear(q)))
	partition(b,p,yaw,Vector2(-half.x,half.y),half,[.18,.5,.82] if half.x>10. else [.27,.73],look,high,1.5)
	partition(b,p,yaw,Vector2(half.x,-half.y),-half,[.3,.72] if half.x>10. else [.5],look,high,1.2,"w")
	partition(b,p,yaw,-half,Vector2(-half.x,half.y),[.62],look,high,1.3)
	partition(b,p,yaw,half,Vector2(half.x,-half.y),[.38],look,high,1.3)
	var w=half.x*2./rooms
	var hall=half.y*.18
	var plain=look.duplicate()
	plain[0]=Color(look[0]).lerp(Color("9fa8a2"),.5)
	for r in rooms:
		var x=-half.x+(r+.5)*w
		if r:partition(b,p,yaw,Vector2(x-w*.5,-half.y),Vector2(x-w*.5,hall),[],plain,high*.86,1.,"#")
		# Handrail and a coloured line lead along the corridor.
		var g=cast(b,off(p,yaw,x,half.y*.62),yaw)
		g.box(Vector3(0,.05,0),Vector3(w,.02,.18),look[3])
		if fit:fit.call(b,r,off(p,yaw,x,(hall-half.y)*.5),yaw,Vector2(w*.5,(hall+half.y)*.5))
	# What is left of the roof: slab ends, bars, and a unit that has not fallen.
	var n=int(half.x/1.4)
	for i in n:
		var q=off(p,yaw,((i+.5)/n*2.-1.)*half.x,-half.y+.6)
		if wear(q,1.9)<.2:continue
		var g=cast(b,q,yaw)
		var deep=1.+1.1*wear(q,5.)
		g.box(Vector3(0,high+.14,deep*.5-.7),Vector3(half.x*2./n,.24,deep),Color(look[1]).darkened(.12))
		g.box(Vector3(0,high+.42,-.75),Vector3(half.x*2./n,.36,.16),look[0])
		for k in 2:g.rod(Vector3(k*.7-.35,high+.1,deep-.75),Vector3(k*.8-.4,high-.1,deep-.2),.02,"6b4636",1.,4)
	unit(hard(b,off(p,yaw,half.x*.5,-half.y+.9),yaw),Vector3(0,high+.26,0),.8)

# A lit sign on two posts beside a road: [text, colours of LOOKS].
static func pylon(b,p,yaw,text,kind="hospital",high=5.):
	var look=LOOKS[kind]
	var g=cast(b,p,yaw)
	g.box(Vector3(0,.2,0),Vector3(2.6,.4,.9),"97968f")
	for s in [-1,1]:g.box(Vector3(s*.9,high*.5,0),Vector3(.2,high,.2),STEEL)
	g.box(Vector3(0,high-.9,0),Vector3(2.9,2.2,.3),DARK)
	g.box(Vector3(0,high-2.4,0),Vector3(2.6,.5,.24),look[3])
	var glow=Geo.new()
	glow.box(Vector3(0,high-.9,.17),Vector3(2.7,2.,.04),Color(look[4]).darkened(.12))
	if kind=="hospital":cross(glow,Vector3(0,high-.5,.2),.95,"c5392a",.04)
	var node=glow.build(b.arena)
	node.material_override=lit()
	node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	node.position=Vector3(p.x,0,p.y)
	node.rotation.y=yaw
	var label=Label3D.new()
	node.add_child(label)
	label.font=FONT
	label.font_size=72
	label.pixel_size=.0075
	label.modulate=Color(look[5])
	label.outline_size=0
	label.text=text
	label.position=Vector3(0,high-(1.45 if kind=="hospital" else .9),.21)
	b.low(p,yaw,Vector2(1.3,.45))
